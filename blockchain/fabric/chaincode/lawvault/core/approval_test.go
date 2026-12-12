package core

import (
	"encoding/json"
	"testing"
	"time"
)

const (
	kavya = "0193a1b2-0000-7000-8000-000000000005"
	rohan = "0193a1b2-0000-7000-8000-000000000006"
	ap1   = "0193a1b2-0000-7000-8000-0000000a0001"
	ap2   = "0193a1b2-0000-7000-8000-0000000a0002"
	ap3   = "0193a1b2-0000-7000-8000-0000000a0003"
	ap4   = "0193a1b2-0000-7000-8000-0000000a0004"
)

func ap(t *testing.T, fn func(Ledger, string) (string, error), l Ledger, req ApprovalRequest, wantCode string) *Approval {
	t.Helper()
	out, err := fn(l, js(req))
	if CodeOf(err) != wantCode || (wantCode == "" && err != nil) {
		t.Fatalf("want code %q, got err %v", wantCode, err)
	}
	if err != nil {
		return nil
	}
	var r ApprovalReceipt
	_ = json.Unmarshal([]byte(out), &r)
	return r.Approval
}

func TestTransferNeedsApprovalAndRequesterCannotApprove(t *testing.T) {
	l := NewMemLedger()
	register(t, l, evID, "reg")
	inv := Actor{UserID: meera, Role: "INVESTIGATOR"}
	sup := Actor{UserID: kavya, Role: "SUPERVISOR"}
	fsl := Actor{UserID: anil, Role: "FORENSIC_ANALYST"}

	// Without an approval the chaincode refuses an investigator's cross-org transfer.
	do(t, InitiateTransfer, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "t0", Actor: inv, EvidenceID: evID, ToOrg: OrgFSL, Reason: "Lab"}, "APPROVAL_REQUIRED")

	a := ap(t, CreateApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "c1", Actor: inv, ID: ap1, Kind: ApTransfer, EvidenceID: evID, ToOrg: OrgFSL, Reason: "Send to FSL"}, "")
	if a.Status != statusPending || a.Required != 1 {
		t.Fatalf("unexpected approval %+v", a)
	}
	ap(t, CreateApproval, l.As("FSLMSP"), ApprovalRequest{IdempotencyKey: "c2", Actor: fsl, ID: ap2, Kind: ApTransfer, EvidenceID: evID, ToOrg: OrgCourt, Reason: "x"}, "NOT_HOLDER")
	// Pending is not enough.
	do(t, InitiateTransfer, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "t1", Actor: inv, EvidenceID: evID, ToOrg: OrgFSL, Reason: "Lab", ApprovalID: ap1}, "APPROVAL_REQUIRED")
	// The requester can never approve, even with a supervisor role claimed for the same user.
	ap(t, DecideApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "d0", Actor: Actor{UserID: meera, Role: "SUPERVISOR"}, ApprovalID: ap1, Decision: "APPROVE"}, "SELF_APPROVAL")
	ap(t, DecideApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "d1", Actor: inv, ApprovalID: ap1, Decision: "APPROVE"}, "FORBIDDEN_ROLE")
	ap(t, DecideApproval, l.As("FSLMSP"), ApprovalRequest{IdempotencyKey: "d2", Actor: Actor{UserID: anil, Role: "SUPERVISOR"}, ApprovalID: ap1, Decision: "APPROVE"}, "FORBIDDEN_MSP")
	a = ap(t, DecideApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "d3", Actor: sup, ApprovalID: ap1, Decision: "APPROVE"}, "")
	if a.Status != statusApproved {
		t.Fatalf("one supervisor approves a transfer, got %s", a.Status)
	}
	// An approval covers only its own destination.
	do(t, InitiateTransfer, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "t2", Actor: inv, EvidenceID: evID, ToOrg: OrgCourt, Reason: "Court", ApprovalID: ap1}, "APPROVAL_MISMATCH")
	tr := do(t, InitiateTransfer, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "t3", Actor: inv, EvidenceID: evID, ToOrg: OrgFSL, Reason: "Lab", ApprovalID: ap1}, "")
	if tr.Event.ApprovalID != ap1 || tr.Approval == nil || tr.Approval.Status != statusExecuted || tr.Approval.ExecutedSeq != tr.Event.Seq {
		t.Fatalf("transfer must consume the approval, got %+v / %+v", tr.Event, tr.Approval)
	}
	// Used once only.
	do(t, CancelTransfer, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "x1", Actor: inv, EvidenceID: evID, TransferSeq: tr.Event.Seq}, "")
	do(t, InitiateTransfer, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "t4", Actor: inv, EvidenceID: evID, ToOrg: OrgFSL, Reason: "Lab", ApprovalID: ap1}, "APPROVAL_REQUIRED")
}

func TestApprovalExpiresAndCanBeCancelled(t *testing.T) {
	l := NewMemLedger()
	register(t, l, evID, "reg")
	inv := Actor{UserID: meera, Role: "INVESTIGATOR"}
	sup := Actor{UserID: kavya, Role: "SUPERVISOR"}
	ap(t, CreateApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "c1", Actor: inv, ID: ap1, Kind: ApTransfer, EvidenceID: evID, ToOrg: OrgFSL, Reason: "Lab"}, "")
	l.now = l.now.Add(approvalTTL)
	ap(t, DecideApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "d1", Actor: sup, ApprovalID: ap1, Decision: "APPROVE"}, "EXPIRED")

	ap(t, CreateApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "c2", Actor: inv, ID: ap2, Kind: ApTransfer, EvidenceID: evID, ToOrg: OrgFSL, Reason: "Lab"}, "")
	ap(t, CancelApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "x0", Actor: sup, ApprovalID: ap2}, "NOT_REQUESTER")
	a := ap(t, CancelApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "x1", Actor: inv, ApprovalID: ap2}, "")
	if a.Status != statusCancelled {
		t.Fatalf("want CANCELLED, got %s", a.Status)
	}
	ap(t, DecideApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "d2", Actor: sup, ApprovalID: ap2, Decision: "APPROVE"}, "BAD_STATE")
	// A rejection needs a note and ends the request.
	ap(t, CreateApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "c3", Actor: inv, ID: ap3, Kind: ApTransfer, EvidenceID: evID, ToOrg: OrgFSL, Reason: "Lab"}, "")
	ap(t, DecideApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "d3", Actor: sup, ApprovalID: ap3, Decision: "REJECT"}, "INVALID")
	a = ap(t, DecideApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "d4", Actor: sup, ApprovalID: ap3, Decision: "REJECT", Note: "Not yet"}, "")
	if a.Status != statusRejected {
		t.Fatalf("want REJECTED, got %s", a.Status)
	}
}

func TestLegalHoldBlocksDispositionAndTwoPersonRule(t *testing.T) {
	l := NewMemLedger()
	register(t, l, evID, "reg")
	inv := Actor{UserID: meera, Role: "INVESTIGATOR"}
	sup := Actor{UserID: kavya, Role: "SUPERVISOR"}
	sup2 := Actor{UserID: rohan, Role: "SUPERVISOR"}

	// Investigators need an approval to set a hold; supervisors set it directly.
	do(t, SetLegalHold, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "h0", Actor: inv, EvidenceID: evID, Reason: "Court order"}, "APPROVAL_REQUIRED")
	do(t, SetLegalHold, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "h1", Actor: sup, EvidenceID: evID, Reason: "Court order"}, "")

	// A hold blocks disposition, before and after approval.
	ap(t, CreateApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "c0", Actor: inv, ID: ap1, Kind: ApDisposition, EvidenceID: evID, Reason: "Case closed"}, "LEGAL_HOLD")
	do(t, DisposeEvidence, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "z0", Actor: sup, EvidenceID: evID, Reason: "Case closed"}, "LEGAL_HOLD")

	// Release needs an approval from another supervisor.
	do(t, ReleaseLegalHold, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "r0", Actor: sup, EvidenceID: evID, Reason: "Order lifted"}, "APPROVAL_REQUIRED")
	ap(t, CreateApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "c1", Actor: sup, ID: ap2, Kind: ApHoldRelease, EvidenceID: evID, Reason: "Order lifted"}, "")
	ap(t, DecideApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "d1", Actor: sup, ApprovalID: ap2, Decision: "APPROVE"}, "SELF_APPROVAL")
	ap(t, DecideApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "d2", Actor: sup2, ApprovalID: ap2, Decision: "APPROVE"}, "")
	rel := do(t, ReleaseLegalHold, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "r1", Actor: sup, EvidenceID: evID, Reason: "Order lifted", ApprovalID: ap2}, "")
	if rel.Evidence.LegalHold {
		t.Fatal("hold must be released")
	}

	// Disposition needs two different approvers.
	ap(t, CreateApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "c2", Actor: inv, ID: ap3, Kind: ApDisposition, EvidenceID: evID, Reason: "Case closed"}, "")
	a := ap(t, DecideApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "d3", Actor: sup, ApprovalID: ap3, Decision: "APPROVE"}, "")
	if a.Status != statusPending || a.Required != 2 {
		t.Fatalf("one approval is not enough for disposition, got %+v", a)
	}
	ap(t, DecideApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "d4", Actor: sup, ApprovalID: ap3, Decision: "APPROVE"}, "DUPLICATE_APPROVER")
	do(t, DisposeEvidence, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "z1", Actor: inv, EvidenceID: evID, Reason: "Case closed", ApprovalID: ap3}, "APPROVAL_REQUIRED")
	ap(t, DecideApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "d5", Actor: sup2, ApprovalID: ap3, Decision: "APPROVE"}, "")

	// A hold set after approval still blocks disposition.
	do(t, SetLegalHold, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "h2", Actor: sup, EvidenceID: evID, Reason: "New order"}, "")
	do(t, DisposeEvidence, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "z2", Actor: inv, EvidenceID: evID, Reason: "Case closed", ApprovalID: ap3}, "LEGAL_HOLD")
	ap(t, CreateApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "c3", Actor: sup, ID: ap4, Kind: ApHoldRelease, EvidenceID: evID, Reason: "Lifted"}, "")
	ap(t, DecideApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "d6", Actor: sup2, ApprovalID: ap4, Decision: "APPROVE"}, "")
	do(t, ReleaseLegalHold, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "r2", Actor: sup, EvidenceID: evID, Reason: "Lifted", ApprovalID: ap4}, "")

	d := do(t, DisposeEvidence, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "z3", Actor: inv, EvidenceID: evID, Reason: "Case closed", ApprovalID: ap3}, "")
	if d.Evidence.Status != StDisposed || d.Event.Type != "DISPOSED" {
		t.Fatalf("want DISPOSED, got %+v", d.Evidence)
	}
	do(t, InitiateTransfer, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "t9", Actor: sup, EvidenceID: evID, ToOrg: OrgFSL, Reason: "x"}, "BAD_STATE")
}

func TestPolicyCanRaiseButNeverLowerTheRules(t *testing.T) {
	l := NewMemLedger()
	register(t, l, evID, "reg")
	inv := Actor{UserID: meera, Role: "INVESTIGATOR"}
	sup := Actor{UserID: kavya, Role: "SUPERVISOR"}
	sup2 := Actor{UserID: rohan, Role: "SUPERVISOR"}
	base := ApprovalRequest{Actor: inv, Kind: ApTransfer, EvidenceID: evID, ToOrg: OrgFSL, Reason: "Lab"}
	with := func(key, id string, required, ttl int) ApprovalRequest {
		r := base
		r.IdempotencyKey, r.ID, r.Required, r.TTLHours = key, id, required, ttl
		return r
	}
	// Raised to two approvers and 24 h.
	a := ap(t, CreateApproval, l.As("PoliceMSP"), with("c1", ap1, 2, 24), "")
	if a.Required != 2 || a.ExpiresAt != l.now.UTC().Add(24*time.Hour).Format(time.RFC3339Nano) {
		t.Fatalf("policy not applied: %+v", a)
	}
	a = ap(t, DecideApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "d1", Actor: sup, ApprovalID: ap1, Decision: "APPROVE"}, "")
	if a.Status != statusPending {
		t.Fatalf("one of two approvals must stay pending, got %s", a.Status)
	}
	a = ap(t, DecideApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "d2", Actor: sup2, ApprovalID: ap1, Decision: "APPROVE"}, "")
	if a.Status != statusApproved {
		t.Fatalf("two approvals approve, got %s", a.Status)
	}
	// A lower count than the floor is ignored: disposition stays at two.
	d := base
	d.IdempotencyKey, d.ID, d.Kind, d.ToOrg, d.Required = "c2", ap2, ApDisposition, "", 1
	if a = ap(t, CreateApproval, l.As("PoliceMSP"), d, ""); a.Required != 2 {
		t.Fatalf("floor must hold, got %d", a.Required)
	}
	// Out of range: too many approvers, negative, longer than the chaincode TTL, negative TTL.
	ap(t, CreateApproval, l.As("PoliceMSP"), with("c3", ap3, maxApprovers+1, 0), "INVALID")
	ap(t, CreateApproval, l.As("PoliceMSP"), with("c4", ap3, -1, 0), "INVALID")
	ap(t, CreateApproval, l.As("PoliceMSP"), with("c5", ap3, 0, 73), "INVALID")
	ap(t, CreateApproval, l.As("PoliceMSP"), with("c6", ap3, 0, -2), "INVALID")
	// Defaults when the API sends nothing.
	if a = ap(t, CreateApproval, l.As("PoliceMSP"), with("c7", ap4, 0, 0), ""); a.Required != 1 ||
		a.ExpiresAt != l.now.UTC().Add(approvalTTL).Format(time.RFC3339Nano) {
		t.Fatalf("defaults changed: %+v", a)
	}
}
