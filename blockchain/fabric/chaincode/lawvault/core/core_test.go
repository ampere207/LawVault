package core

import (
	"encoding/json"
	"strings"
	"testing"
)

const (
	evID   = "0193a1b2-0000-7000-8000-00000000e001"
	evID2  = "0193a1b2-0000-7000-8000-00000000e002"
	meera  = "0193a1b2-0000-7000-8000-000000000002"
	anil   = "0193a1b2-0000-7000-8000-000000000003"
	judge  = "0193a1b2-0000-7000-8000-000000000004"
	sha    = "9f2c4e7a1b3d5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8"
	shaCt  = "0000000000000000000000000000000000000000000000000000000000000001"
	caseLV = "LV-CASE-2026-0001"
)

func js(v any) string { b, _ := json.Marshal(v); return string(b) }

func register(t *testing.T, l *MemLedger, id, key string) Receipt {
	t.Helper()
	out, err := RegisterEvidence(l.As("PoliceMSP"), js(RegisterRequest{
		IdempotencyKey: key, Actor: Actor{UserID: meera, Role: "INVESTIGATOR"}, ID: id, Code: "LV-EV-2026-000001",
		CaseCode: caseLV, Sha256: sha, CiphertextSha256: shaCt, Locators: []string{"bafy...", "sha256/x.lvenc"},
		MediaType: "IMAGE", MimeType: "image/jpeg", SizeBytes: 10, Source: "WEB_UPLOAD",
	}))
	if err != nil {
		t.Fatalf("register: %v", err)
	}
	var r Receipt
	_ = json.Unmarshal([]byte(out), &r)
	return r
}

func do(t *testing.T, fn func(Ledger, string) (string, error), l Ledger, req CustodyRequest, wantCode string) Receipt {
	t.Helper()
	out, err := fn(l, js(req))
	if CodeOf(err) != wantCode || (wantCode == "" && err != nil) {
		t.Fatalf("want code %q, got err %v", wantCode, err)
	}
	var r Receipt
	if err == nil {
		_ = json.Unmarshal([]byte(out), &r)
	}
	return r
}

func TestRegisterIsIdempotentAndFlagsDuplicates(t *testing.T) {
	l := NewMemLedger()
	r := register(t, l, evID, "reg-1")
	if r.Evidence.HolderOrg != OrgPolice || r.Evidence.Status != StInCustody || r.Event.Type != "REGISTERED" {
		t.Fatalf("unexpected receipt %+v", r)
	}
	again := register(t, l, evID, "reg-1")
	if again.Event.TxID != r.Event.TxID || len(l.Events) != 1 {
		t.Fatal("a repeated idempotency key must return the first result without writing")
	}
	if _, err := RegisterEvidence(l.As("PoliceMSP"), strings.Replace(js(RegisterRequest{
		IdempotencyKey: "reg-x", Actor: Actor{UserID: meera, Role: "INVESTIGATOR"}, ID: evID, Code: "LV-EV-2026-000001",
		CaseCode: caseLV, Sha256: sha, CiphertextSha256: shaCt, Locators: []string{"a"}, MediaType: "IMAGE",
		MimeType: "image/jpeg", Source: "WEB_UPLOAD",
	}), "", "", 0)); CodeOf(err) != "ALREADY_REGISTERED" {
		t.Fatalf("re-registering the same id must fail, got %v", err)
	}
	dup := register(t, l, evID2, "reg-2")
	if dup.Evidence.DuplicateOf != evID {
		t.Fatal("same hash in the same case must be flagged duplicateOf")
	}
	found, _ := FindByHash(l, sha)
	if !strings.Contains(found, evID) || !strings.Contains(found, evID2) {
		t.Fatal("FindByHash must list both occurrences")
	}
	byCase, _ := QueryByCase(l, caseLV)
	if strings.Count(byCase, `"docType":"evidence"`) != 2 {
		t.Fatal("QueryByCase must list both items")
	}
}

func TestRegisterRules(t *testing.T) {
	l := NewMemLedger()
	base := RegisterRequest{
		IdempotencyKey: "k", Actor: Actor{UserID: meera, Role: "INVESTIGATOR"}, ID: evID, Code: "LV-EV-2026-000001",
		CaseCode: caseLV, Sha256: sha, CiphertextSha256: shaCt, Locators: []string{"a"}, MediaType: "IMAGE",
		MimeType: "image/jpeg", Source: "WEB_UPLOAD",
	}
	if _, err := RegisterEvidence(l.As("CourtMSP"), js(base)); CodeOf(err) != "FORBIDDEN_MSP" {
		t.Fatalf("court must not register, got %v", err)
	}
	if _, err := RegisterEvidence(l.As("OtherMSP"), js(base)); CodeOf(err) != "FORBIDDEN_MSP" {
		t.Fatalf("unknown MSP must be refused, got %v", err)
	}
	bad := base
	bad.Sha256 = "ABC"
	if _, err := RegisterEvidence(l.As("PoliceMSP"), js(bad)); CodeOf(err) != "INVALID" {
		t.Fatalf("malformed hash must be refused, got %v", err)
	}
	bad = base
	bad.Actor.Role = "SYSTEM_ADMIN"
	if _, err := RegisterEvidence(l.As("PoliceMSP"), js(bad)); CodeOf(err) != "INVALID" {
		t.Fatalf("admins never act on evidence, got %v", err)
	}
	if _, err := RegisterEvidence(l, "{"); CodeOf(err) != "INVALID" {
		t.Fatal("bad JSON must be refused")
	}
}

func TestCustodyChainPoliceToFSLToCourt(t *testing.T) {
	l := NewMemLedger()
	register(t, l, evID, "reg")
	police := Actor{UserID: meera, Role: "SUPERVISOR"}
	fsl := Actor{UserID: anil, Role: "FORENSIC_ANALYST"}
	court := Actor{UserID: judge, Role: "LEGAL_REVIEWER"}

	do(t, InitiateTransfer, l.As("FSLMSP"), CustodyRequest{IdempotencyKey: "t0", Actor: fsl, EvidenceID: evID, ToOrg: OrgFSL, Reason: "x"}, "NOT_HOLDER")
	tr := do(t, InitiateTransfer, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "t1", Actor: police, EvidenceID: evID, ToOrg: OrgFSL, Reason: "Examination"}, "")
	if tr.Evidence.Status != StTransferPending || tr.Evidence.Pending.Seq != 2 {
		t.Fatalf("pending transfer expected, got %+v", tr.Evidence)
	}
	do(t, SetLegalHold, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "h1", Actor: police, EvidenceID: evID, Reason: "Court order"}, "")
	do(t, AcceptTransfer, l.As("CourtMSP"), CustodyRequest{IdempotencyKey: "a0", Actor: court, EvidenceID: evID, TransferSeq: 2}, "NOT_RECIPIENT")
	do(t, AcceptTransfer, l.As("FSLMSP"), CustodyRequest{IdempotencyKey: "a1", Actor: fsl, EvidenceID: evID, TransferSeq: 1}, "STALE")
	acc := do(t, AcceptTransfer, l.As("FSLMSP"), CustodyRequest{IdempotencyKey: "a2", Actor: fsl, EvidenceID: evID, TransferSeq: 2}, "")
	if acc.Evidence.HolderOrg != OrgFSL || acc.Evidence.Status != StInCustody || !acc.Evidence.LegalHold {
		t.Fatalf("FSL should hold it now, got %+v", acc.Evidence)
	}
	do(t, CompleteExamination, l.As("FSLMSP"), CustodyRequest{IdempotencyKey: "e0", Actor: fsl, EvidenceID: evID, SummaryHash: sha}, "BAD_STATE")
	do(t, StartExamination, l.As("FSLMSP"), CustodyRequest{IdempotencyKey: "e1", Actor: fsl, EvidenceID: evID}, "")
	do(t, CompleteExamination, l.As("FSLMSP"), CustodyRequest{IdempotencyKey: "e2", Actor: fsl, EvidenceID: evID, SummaryHash: sha, AnalysisRunIDs: []string{"run-1"}}, "")
	do(t, RecordIntegrityCheck, l.As("FSLMSP"), CustodyRequest{IdempotencyKey: "i1", Actor: fsl, EvidenceID: evID, Result: "PASS", ComputedSha256: shaCt}, "INVALID")
	do(t, RecordIntegrityCheck, l.As("FSLMSP"), CustodyRequest{IdempotencyKey: "i2", Actor: fsl, EvidenceID: evID, Result: "PASS", ComputedSha256: sha}, "")
	do(t, RecordRecovery, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "r0", Actor: police, EvidenceID: evID, Reason: "S3 copy restored", ComputedSha256: shaCt}, "NOT_HOLDER")
	do(t, RecordRecovery, l.As("FSLMSP"), CustodyRequest{IdempotencyKey: "r1", Actor: fsl, EvidenceID: evID, ComputedSha256: shaCt}, "INVALID")
	do(t, RecordRecovery, l.As("FSLMSP"), CustodyRequest{IdempotencyKey: "r2", Actor: fsl, EvidenceID: evID, Reason: "S3 copy restored", ComputedSha256: "nothex"}, "INVALID")
	rec := do(t, RecordRecovery, l.As("FSLMSP"), CustodyRequest{IdempotencyKey: "r3", Actor: fsl, EvidenceID: evID, Reason: "S3 copy restored", ComputedSha256: shaCt}, "")
	if rec.Event.Type != "RECOVERED_FROM_REPLICA" || rec.Evidence.Sha256 != sha {
		t.Fatalf("recovery event wrong: %+v", rec.Event)
	}
	sub := do(t, SubmitToCourt, l.As("FSLMSP"), CustodyRequest{IdempotencyKey: "c1", Actor: fsl, EvidenceID: evID, Reason: "Charge sheet"}, "")
	ack := do(t, AcknowledgeCourtReceipt, l.As("CourtMSP"), CustodyRequest{IdempotencyKey: "c2", Actor: court, EvidenceID: evID, TransferSeq: sub.Evidence.Pending.Seq}, "")
	if ack.Evidence.HolderOrg != OrgCourt || ack.Evidence.Status != StSubmittedCourt {
		t.Fatalf("court should hold it, got %+v", ack.Evidence)
	}
	do(t, AppendCorrection, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "x1", Actor: police, EvidenceID: evID, CorrectsSeq: 2, Reason: "Wrong reason text"}, "")
	do(t, AppendCorrection, l.As("FSLMSP"), CustodyRequest{IdempotencyKey: "x2", Actor: fsl, EvidenceID: evID, CorrectsSeq: 2, Reason: "no"}, "NOT_HOLDER")

	out, err := GetEvidenceHistory(l, evID)
	if err != nil {
		t.Fatal(err)
	}
	var h History
	_ = json.Unmarshal([]byte(out), &h)
	var types []string
	for i, ev := range h.Events {
		if ev.Seq != i+1 {
			t.Fatalf("events must be ordered by seq, got %d at %d", ev.Seq, i)
		}
		types = append(types, ev.Type)
	}
	want := "REGISTERED TRANSFER_INITIATED LEGAL_HOLD_SET TRANSFER_ACCEPTED EXAMINATION_STARTED EXAMINATION_COMPLETED " +
		"INTEGRITY_VERIFIED RECOVERED_FROM_REPLICA SUBMITTED_TO_COURT COURT_ACKNOWLEDGED CORRECTION"
	if strings.Join(types, " ") != want {
		t.Fatalf("history\n got %s\nwant %s", strings.Join(types, " "), want)
	}
}

func TestRejectAndCancel(t *testing.T) {
	l := NewMemLedger()
	register(t, l, evID, "reg")
	police := Actor{UserID: meera, Role: "SUPERVISOR"}
	fsl := Actor{UserID: anil, Role: "FORENSIC_ANALYST"}
	do(t, InitiateTransfer, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "t1", Actor: police, EvidenceID: evID, ToOrg: OrgPolice, Reason: "x"}, "INVALID")
	do(t, InitiateTransfer, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "t2", Actor: police, EvidenceID: evID, ToOrg: OrgFSL, Reason: "x"}, "")
	do(t, InitiateTransfer, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "t3", Actor: police, EvidenceID: evID, ToOrg: OrgFSL, Reason: "x"}, "BAD_STATE")
	r := do(t, RejectTransfer, l.As("FSLMSP"), CustodyRequest{IdempotencyKey: "r1", Actor: fsl, EvidenceID: evID, TransferSeq: 2, Reason: "Wrong lab"}, "")
	if r.Evidence.HolderOrg != OrgPolice || r.Evidence.Pending != nil {
		t.Fatal("a rejected transfer leaves the holder unchanged")
	}
	do(t, InitiateTransfer, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "t4", Actor: police, EvidenceID: evID, ToOrg: OrgFSL, Reason: "x"}, "")
	c := do(t, CancelTransfer, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "c1", Actor: police, EvidenceID: evID, TransferSeq: 4}, "")
	if c.Evidence.Status != StInCustody || c.Event.RefSeq != 4 {
		t.Fatalf("cancel should restore custody, got %+v", c)
	}
}

func TestRegistries(t *testing.T) {
	l := NewMemLedger()
	if _, err := RecordAuditBatch(l.As("PoliceMSP"), js(map[string]any{"idempotencyKey": "b1", "id": "batch-1", "fromSeq": 1, "toSeq": 500, "merkleRoot": sha})); err != nil {
		t.Fatal(err)
	}
	if _, err := RecordAuditBatch(l.As("PoliceMSP"), js(map[string]any{"idempotencyKey": "b2", "id": "batch-1", "fromSeq": 1, "toSeq": 500, "merkleRoot": sha})); CodeOf(err) != "ALREADY_REGISTERED" {
		t.Fatal("audit batches are write-once")
	}
	dev := map[string]any{"idempotencyKey": "d1", "id": "dev-1", "ownerUserId": meera, "publicKeyPem": "-----BEGIN PUBLIC KEY-----"}
	if _, err := RegisterDevice(l.As("CourtMSP"), js(dev)); CodeOf(err) != "FORBIDDEN_MSP" {
		t.Fatal("court does not register devices")
	}
	if _, err := RegisterDevice(l.As("PoliceMSP"), js(dev)); err != nil {
		t.Fatal(err)
	}
	if _, err := RevokeDevice(l.As("FSLMSP"), js(map[string]any{"idempotencyKey": "v1", "id": "dev-1", "reason": "lost"})); CodeOf(err) != "FORBIDDEN_MSP" {
		t.Fatal("only the registering org revokes")
	}
	out, err := RevokeDevice(l.As("PoliceMSP"), js(map[string]any{"idempotencyKey": "v2", "id": "dev-1", "reason": "lost"}))
	if err != nil || !strings.Contains(out, `"revoked":true`) {
		t.Fatalf("revoke failed: %v %s", err, out)
	}
	if _, err := RegisterDossier(l.As("PoliceMSP"), js(map[string]any{"idempotencyKey": "s1", "id": "LV-DOS-1", "caseCode": caseLV, "pdfSha256": sha, "manifestSha256": sha, "evidenceIds": []string{evID}, "generatorVersion": "0.1"})); err != nil {
		t.Fatal(err)
	}
	if _, err := GetDossier(l, "nope"); CodeOf(err) != "NOT_FOUND" {
		t.Fatal("missing dossier must be NOT_FOUND")
	}
}

func TestRecordAnchor(t *testing.T) {
	l := NewMemLedger()
	tx := "0x" + strings.Repeat("ab", 32)
	ok := map[string]any{"idempotencyKey": "a1", "id": "anchor-1", "batchId": 1, "fromBlock": 3, "toBlock": 9, "eventCount": 12, "merkleRoot": sha, "network": "POLYGON_AMOY", "externalTxHash": tx}
	out, err := RecordAnchor(l.As("PoliceMSP"), js(ok))
	if err != nil || !strings.Contains(out, `"docType":"anchor"`) || !strings.Contains(out, `"org":"POLICE"`) {
		t.Fatalf("record failed: %v %s", err, out)
	}
	again := map[string]any{}
	for k, v := range ok {
		again[k] = v
	}
	again["idempotencyKey"] = "a2"
	if _, err := RecordAnchor(l.As("PoliceMSP"), js(again)); CodeOf(err) != "ALREADY_REGISTERED" {
		t.Fatal("anchors are write-once")
	}
	if out2, err := RecordAnchor(l.As("PoliceMSP"), js(ok)); err != nil || out2 != out {
		t.Fatal("same idempotency key must replay the first result")
	}
	for name, change := range map[string]map[string]any{
		"bad root":       {"merkleRoot": "xyz"},
		"bad network":    {"network": "ETHEREUM"},
		"bad tx":         {"externalTxHash": "0x12"},
		"no events":      {"eventCount": 0},
		"reversed range": {"fromBlock": 10, "toBlock": 2},
		"batch zero":     {"batchId": 0},
	} {
		req := map[string]any{}
		for k, v := range ok {
			req[k] = v
		}
		req["idempotencyKey"], req["id"] = "x-"+name, "anchor-"+strings.ReplaceAll(name, " ", "-")
		for k, v := range change {
			req[k] = v
		}
		if _, err := RecordAnchor(l.As("PoliceMSP"), js(req)); CodeOf(err) != "INVALID" {
			t.Fatalf("%s: want INVALID, got %v", name, err)
		}
	}
	ots := map[string]any{"idempotencyKey": "o1", "id": "anchor-2", "batchId": 2, "fromBlock": 9, "toBlock": 9, "eventCount": 1, "merkleRoot": sha, "network": "OTS", "externalTxHash": ""}
	if _, err := RecordAnchor(l.As("FSLMSP"), js(ots)); err != nil {
		t.Fatalf("OTS anchors carry no EVM tx: %v", err)
	}
	if _, err := RecordAnchor(l.As("OtherMSP"), js(map[string]any{"idempotencyKey": "z", "id": "anchor-3"})); CodeOf(err) != "FORBIDDEN_MSP" {
		t.Fatal("unknown MSP refused")
	}
	if got, err := GetAnchor(l, "anchor-1"); err != nil || got != out {
		t.Fatalf("GetAnchor: %v", err)
	}
}

func TestDeviceSignedNeedsTrustedDevice(t *testing.T) {
	l := NewMemLedger()
	req := RegisterRequest{
		IdempotencyKey: "k1", Actor: Actor{UserID: meera, Role: "FIELD_OFFICER"}, ID: evID, Code: "LV-EV-2026-000001",
		CaseCode: caseLV, Sha256: sha, CiphertextSha256: shaCt, Locators: []string{"bafy..."},
		MediaType: "IMAGE", MimeType: "image/jpeg", SizeBytes: 10, Source: "DEVICE_SIGNED",
		DeviceID: "LV-DEV-1", ManifestSha256: sha, TsaTokenSha256: shaCt,
	}
	if _, err := RegisterEvidence(l.As("PoliceMSP"), js(req)); CodeOf(err) != "DEVICE_NOT_TRUSTED" {
		t.Fatalf("unknown device must be refused, got %v", err)
	}
	dev := map[string]any{"idempotencyKey": "d1", "id": "LV-DEV-1", "ownerUserId": meera, "publicKeyPem": "-----BEGIN PUBLIC KEY-----"}
	if _, err := RegisterDevice(l.As("PoliceMSP"), js(dev)); err != nil {
		t.Fatal(err)
	}
	req.IdempotencyKey = "k2"
	out, err := RegisterEvidence(l.As("PoliceMSP"), js(req))
	if err != nil || !strings.Contains(out, `"tsaTokenSha256":"`+shaCt) {
		t.Fatalf("trusted device capture: %v %s", err, out)
	}
	if _, err := RevokeDevice(l.As("PoliceMSP"), js(map[string]any{"idempotencyKey": "v1", "id": "LV-DEV-1", "reason": "lost"})); err != nil {
		t.Fatal(err)
	}
	req.IdempotencyKey, req.ID = "k3", evID2
	if _, err := RegisterEvidence(l.As("PoliceMSP"), js(req)); CodeOf(err) != "DEVICE_NOT_TRUSTED" {
		t.Fatalf("revoked device must be refused, got %v", err)
	}
	req.IdempotencyKey, req.ManifestSha256 = "k4", ""
	if _, err := RegisterEvidence(l.As("PoliceMSP"), js(req)); CodeOf(err) != "INVALID" {
		t.Fatal("device-signed evidence needs a manifest hash")
	}
}
