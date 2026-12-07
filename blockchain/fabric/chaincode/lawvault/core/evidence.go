package core

import (
	"encoding/json"
	"fmt"
)

// Evidence lifecycle states held on the ledger (spec §8.4; RECEIVED/VERIFYING/REJECTED stay off-chain).
const (
	StInCustody       = "IN_CUSTODY"
	StTransferPending = "TRANSFER_PENDING"
	StUnderExam       = "UNDER_EXAMINATION"
	StSubmittedCourt  = "SUBMITTED_TO_COURT"
	StDisposed        = "DISPOSED"
)

type Pending struct {
	Seq      int    `json:"seq"`
	ToOrg    string `json:"toOrg"`
	ToUserID string `json:"toUserId,omitempty"`
	Kind     string `json:"kind"` // TRANSFER | COURT
}

type IntegrityMark struct {
	Result         string `json:"result"`
	ComputedSha256 string `json:"computedSha256"`
	CheckedAt      string `json:"checkedAt"`
}

type Evidence struct {
	DocType          string         `json:"docType"`
	ID               string         `json:"id"`
	Code             string         `json:"code"`
	CaseCode         string         `json:"caseCode"`
	Sha256           string         `json:"sha256"`
	CiphertextSha256 string         `json:"ciphertextSha256"`
	Locators         []string       `json:"locators"`
	MediaType        string         `json:"mediaType"`
	MimeType         string         `json:"mimeType"`
	SizeBytes        int64          `json:"sizeBytes"`
	Kind             string         `json:"kind"`
	ParentID         string         `json:"parentId,omitempty"`
	Source           string         `json:"source"`
	DeviceID         string         `json:"deviceId,omitempty"`
	ManifestSha256   string         `json:"manifestSha256,omitempty"`
	TsaTokenSha256   string         `json:"tsaTokenSha256,omitempty"`
	CollectorID      string         `json:"collectorId"`
	RegisteredAt     string         `json:"registeredAt"`
	RegisteredByOrg  string         `json:"registeredByOrg"`
	HolderOrg        string         `json:"holderOrg"`
	HolderUserID     string         `json:"holderUserId,omitempty"`
	Status           string         `json:"status"`
	LegalHold        bool           `json:"legalHold"`
	DuplicateOf      string         `json:"duplicateOf,omitempty"`
	Seq              int            `json:"seq"`
	Pending          *Pending       `json:"pending,omitempty"`
	Integrity        *IntegrityMark `json:"integrity,omitempty"`
	TxID             string         `json:"txId"`
}

type CustodyEvent struct {
	DocType        string   `json:"docType"`
	EvidenceID     string   `json:"evidenceId"`
	Seq            int      `json:"seq"`
	Type           string   `json:"type"`
	ActorOrg       string   `json:"actorOrg"`
	ActorUserID    string   `json:"actorUserId"`
	ActorRole      string   `json:"actorRole"`
	FromOrg        string   `json:"fromOrg,omitempty"`
	ToOrg          string   `json:"toOrg,omitempty"`
	ToUserID       string   `json:"toUserId,omitempty"`
	Reason         string   `json:"reason,omitempty"`
	RefSeq         int      `json:"refSeq,omitempty"`
	SummaryHash    string   `json:"summaryHash,omitempty"`
	AnalysisRunIDs []string `json:"analysisRunIds,omitempty"`
	Result         string   `json:"result,omitempty"`
	ComputedSha256 string   `json:"computedSha256,omitempty"`
	ApprovalID     string   `json:"approvalId,omitempty"`
	IdempotencyKey string   `json:"idempotencyKey"`
	TxID           string   `json:"txId"`
	At             string   `json:"at"`
}

// Receipt is what every write returns: the asset after the change and the event it appended.
type Receipt struct {
	Evidence *Evidence    `json:"evidence"`
	Event    CustodyEvent `json:"event"`
	Approval *Approval    `json:"approval,omitempty"`
}

type RegisterRequest struct {
	IdempotencyKey   string   `json:"idempotencyKey"`
	Actor            Actor    `json:"actor"`
	ID               string   `json:"id"`
	Code             string   `json:"code"`
	CaseCode         string   `json:"caseCode"`
	Sha256           string   `json:"sha256"`
	CiphertextSha256 string   `json:"ciphertextSha256"`
	Locators         []string `json:"locators"`
	MediaType        string   `json:"mediaType"`
	MimeType         string   `json:"mimeType"`
	SizeBytes        int64    `json:"sizeBytes"`
	Source           string   `json:"source"`
	DeviceID         string   `json:"deviceId,omitempty"`
	ManifestSha256   string   `json:"manifestSha256,omitempty"`
	TsaTokenSha256   string   `json:"tsaTokenSha256,omitempty"`
	ParentID         string   `json:"parentId,omitempty"`
}

func (r *RegisterRequest) validate() error {
	checks := []error{
		r.Actor.validate(),
		match("id", r.ID, reUUID),
		match("code", r.Code, reEvCode),
		match("caseCode", r.CaseCode, reCaseCode),
		match("sha256", r.Sha256, reSha256),
		match("ciphertextSha256", r.CiphertextSha256, reSha256),
		oneOf("mediaType", r.MediaType, mediaTypes),
		need("mimeType", r.MimeType, 200),
		oneOf("source", r.Source, sources),
		optional("deviceId", r.DeviceID, 100),
		optionalMatch("manifestSha256", r.ManifestSha256, reSha256),
		optionalMatch("tsaTokenSha256", r.TsaTokenSha256, reSha256),
	}
	for _, err := range checks {
		if err != nil {
			return err
		}
	}
	if r.SizeBytes < 0 {
		return fail("INVALID", "sizeBytes must not be negative")
	}
	if len(r.Locators) == 0 || len(r.Locators) > 8 {
		return fail("INVALID", "locators must hold 1 to 8 entries")
	}
	for _, loc := range r.Locators {
		if err := need("locator", loc, 300); err != nil {
			return err
		}
	}
	if r.ParentID != "" {
		return match("parentId", r.ParentID, reUUID)
	}
	return nil
}

func evKey(l Ledger, id string) (string, error) { return l.Key("EVIDENCE", id) }

func loadEvidence(l Ledger, id string) (*Evidence, string, error) {
	if err := match("evidenceId", id, reUUID); err != nil {
		return nil, "", err
	}
	k, err := evKey(l, id)
	if err != nil {
		return nil, "", err
	}
	e, err := getJSON[Evidence](l, k)
	if err != nil {
		return nil, "", err
	}
	if e == nil {
		return nil, "", fail("NOT_FOUND", "evidence %s is not registered", id)
	}
	return e, k, nil
}

// appendEvent stores the next custody event, bumps the asset's seq, saves the asset and emits lv.<Type>.
func appendEvent(l Ledger, e *Evidence, evKeyStr string, ev CustodyEvent) (*Receipt, error) {
	at, err := txTime(l)
	if err != nil {
		return nil, err
	}
	e.Seq++
	ev.DocType = "custody"
	ev.EvidenceID = e.ID
	ev.Seq = e.Seq
	ev.TxID = l.TxID()
	ev.At = at
	e.TxID = ev.TxID
	k, err := l.Key("CUSTODY", e.ID, fmt.Sprintf("%010d", ev.Seq))
	if err != nil {
		return nil, err
	}
	if err := putJSON(l, k, ev); err != nil {
		return nil, err
	}
	if err := putJSON(l, evKeyStr, e); err != nil {
		return nil, err
	}
	payload, _ := json.Marshal(map[string]any{
		"evidenceId": e.ID, "seq": ev.Seq, "type": ev.Type, "holderOrg": e.HolderOrg, "status": e.Status,
	})
	if err := l.Emit("lv."+ev.Type, payload); err != nil {
		return nil, err
	}
	return &Receipt{Evidence: e, Event: ev}, nil
}

// RegisterEvidence records a sealed evidence item. Originals come from Police; FSL may register lab imports.
// A repeated hash inside the same case still registers but is flagged duplicateOf (spec §9.5).
func RegisterEvidence(l Ledger, raw string) (string, error) {
	var r RegisterRequest
	if err := json.Unmarshal([]byte(raw), &r); err != nil {
		return "", fail("INVALID", "request is not valid JSON")
	}
	return once(l, r.IdempotencyKey, func() (any, error) {
		if err := r.validate(); err != nil {
			return nil, err
		}
		org, err := callerOrg(l)
		if err != nil {
			return nil, err
		}
		if org != OrgPolice && org != OrgFSL {
			return nil, fail("FORBIDDEN_MSP", "only Police or FSL may register evidence")
		}
		k, err := evKey(l, r.ID)
		if err != nil {
			return nil, err
		}
		if prev, err := l.Get(k); err != nil {
			return nil, err
		} else if prev != nil {
			return nil, fail("ALREADY_REGISTERED", "evidence %s is already registered", r.ID)
		}
		// Device-signed captures must come from a device registered on the ledger and not revoked (spec §12.1).
		if r.Source == "DEVICE_SIGNED" {
			if r.DeviceID == "" || r.ManifestSha256 == "" {
				return nil, fail("INVALID", "DEVICE_SIGNED evidence needs deviceId and manifestSha256")
			}
			dk, err := l.Key("DEVICE", r.DeviceID)
			if err != nil {
				return nil, err
			}
			d, err := getJSON[Device](l, dk)
			if err != nil {
				return nil, err
			}
			if d == nil || d.Revoked {
				return nil, fail("DEVICE_NOT_TRUSTED", "device %s is not registered or is revoked", r.DeviceID)
			}
		}
		kind := "ORIGINAL"
		if r.ParentID != "" {
			parent, _, err := loadEvidence(l, r.ParentID)
			if err != nil {
				return nil, err
			}
			if parent.HolderOrg != org {
				return nil, fail("NOT_HOLDER", "only the holder of the parent may register a derivative")
			}
			kind = "DERIVATIVE"
		}
		dupOf := ""
		same, err := l.Scan("IDX_HASH", r.Sha256)
		if err != nil {
			return nil, err
		}
		for _, kv := range same {
			other, err := getJSON[Evidence](l, string(kv.Value))
			if err != nil {
				return nil, err
			}
			if other != nil && other.CaseCode == r.CaseCode {
				dupOf = other.ID
				break
			}
		}
		at, err := txTime(l)
		if err != nil {
			return nil, err
		}
		e := &Evidence{
			DocType: "evidence", ID: r.ID, Code: r.Code, CaseCode: r.CaseCode, Sha256: r.Sha256,
			CiphertextSha256: r.CiphertextSha256, Locators: r.Locators, MediaType: r.MediaType, MimeType: r.MimeType,
			SizeBytes: r.SizeBytes, Kind: kind, ParentID: r.ParentID, Source: r.Source, DeviceID: r.DeviceID,
			ManifestSha256: r.ManifestSha256, TsaTokenSha256: r.TsaTokenSha256,
			CollectorID: r.Actor.UserID, RegisteredAt: at, RegisteredByOrg: org, HolderOrg: org,
			HolderUserID: r.Actor.UserID, Status: StInCustody, DuplicateOf: dupOf,
		}
		for _, idx := range [][]string{{"IDX_CASE", r.CaseCode, r.ID}, {"IDX_HASH", r.Sha256, r.ID}} {
			ik, err := l.Key(idx[0], idx[1:]...)
			if err != nil {
				return nil, err
			}
			// The index value is the evidence key, so lookups need no second key construction.
			if err := l.Put(ik, []byte(k)); err != nil {
				return nil, err
			}
		}
		evType := "REGISTERED"
		if kind == "DERIVATIVE" {
			evType = "DERIVATIVE_REGISTERED"
		}
		return appendEvent(l, e, k, CustodyEvent{
			Type: evType, ActorOrg: org, ActorUserID: r.Actor.UserID, ActorRole: r.Actor.Role, ToOrg: org,
			IdempotencyKey: r.IdempotencyKey,
		})
	})
}

func GetEvidence(l Ledger, id string) (string, error) {
	e, _, err := loadEvidence(l, id)
	if err != nil {
		return "", err
	}
	b, err := json.Marshal(e)
	return string(b), err
}

type History struct {
	Evidence *Evidence      `json:"evidence"`
	Events   []CustodyEvent `json:"events"`
}

// GetEvidenceHistory returns the asset and its custody events in sequence order.
func GetEvidenceHistory(l Ledger, id string) (string, error) {
	e, _, err := loadEvidence(l, id)
	if err != nil {
		return "", err
	}
	kvs, err := l.Scan("CUSTODY", id)
	if err != nil {
		return "", err
	}
	h := History{Evidence: e, Events: make([]CustodyEvent, 0, len(kvs))}
	for _, kv := range kvs {
		var ev CustodyEvent
		if err := json.Unmarshal(kv.Value, &ev); err != nil {
			return "", err
		}
		h.Events = append(h.Events, ev)
	}
	b, err := json.Marshal(h)
	return string(b), err
}

func listByIndex(l Ledger, index, value string) (string, error) {
	kvs, err := l.Scan(index, value)
	if err != nil {
		return "", err
	}
	out := make([]*Evidence, 0, len(kvs))
	for _, kv := range kvs {
		e, err := getJSON[Evidence](l, string(kv.Value))
		if err != nil {
			return "", err
		}
		if e != nil {
			out = append(out, e)
		}
	}
	b, err := json.Marshal(out)
	return string(b), err
}

func QueryByCase(l Ledger, caseCode string) (string, error) {
	if err := match("caseCode", caseCode, reCaseCode); err != nil {
		return "", err
	}
	return listByIndex(l, "IDX_CASE", caseCode)
}

func FindByHash(l Ledger, sha256 string) (string, error) {
	if err := match("sha256", sha256, reSha256); err != nil {
		return "", err
	}
	return listByIndex(l, "IDX_HASH", sha256)
}
