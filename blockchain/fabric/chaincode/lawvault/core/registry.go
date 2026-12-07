package core

import (
	"encoding/json"
	"fmt"
)

func padSeq(n int) string { return fmt.Sprintf("%010d", n) }

// putNew stores a write-once record under objectType~id and emits lv.<event>.
func putNew(l Ledger, idemKey, objectType, id, event string, build func(org, at string) (any, error)) (string, error) {
	return once(l, idemKey, func() (any, error) {
		org, err := callerOrg(l)
		if err != nil {
			return nil, err
		}
		if err := match("id", id, reID); err != nil {
			return nil, err
		}
		k, err := l.Key(objectType, id)
		if err != nil {
			return nil, err
		}
		if prev, err := l.Get(k); err != nil {
			return nil, err
		} else if prev != nil {
			return nil, fail("ALREADY_REGISTERED", "%s %s already exists", objectType, id)
		}
		at, err := txTime(l)
		if err != nil {
			return nil, err
		}
		v, err := build(org, at)
		if err != nil {
			return nil, err
		}
		if err := putJSON(l, k, v); err != nil {
			return nil, err
		}
		payload, _ := json.Marshal(map[string]string{"id": id, "org": org})
		return v, l.Emit("lv."+event, payload)
	})
}

func getRecord(l Ledger, objectType, id string) (string, error) {
	if err := match("id", id, reID); err != nil {
		return "", err
	}
	k, err := l.Key(objectType, id)
	if err != nil {
		return "", err
	}
	b, err := l.Get(k)
	if err != nil {
		return "", err
	}
	if b == nil {
		return "", fail("NOT_FOUND", "%s %s not found", objectType, id)
	}
	return string(b), nil
}

type AuditBatch struct {
	DocType    string `json:"docType"`
	ID         string `json:"id"`
	FromSeq    int64  `json:"fromSeq"`
	ToSeq      int64  `json:"toSeq"`
	MerkleRoot string `json:"merkleRoot"`
	Org        string `json:"org"`
	TxID       string `json:"txId"`
	At         string `json:"at"`
}

// RecordAuditBatch anchors a Merkle root of the API's append-only audit log (spec §11.6).
func RecordAuditBatch(l Ledger, raw string) (string, error) {
	var r struct {
		IdempotencyKey string `json:"idempotencyKey"`
		AuditBatch
	}
	if err := json.Unmarshal([]byte(raw), &r); err != nil {
		return "", fail("INVALID", "request is not valid JSON")
	}
	return putNew(l, r.IdempotencyKey, "AUDITBATCH", r.ID, "AuditBatchRecorded", func(org, at string) (any, error) {
		if r.FromSeq < 1 || r.ToSeq < r.FromSeq {
			return nil, fail("INVALID", "fromSeq..toSeq is not a range")
		}
		if err := match("merkleRoot", r.MerkleRoot, reSha256); err != nil {
			return nil, err
		}
		b := r.AuditBatch
		b.DocType, b.Org, b.TxID, b.At = "auditBatch", org, l.TxID(), at
		return b, nil
	})
}

func GetAuditBatch(l Ledger, id string) (string, error) { return getRecord(l, "AUDITBATCH", id) }

type Device struct {
	DocType            string `json:"docType"`
	ID                 string `json:"id"`
	OwnerUserID        string `json:"ownerUserId"`
	PublicKeyPem       string `json:"publicKeyPem"`
	AttestationSummary string `json:"attestationSummary"`
	Org                string `json:"org"`
	Revoked            bool   `json:"revoked"`
	RevokedReason      string `json:"revokedReason,omitempty"`
	RegisteredAt       string `json:"registeredAt"`
	TxID               string `json:"txId"`
}

// RegisterDevice records a capture device's public key (Police/FSL).
func RegisterDevice(l Ledger, raw string) (string, error) {
	var r struct {
		IdempotencyKey string `json:"idempotencyKey"`
		Device
	}
	if err := json.Unmarshal([]byte(raw), &r); err != nil {
		return "", fail("INVALID", "request is not valid JSON")
	}
	return putNew(l, r.IdempotencyKey, "DEVICE", r.ID, "DeviceRegistered", func(org, at string) (any, error) {
		if org == OrgCourt {
			return nil, fail("FORBIDDEN_MSP", "only Police or FSL register capture devices")
		}
		if err := match("ownerUserId", r.OwnerUserID, reUUID); err != nil {
			return nil, err
		}
		if err := need("publicKeyPem", r.PublicKeyPem, 4000); err != nil {
			return nil, err
		}
		if err := optional("attestationSummary", r.AttestationSummary, 2000); err != nil {
			return nil, err
		}
		d := r.Device
		d.DocType, d.Org, d.Revoked, d.RevokedReason, d.RegisteredAt, d.TxID = "device", org, false, "", at, l.TxID()
		return d, nil
	})
}

func RevokeDevice(l Ledger, raw string) (string, error) {
	var r struct {
		IdempotencyKey string `json:"idempotencyKey"`
		ID             string `json:"id"`
		Reason         string `json:"reason"`
	}
	if err := json.Unmarshal([]byte(raw), &r); err != nil {
		return "", fail("INVALID", "request is not valid JSON")
	}
	return once(l, r.IdempotencyKey, func() (any, error) {
		org, err := callerOrg(l)
		if err != nil {
			return nil, err
		}
		if err := need("reason", r.Reason, 1000); err != nil {
			return nil, err
		}
		if err := match("id", r.ID, reID); err != nil {
			return nil, err
		}
		k, err := l.Key("DEVICE", r.ID)
		if err != nil {
			return nil, err
		}
		d, err := getJSON[Device](l, k)
		if err != nil {
			return nil, err
		}
		if d == nil {
			return nil, fail("NOT_FOUND", "device %s not found", r.ID)
		}
		if d.Org != org {
			return nil, fail("FORBIDDEN_MSP", "only the registering organisation may revoke")
		}
		if d.Revoked {
			return nil, fail("BAD_STATE", "device already revoked")
		}
		d.Revoked, d.RevokedReason, d.TxID = true, r.Reason, l.TxID()
		if err := putJSON(l, k, d); err != nil {
			return nil, err
		}
		payload, _ := json.Marshal(map[string]string{"id": r.ID, "org": org})
		return d, l.Emit("lv.DeviceRevoked", payload)
	})
}

func GetDevice(l Ledger, id string) (string, error) { return getRecord(l, "DEVICE", id) }

type Dossier struct {
	DocType          string   `json:"docType"`
	ID               string   `json:"id"`
	CaseCode         string   `json:"caseCode"`
	PdfSha256        string   `json:"pdfSha256"`
	ManifestSha256   string   `json:"manifestSha256"`
	EvidenceIDs      []string `json:"evidenceIds"`
	GeneratorVersion string   `json:"generatorVersion"`
	Org              string   `json:"org"`
	RegisteredAt     string   `json:"registeredAt"`
	TxID             string   `json:"txId"`
}

// RegisterDossier (stub until P3.5): records a dossier's hashes and scope.
func RegisterDossier(l Ledger, raw string) (string, error) {
	var r struct {
		IdempotencyKey string `json:"idempotencyKey"`
		Dossier
	}
	if err := json.Unmarshal([]byte(raw), &r); err != nil {
		return "", fail("INVALID", "request is not valid JSON")
	}
	return putNew(l, r.IdempotencyKey, "DOSSIER", r.ID, "DossierRegistered", func(org, at string) (any, error) {
		for _, err := range []error{
			match("caseCode", r.CaseCode, reCaseCode),
			match("pdfSha256", r.PdfSha256, reSha256),
			match("manifestSha256", r.ManifestSha256, reSha256),
			need("generatorVersion", r.GeneratorVersion, 50),
		} {
			if err != nil {
				return nil, err
			}
		}
		if len(r.EvidenceIDs) == 0 || len(r.EvidenceIDs) > 1000 {
			return nil, fail("INVALID", "evidenceIds must hold 1 to 1000 ids")
		}
		for _, id := range r.EvidenceIDs {
			if err := match("evidenceId", id, reUUID); err != nil {
				return nil, err
			}
		}
		d := r.Dossier
		d.DocType, d.Org, d.RegisteredAt, d.TxID = "dossier", org, at, l.TxID()
		return d, nil
	})
}

func GetDossier(l Ledger, id string) (string, error) { return getRecord(l, "DOSSIER", id) }

// Anchor records a public anchor of a batch of ledger events (spec §9.8), written after the external
// transaction has the configured confirmations. The root is what the public chain holds for batchId.
type Anchor struct {
	DocType        string `json:"docType"`
	ID             string `json:"id"`
	BatchID        uint64 `json:"batchId"`
	FromBlock      uint64 `json:"fromBlock"`
	ToBlock        uint64 `json:"toBlock"`
	EventCount     uint64 `json:"eventCount"`
	MerkleRoot     string `json:"merkleRoot"`
	Network        string `json:"network"`
	ExternalTxHash string `json:"externalTxHash"`
	Org            string `json:"org"`
	RecordedAt     string `json:"recordedAt"`
	TxID           string `json:"txId"`
}

// RecordAnchor stores an anchor record, write-once per id.
func RecordAnchor(l Ledger, raw string) (string, error) {
	var r struct {
		IdempotencyKey string `json:"idempotencyKey"`
		Anchor
	}
	if err := json.Unmarshal([]byte(raw), &r); err != nil {
		return "", fail("INVALID", "request is not valid JSON")
	}
	return putNew(l, r.IdempotencyKey, "ANCHOR", r.ID, "AnchorRecorded", func(org, at string) (any, error) {
		if err := match("merkleRoot", r.MerkleRoot, reSha256); err != nil {
			return nil, err
		}
		if err := oneOf("network", r.Network, anchorNetworks); err != nil {
			return nil, err
		}
		if r.Network == "POLYGON_AMOY" {
			if err := match("externalTxHash", r.ExternalTxHash, reEvmTx); err != nil {
				return nil, err
			}
		}
		if r.BatchID < 1 || r.EventCount < 1 || r.ToBlock < r.FromBlock {
			return nil, fail("INVALID", "batchId, eventCount or block range is out of bounds")
		}
		a := r.Anchor
		a.DocType, a.Org, a.RecordedAt, a.TxID = "anchor", org, at, l.TxID()
		return a, nil
	})
}

func GetAnchor(l Ledger, id string) (string, error) { return getRecord(l, "ANCHOR", id) }
