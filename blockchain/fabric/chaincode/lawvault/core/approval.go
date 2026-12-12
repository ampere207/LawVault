package core

import (
	"encoding/json"
	"slices"
	"time"
)

// Approval kinds (spec §11.4). The required approver count is fixed here, never taken from the client.
const (
	ApTransfer      = "TRANSFER"
	ApHoldSet       = "LEGAL_HOLD_SET"
	ApHoldRelease   = "LEGAL_HOLD_RELEASE"
	ApDisposition   = "DISPOSITION"
	ApSealedAccess  = "SEALED_ACCESS"
	approvalTTL     = 72 * time.Hour
	maxApprovers    = 5
	approverRole    = "SUPERVISOR"
	statusPending   = "PENDING"
	statusApproved  = "APPROVED"
	statusRejected  = "REJECTED"
	statusCancelled = "CANCELLED"
	statusExecuted  = "EXECUTED"
)

var approvalKinds = []string{ApTransfer, ApHoldSet, ApHoldRelease, ApDisposition, ApSealedAccess}

func requiredApprovers(kind string) int {
	if kind == ApDisposition {
		return 2 // two-person rule
	}
	return 1
}

type ApprovalDecision struct {
	UserID   string `json:"userId"`
	Decision string `json:"decision"`
	Note     string `json:"note,omitempty"`
	At       string `json:"at"`
}

type Approval struct {
	DocType      string             `json:"docType"`
	ID           string             `json:"id"`
	Kind         string             `json:"kind"`
	EvidenceID   string             `json:"evidenceId"`
	RequesterID  string             `json:"requesterId"`
	RequesterOrg string             `json:"requesterOrg"`
	ToOrg        string             `json:"toOrg,omitempty"`
	Reason       string             `json:"reason"`
	Required     int                `json:"required"`
	Decisions    []ApprovalDecision `json:"decisions"`
	Status       string             `json:"status"`
	CreatedAt    string             `json:"createdAt"`
	ExpiresAt    string             `json:"expiresAt"`
	ExecutedSeq  int                `json:"executedSeq,omitempty"`
	TxID         string             `json:"txId"`
}

type ApprovalRequest struct {
	IdempotencyKey string `json:"idempotencyKey"`
	Actor          Actor  `json:"actor"`
	ID             string `json:"id,omitempty"`
	Kind           string `json:"kind,omitempty"`
	EvidenceID     string `json:"evidenceId,omitempty"`
	ToOrg          string `json:"toOrg,omitempty"`
	Reason         string `json:"reason,omitempty"`
	ApprovalID     string `json:"approvalId,omitempty"`
	Decision       string `json:"decision,omitempty"`
	Note           string `json:"note,omitempty"`
	// Policy from the API (approval_policies): may raise the approver count above the floor (max 5) and shorten
	// the validity (1..72 h). It can never lower either: requiredApprovers and approvalTTL are the floor here.
	Required int `json:"required,omitempty"`
	TTLHours int `json:"ttlHours,omitempty"`
}

// ApprovalReceipt is what approval writes return.
type ApprovalReceipt struct {
	Approval *Approval `json:"approval"`
}

func apKey(l Ledger, id string) (string, error) { return l.Key("APPROVAL", id) }

func loadApproval(l Ledger, id string) (*Approval, string, error) {
	if err := match("approvalId", id, reUUID); err != nil {
		return nil, "", err
	}
	k, err := apKey(l, id)
	if err != nil {
		return nil, "", err
	}
	a, err := getJSON[Approval](l, k)
	if err != nil {
		return nil, "", err
	}
	if a == nil {
		return nil, "", fail("NOT_FOUND", "approval %s does not exist", id)
	}
	return a, k, nil
}

func expired(l Ledger, a *Approval) (bool, error) {
	now, err := l.TxTime()
	if err != nil {
		return false, err
	}
	exp, err := time.Parse(time.RFC3339Nano, a.ExpiresAt)
	if err != nil {
		return false, err
	}
	return !now.UTC().Before(exp), nil
}

func saveApproval(l Ledger, k string, a *Approval) (*ApprovalReceipt, error) {
	a.TxID = l.TxID()
	if err := putJSON(l, k, a); err != nil {
		return nil, err
	}
	payload, _ := json.Marshal(map[string]any{"approvalId": a.ID, "evidenceId": a.EvidenceID, "kind": a.Kind, "status": a.Status})
	if err := l.Emit("lv.APPROVAL_"+a.Status, payload); err != nil {
		return nil, err
	}
	return &ApprovalReceipt{Approval: a}, nil
}

func approvalOp(l Ledger, raw string, fn func(org string, r *ApprovalRequest) (any, error)) (string, error) {
	var r ApprovalRequest
	if err := json.Unmarshal([]byte(raw), &r); err != nil {
		return "", fail("INVALID", "request is not valid JSON")
	}
	return once(l, r.IdempotencyKey, func() (any, error) {
		if err := r.Actor.validate(); err != nil {
			return nil, err
		}
		org, err := callerOrg(l)
		if err != nil {
			return nil, err
		}
		return fn(org, &r)
	})
}

// CreateApproval opens a request for an action that needs approval. Actions on custody need the holder organisation.
func CreateApproval(l Ledger, raw string) (string, error) {
	return approvalOp(l, raw, func(org string, r *ApprovalRequest) (any, error) {
		if err := match("id", r.ID, reUUID); err != nil {
			return nil, err
		}
		if err := oneOf("kind", r.Kind, approvalKinds); err != nil {
			return nil, err
		}
		if err := need("reason", r.Reason, 1000); err != nil {
			return nil, err
		}
		e, _, err := loadEvidence(l, r.EvidenceID)
		if err != nil {
			return nil, err
		}
		if r.Kind != ApSealedAccess {
			if err := mustHold(org, e); err != nil {
				return nil, err
			}
		}
		switch r.Kind {
		case ApTransfer:
			if err := oneOf("toOrg", r.ToOrg, orgs); err != nil {
				return nil, err
			}
			if r.ToOrg == e.HolderOrg {
				return nil, fail("INVALID", "a transfer approval is for another organisation")
			}
		case ApHoldSet:
			if e.LegalHold {
				return nil, fail("BAD_STATE", "legal hold is already set")
			}
		case ApHoldRelease:
			if !e.LegalHold {
				return nil, fail("BAD_STATE", "no legal hold is set")
			}
		case ApDisposition:
			if e.LegalHold {
				return nil, fail("LEGAL_HOLD", "evidence under legal hold cannot be disposed")
			}
		}
		if r.Kind != ApTransfer && r.ToOrg != "" {
			return nil, fail("INVALID", "toOrg is only for transfer approvals")
		}
		k, err := apKey(l, r.ID)
		if err != nil {
			return nil, err
		}
		if prev, err := l.Get(k); err != nil {
			return nil, err
		} else if prev != nil {
			return nil, fail("ALREADY_EXISTS", "approval %s already exists", r.ID)
		}
		required := requiredApprovers(r.Kind)
		if r.Required < 0 || r.Required > maxApprovers {
			return nil, fail("INVALID", "required must be 0..%d", maxApprovers)
		}
		if r.Required > required {
			required = r.Required
		}
		ttl := approvalTTL
		if r.TTLHours != 0 {
			if r.TTLHours < 1 || time.Duration(r.TTLHours)*time.Hour > approvalTTL {
				return nil, fail("INVALID", "ttlHours must be 1..%d", int(approvalTTL.Hours()))
			}
			ttl = time.Duration(r.TTLHours) * time.Hour
		}
		now, err := l.TxTime()
		if err != nil {
			return nil, err
		}
		a := &Approval{
			DocType: "approval", ID: r.ID, Kind: r.Kind, EvidenceID: e.ID, RequesterID: r.Actor.UserID,
			RequesterOrg: org, ToOrg: r.ToOrg, Reason: r.Reason, Required: required,
			Decisions: []ApprovalDecision{}, Status: statusPending,
			CreatedAt: now.UTC().Format(time.RFC3339Nano), ExpiresAt: now.UTC().Add(ttl).Format(time.RFC3339Nano),
		}
		return saveApproval(l, k, a)
	})
}

// DecideApproval records one supervisor's decision. The requester can never decide, and nobody counts twice.
func DecideApproval(l Ledger, raw string) (string, error) {
	return approvalOp(l, raw, func(org string, r *ApprovalRequest) (any, error) {
		a, k, err := loadApproval(l, r.ApprovalID)
		if err != nil {
			return nil, err
		}
		if err := oneOf("decision", r.Decision, []string{"APPROVE", "REJECT"}); err != nil {
			return nil, err
		}
		if err := optional("note", r.Note, 1000); err != nil {
			return nil, err
		}
		if r.Decision == "REJECT" {
			if err := need("note", r.Note, 1000); err != nil {
				return nil, err
			}
		}
		if a.Status != statusPending {
			return nil, fail("BAD_STATE", "approval is %s", a.Status)
		}
		if exp, err := expired(l, a); err != nil {
			return nil, err
		} else if exp {
			return nil, fail("EXPIRED", "approval expired at %s", a.ExpiresAt)
		}
		if r.Actor.Role != approverRole {
			return nil, fail("FORBIDDEN_ROLE", "only a supervisor may decide")
		}
		if org != a.RequesterOrg {
			return nil, fail("FORBIDDEN_MSP", "only %s supervisors may decide", a.RequesterOrg)
		}
		if r.Actor.UserID == a.RequesterID {
			return nil, fail("SELF_APPROVAL", "the requester cannot decide their own request")
		}
		if slices.ContainsFunc(a.Decisions, func(d ApprovalDecision) bool { return d.UserID == r.Actor.UserID }) {
			return nil, fail("DUPLICATE_APPROVER", "this approver has already decided")
		}
		at, err := txTime(l)
		if err != nil {
			return nil, err
		}
		a.Decisions = append(a.Decisions, ApprovalDecision{UserID: r.Actor.UserID, Decision: r.Decision, Note: r.Note, At: at})
		if r.Decision == "REJECT" {
			a.Status = statusRejected
		} else if approvals(a) >= a.Required {
			a.Status = statusApproved
		}
		return saveApproval(l, k, a)
	})
}

// CancelApproval: the requester withdraws a request that has not been used yet.
func CancelApproval(l Ledger, raw string) (string, error) {
	return approvalOp(l, raw, func(_ string, r *ApprovalRequest) (any, error) {
		a, k, err := loadApproval(l, r.ApprovalID)
		if err != nil {
			return nil, err
		}
		if a.RequesterID != r.Actor.UserID {
			return nil, fail("NOT_REQUESTER", "only the requester may cancel")
		}
		if a.Status != statusPending && a.Status != statusApproved {
			return nil, fail("BAD_STATE", "approval is %s", a.Status)
		}
		a.Status = statusCancelled
		return saveApproval(l, k, a)
	})
}

func GetApproval(l Ledger, id string) (string, error) {
	a, _, err := loadApproval(l, id)
	if err != nil {
		return "", err
	}
	b, err := json.Marshal(a)
	return string(b), err
}

func approvals(a *Approval) int {
	n := 0
	for _, d := range a.Decisions {
		if d.Decision == "APPROVE" {
			n++
		}
	}
	return n
}

// consume checks that an approved, unexpired request covers this exact step and marks it executed.
// It runs inside a custody step, so it commits (or fails) together with the custody event.
func consume(l Ledger, r *CustodyRequest, e *Evidence, kind string) error {
	if r.ApprovalID == "" {
		return fail("APPROVAL_REQUIRED", "this step needs an approved %s request", kind)
	}
	a, k, err := loadApproval(l, r.ApprovalID)
	if err != nil {
		return err
	}
	if a.Kind != kind || a.EvidenceID != e.ID {
		return fail("APPROVAL_MISMATCH", "approval %s does not cover this step", a.ID)
	}
	if a.Status != statusApproved {
		return fail("APPROVAL_REQUIRED", "approval is %s", a.Status)
	}
	if kind == ApTransfer && a.ToOrg != r.ToOrg {
		return fail("APPROVAL_MISMATCH", "approval is for a transfer to %s", a.ToOrg)
	}
	if exp, err := expired(l, a); err != nil {
		return err
	} else if exp {
		return fail("EXPIRED", "approval expired at %s", a.ExpiresAt)
	}
	a.Status = statusExecuted
	a.ExecutedSeq = e.Seq + 1
	a.TxID = l.TxID()
	return putJSON(l, k, a)
}
