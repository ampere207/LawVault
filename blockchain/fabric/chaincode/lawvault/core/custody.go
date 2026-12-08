package core

import (
	"encoding/json"
	"slices"
)

// CustodyRequest is the common body of every custody write; fields a function does not use must be empty.
type CustodyRequest struct {
	IdempotencyKey string   `json:"idempotencyKey"`
	Actor          Actor    `json:"actor"`
	EvidenceID     string   `json:"evidenceId"`
	ToOrg          string   `json:"toOrg,omitempty"`
	ToUserID       string   `json:"toUserId,omitempty"`
	Reason         string   `json:"reason,omitempty"`
	TransferSeq    int      `json:"transferSeq,omitempty"`
	CorrectsSeq    int      `json:"correctsSeq,omitempty"`
	SummaryHash    string   `json:"summaryHash,omitempty"`
	AnalysisRunIDs []string `json:"analysisRunIds,omitempty"`
	Result         string   `json:"result,omitempty"`
	ComputedSha256 string   `json:"computedSha256,omitempty"`
	ApprovalID     string   `json:"approvalId,omitempty"`
}

type step func(l Ledger, org string, r *CustodyRequest, e *Evidence) (CustodyEvent, error)

// custody runs one custody step: parse, validate the actor, load the asset, apply the rule, append the event.
func custody(l Ledger, raw string, fn step) (string, error) {
	var r CustodyRequest
	if err := json.Unmarshal([]byte(raw), &r); err != nil {
		return "", fail("INVALID", "request is not valid JSON")
	}
	return once(l, r.IdempotencyKey, func() (any, error) {
		if err := r.Actor.validate(); err != nil {
			return nil, err
		}
		if err := optional("reason", r.Reason, 1000); err != nil {
			return nil, err
		}
		org, err := callerOrg(l)
		if err != nil {
			return nil, err
		}
		e, k, err := loadEvidence(l, r.EvidenceID)
		if err != nil {
			return nil, err
		}
		ev, err := fn(l, org, &r, e)
		if err != nil {
			return nil, err
		}
		ev.ActorOrg, ev.ActorUserID, ev.ActorRole, ev.IdempotencyKey = org, r.Actor.UserID, r.Actor.Role, r.IdempotencyKey
		rec, err := appendEvent(l, e, k, ev)
		if err != nil || ev.ApprovalID == "" {
			return rec, err
		}
		rec.Approval, _, err = loadApproval(l, ev.ApprovalID)
		return rec, err
	})
}

// gate consumes the approval a step needs; the event then names the approval it used.
func gate(l Ledger, r *CustodyRequest, e *Evidence, kind string, ev *CustodyEvent) error {
	if err := consume(l, r, e, kind); err != nil {
		return err
	}
	ev.ApprovalID = r.ApprovalID
	return nil
}

func mustHold(org string, e *Evidence) error {
	if e.HolderOrg != org {
		return fail("NOT_HOLDER", "only the holder organisation (%s) may do this", e.HolderOrg)
	}
	return nil
}

func mustBe(e *Evidence, states ...string) error {
	if !slices.Contains(states, e.Status) {
		return fail("BAD_STATE", "evidence is %s", e.Status)
	}
	return nil
}

func pendingFor(org string, r *CustodyRequest, e *Evidence, kind string) error {
	if e.Pending == nil || e.Pending.Kind != kind {
		return fail("BAD_STATE", "no pending %s", kind)
	}
	if r.TransferSeq != e.Pending.Seq {
		return fail("STALE", "pending step is seq %d", e.Pending.Seq)
	}
	if e.Pending.ToOrg != org {
		return fail("NOT_RECIPIENT", "only %s may answer this step", e.Pending.ToOrg)
	}
	return nil
}

// InitiateTransfer starts a hand-over; the recipient must accept before the holder changes.
// A Police hand-over to another organisation needs an approved TRANSFER request unless a supervisor sends it
// (spec §11.3); FSL returning items to Police needs none.
func InitiateTransfer(l Ledger, raw string) (string, error) {
	return custody(l, raw, func(l Ledger, org string, r *CustodyRequest, e *Evidence) (CustodyEvent, error) {
		if err := mustHold(org, e); err != nil {
			return CustodyEvent{}, err
		}
		if err := mustBe(e, StInCustody); err != nil {
			return CustodyEvent{}, err
		}
		if err := oneOf("toOrg", r.ToOrg, orgs); err != nil {
			return CustodyEvent{}, err
		}
		if r.ToUserID != "" {
			if err := match("toUserId", r.ToUserID, reUUID); err != nil {
				return CustodyEvent{}, err
			}
		}
		if r.ToOrg == e.HolderOrg && (r.ToUserID == "" || r.ToUserID == e.HolderUserID) {
			return CustodyEvent{}, fail("INVALID", "a transfer inside the holder organisation needs a different toUserId")
		}
		if err := need("reason", r.Reason, 1000); err != nil {
			return CustodyEvent{}, err
		}
		ev := CustodyEvent{Type: "TRANSFER_INITIATED", FromOrg: e.HolderOrg, ToOrg: r.ToOrg, ToUserID: r.ToUserID, Reason: r.Reason}
		if r.ToOrg != e.HolderOrg && e.HolderOrg == OrgPolice && r.Actor.Role != approverRole {
			if err := gate(l, r, e, ApTransfer, &ev); err != nil {
				return CustodyEvent{}, err
			}
		}
		e.Status = StTransferPending
		e.Pending = &Pending{Seq: e.Seq + 1, ToOrg: r.ToOrg, ToUserID: r.ToUserID, Kind: "TRANSFER"}
		return ev, nil
	})
}

func AcceptTransfer(l Ledger, raw string) (string, error) {
	return custody(l, raw, func(_ Ledger, org string, r *CustodyRequest, e *Evidence) (CustodyEvent, error) {
		if err := pendingFor(org, r, e, "TRANSFER"); err != nil {
			return CustodyEvent{}, err
		}
		if e.Pending.ToUserID != "" && e.Pending.ToUserID != r.Actor.UserID {
			return CustodyEvent{}, fail("NOT_RECIPIENT", "this transfer is addressed to another user")
		}
		from, ref := e.HolderOrg, e.Pending.Seq
		e.HolderOrg, e.HolderUserID, e.Status, e.Pending = org, r.Actor.UserID, StInCustody, nil
		return CustodyEvent{Type: "TRANSFER_ACCEPTED", FromOrg: from, ToOrg: org, ToUserID: r.Actor.UserID, RefSeq: ref}, nil
	})
}

func RejectTransfer(l Ledger, raw string) (string, error) {
	return custody(l, raw, func(_ Ledger, org string, r *CustodyRequest, e *Evidence) (CustodyEvent, error) {
		if err := pendingFor(org, r, e, "TRANSFER"); err != nil {
			return CustodyEvent{}, err
		}
		if err := need("reason", r.Reason, 1000); err != nil {
			return CustodyEvent{}, err
		}
		ref := e.Pending.Seq
		e.Status, e.Pending = StInCustody, nil
		return CustodyEvent{Type: "TRANSFER_REJECTED", FromOrg: e.HolderOrg, ToOrg: org, Reason: r.Reason, RefSeq: ref}, nil
	})
}

func CancelTransfer(l Ledger, raw string) (string, error) {
	return custody(l, raw, func(_ Ledger, org string, r *CustodyRequest, e *Evidence) (CustodyEvent, error) {
		if err := mustHold(org, e); err != nil {
			return CustodyEvent{}, err
		}
		if e.Pending == nil || e.Pending.Kind != "TRANSFER" || r.TransferSeq != e.Pending.Seq {
			return CustodyEvent{}, fail("STALE", "no matching pending transfer")
		}
		ref, to := e.Pending.Seq, e.Pending.ToOrg
		e.Status, e.Pending = StInCustody, nil
		return CustodyEvent{Type: "TRANSFER_CANCELLED", FromOrg: org, ToOrg: to, Reason: r.Reason, RefSeq: ref}, nil
	})
}

func StartExamination(l Ledger, raw string) (string, error) {
	return custody(l, raw, func(_ Ledger, org string, _ *CustodyRequest, e *Evidence) (CustodyEvent, error) {
		if org != OrgFSL {
			return CustodyEvent{}, fail("FORBIDDEN_MSP", "only FSL examines evidence")
		}
		if err := mustHold(org, e); err != nil {
			return CustodyEvent{}, err
		}
		if err := mustBe(e, StInCustody); err != nil {
			return CustodyEvent{}, err
		}
		e.Status = StUnderExam
		return CustodyEvent{Type: "EXAMINATION_STARTED"}, nil
	})
}

func CompleteExamination(l Ledger, raw string) (string, error) {
	return custody(l, raw, func(_ Ledger, org string, r *CustodyRequest, e *Evidence) (CustodyEvent, error) {
		if org != OrgFSL {
			return CustodyEvent{}, fail("FORBIDDEN_MSP", "only FSL examines evidence")
		}
		if err := mustBe(e, StUnderExam); err != nil {
			return CustodyEvent{}, err
		}
		if err := match("summaryHash", r.SummaryHash, reSha256); err != nil {
			return CustodyEvent{}, err
		}
		if len(r.AnalysisRunIDs) > 100 {
			return CustodyEvent{}, fail("INVALID", "too many analysisRunIds")
		}
		for _, id := range r.AnalysisRunIDs {
			if err := match("analysisRunId", id, reID); err != nil {
				return CustodyEvent{}, err
			}
		}
		e.Status = StInCustody
		return CustodyEvent{Type: "EXAMINATION_COMPLETED", SummaryHash: r.SummaryHash, AnalysisRunIDs: r.AnalysisRunIDs}, nil
	})
}

func SubmitToCourt(l Ledger, raw string) (string, error) {
	return custody(l, raw, func(_ Ledger, org string, r *CustodyRequest, e *Evidence) (CustodyEvent, error) {
		if err := mustHold(org, e); err != nil {
			return CustodyEvent{}, err
		}
		if org == OrgCourt {
			return CustodyEvent{}, fail("BAD_STATE", "the court already holds this evidence")
		}
		if err := mustBe(e, StInCustody); err != nil {
			return CustodyEvent{}, err
		}
		e.Status = StSubmittedCourt
		e.Pending = &Pending{Seq: e.Seq + 1, ToOrg: OrgCourt, Kind: "COURT"}
		return CustodyEvent{Type: "SUBMITTED_TO_COURT", FromOrg: org, ToOrg: OrgCourt, Reason: r.Reason}, nil
	})
}

func AcknowledgeCourtReceipt(l Ledger, raw string) (string, error) {
	return custody(l, raw, func(_ Ledger, org string, r *CustodyRequest, e *Evidence) (CustodyEvent, error) {
		if err := pendingFor(org, r, e, "COURT"); err != nil {
			return CustodyEvent{}, err
		}
		from, ref := e.HolderOrg, e.Pending.Seq
		e.HolderOrg, e.HolderUserID, e.Pending = OrgCourt, r.Actor.UserID, nil
		return CustodyEvent{Type: "COURT_ACKNOWLEDGED", FromOrg: from, ToOrg: OrgCourt, RefSeq: ref}, nil
	})
}

func RecordIntegrityCheck(l Ledger, raw string) (string, error) {
	return custody(l, raw, func(l Ledger, org string, r *CustodyRequest, e *Evidence) (CustodyEvent, error) {
		if err := mustHold(org, e); err != nil {
			return CustodyEvent{}, err
		}
		if err := oneOf("result", r.Result, []string{"PASS", "FAIL"}); err != nil {
			return CustodyEvent{}, err
		}
		if err := match("computedSha256", r.ComputedSha256, reSha256); err != nil {
			return CustodyEvent{}, err
		}
		if r.Result == "PASS" && r.ComputedSha256 != e.Sha256 {
			return CustodyEvent{}, fail("INVALID", "a PASS must report the registered hash")
		}
		at, err := txTime(l)
		if err != nil {
			return CustodyEvent{}, err
		}
		e.Integrity = &IntegrityMark{Result: r.Result, ComputedSha256: r.ComputedSha256, CheckedAt: at}
		t := "INTEGRITY_VERIFIED"
		if r.Result == "FAIL" {
			t = "INTEGRITY_FAILED"
		}
		return CustodyEvent{Type: t, Result: r.Result, ComputedSha256: r.ComputedSha256}, nil
	})
}

// RecordRecovery records that a MISSING or CORRUPT stored copy was restored from a verified copy (spec §17). The
// event carries the ciphertext SHA-256 the restored copy was read back with; the registered plaintext hash and the
// custody state are unchanged.
func RecordRecovery(l Ledger, raw string) (string, error) {
	return custody(l, raw, func(_ Ledger, org string, r *CustodyRequest, e *Evidence) (CustodyEvent, error) {
		if err := mustHold(org, e); err != nil {
			return CustodyEvent{}, err
		}
		if err := need("reason", r.Reason, 1000); err != nil {
			return CustodyEvent{}, err
		}
		if err := match("computedSha256", r.ComputedSha256, reSha256); err != nil {
			return CustodyEvent{}, err
		}
		return CustodyEvent{Type: "RECOVERED_FROM_REPLICA", Reason: r.Reason, Result: "PASS", ComputedSha256: r.ComputedSha256}, nil
	})
}

// SetLegalHold: a supervisor sets a hold directly; anyone else needs an approved LEGAL_HOLD_SET request.
func SetLegalHold(l Ledger, raw string) (string, error) {
	return custody(l, raw, func(l Ledger, org string, r *CustodyRequest, e *Evidence) (CustodyEvent, error) {
		if err := mustHold(org, e); err != nil {
			return CustodyEvent{}, err
		}
		if e.LegalHold {
			return CustodyEvent{}, fail("BAD_STATE", "legal hold is already set")
		}
		if err := need("reason", r.Reason, 1000); err != nil {
			return CustodyEvent{}, err
		}
		ev := CustodyEvent{Type: "LEGAL_HOLD_SET", Reason: r.Reason}
		if r.Actor.Role != approverRole {
			if err := gate(l, r, e, ApHoldSet, &ev); err != nil {
				return CustodyEvent{}, err
			}
		}
		e.LegalHold = true
		return ev, nil
	})
}

// ReleaseLegalHold always needs an approved LEGAL_HOLD_RELEASE request (a second supervisor, spec §11.3).
func ReleaseLegalHold(l Ledger, raw string) (string, error) {
	return custody(l, raw, func(l Ledger, org string, r *CustodyRequest, e *Evidence) (CustodyEvent, error) {
		if err := mustHold(org, e); err != nil {
			return CustodyEvent{}, err
		}
		if !e.LegalHold {
			return CustodyEvent{}, fail("BAD_STATE", "no legal hold is set")
		}
		if err := need("reason", r.Reason, 1000); err != nil {
			return CustodyEvent{}, err
		}
		ev := CustodyEvent{Type: "LEGAL_HOLD_RELEASED", Reason: r.Reason}
		if err := gate(l, r, e, ApHoldRelease, &ev); err != nil {
			return CustodyEvent{}, err
		}
		e.LegalHold = false
		return ev, nil
	})
}

// DisposeEvidence ends an item's life: it needs a two-person DISPOSITION approval and is blocked by a legal hold.
// The ledger record and history stay; the API destroys the content key (crypto-shredding) after this commits.
func DisposeEvidence(l Ledger, raw string) (string, error) {
	return custody(l, raw, func(l Ledger, org string, r *CustodyRequest, e *Evidence) (CustodyEvent, error) {
		if err := mustHold(org, e); err != nil {
			return CustodyEvent{}, err
		}
		if e.LegalHold {
			return CustodyEvent{}, fail("LEGAL_HOLD", "evidence under legal hold cannot be disposed")
		}
		if err := mustBe(e, StInCustody); err != nil {
			return CustodyEvent{}, err
		}
		if err := need("reason", r.Reason, 1000); err != nil {
			return CustodyEvent{}, err
		}
		ev := CustodyEvent{Type: "DISPOSED", Reason: r.Reason}
		if err := gate(l, r, e, ApDisposition, &ev); err != nil {
			return CustodyEvent{}, err
		}
		e.Status = StDisposed
		return ev, nil
	})
}

// AppendCorrection annotates an earlier event; history itself is never rewritten.
func AppendCorrection(l Ledger, raw string) (string, error) {
	return custody(l, raw, func(l Ledger, org string, r *CustodyRequest, e *Evidence) (CustodyEvent, error) {
		if r.CorrectsSeq < 1 || r.CorrectsSeq > e.Seq {
			return CustodyEvent{}, fail("INVALID", "correctsSeq must name an existing event")
		}
		if err := need("reason", r.Reason, 1000); err != nil {
			return CustodyEvent{}, err
		}
		if e.HolderOrg != org {
			k, err := l.Key("CUSTODY", e.ID, padSeq(r.CorrectsSeq))
			if err != nil {
				return CustodyEvent{}, err
			}
			orig, err := getJSON[CustodyEvent](l, k)
			if err != nil {
				return CustodyEvent{}, err
			}
			if orig == nil || orig.ActorOrg != org {
				return CustodyEvent{}, fail("NOT_HOLDER", "only the holder or the original actor's organisation may correct")
			}
		}
		return CustodyEvent{Type: "CORRECTION", RefSeq: r.CorrectsSeq, Reason: r.Reason}, nil
	})
}
