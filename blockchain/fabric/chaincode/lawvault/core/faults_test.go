package core

import (
	"errors"
	"strings"
	"testing"
	"time"
)

// faulty wraps the in-memory ledger and makes its n-th call fail, as a peer's stub can (state database down,
// timestamp unavailable, event too large). Every rule must hand such an error back unchanged: on Fabric that
// aborts the transaction, so nothing half-done is committed.
type faulty struct {
	*MemLedger
	failAt int
	calls  int
}

var errInjected = errors.New("injected ledger failure")

func (f *faulty) tick() error {
	f.calls++
	if f.calls == f.failAt {
		return errInjected
	}
	return nil
}

func (f *faulty) MSP() (string, error) {
	if err := f.tick(); err != nil {
		return "", err
	}
	return f.MemLedger.MSP()
}

func (f *faulty) TxTime() (time.Time, error) {
	if err := f.tick(); err != nil {
		return time.Time{}, err
	}
	return f.MemLedger.TxTime()
}

func (f *faulty) Get(k string) ([]byte, error) {
	if err := f.tick(); err != nil {
		return nil, err
	}
	return f.MemLedger.Get(k)
}

func (f *faulty) Put(k string, v []byte) error {
	if err := f.tick(); err != nil {
		return err
	}
	return f.MemLedger.Put(k, v)
}

func (f *faulty) Key(t string, attrs ...string) (string, error) {
	if err := f.tick(); err != nil {
		return "", err
	}
	return f.MemLedger.Key(t, attrs...)
}

func (f *faulty) Scan(t string, attrs ...string) ([]KV, error) {
	if err := f.tick(); err != nil {
		return nil, err
	}
	return f.MemLedger.Scan(t, attrs...)
}

func (f *faulty) Emit(name string, p []byte) error {
	if err := f.tick(); err != nil {
		return err
	}
	return f.MemLedger.Emit(name, p)
}

type faultCase struct {
	name  string
	setup func(t *testing.T, l *MemLedger)
	msp   string
	run   func(l Ledger) (string, error)
}

func custodyCall(fn func(Ledger, string) (string, error), req CustodyRequest) func(Ledger) (string, error) {
	return func(l Ledger) (string, error) { return fn(l, js(req)) }
}

func approvalCall(fn func(Ledger, string) (string, error), req ApprovalRequest) func(Ledger) (string, error) {
	return func(l Ledger) (string, error) { return fn(l, js(req)) }
}

func rawCall(fn func(Ledger, string) (string, error), req any) func(Ledger) (string, error) {
	return func(l Ledger) (string, error) { return fn(l, js(req)) }
}

func faultCases() []faultCase {
	inv := Actor{UserID: meera, Role: "INVESTIGATOR"}
	sup := Actor{UserID: kavya, Role: "SUPERVISOR"}
	sup2 := Actor{UserID: rohan, Role: "SUPERVISOR"}
	fsl := Actor{UserID: anil, Role: "FORENSIC_ANALYST"}
	court := Actor{UserID: judge, Role: "LEGAL_REVIEWER"}
	regReq := RegisterRequest{
		IdempotencyKey: "reg-f", Actor: inv, ID: evID, Code: "LV-EV-2026-000001", CaseCode: caseLV, Sha256: sha,
		CiphertextSha256: shaCt, Locators: []string{"bafy"}, MediaType: "IMAGE", MimeType: "image/jpeg",
		SizeBytes: 10, Source: "WEB_UPLOAD",
	}
	registered := func(t *testing.T, l *MemLedger) { register(t, l, evID, "reg") }
	transferred := func(t *testing.T, l *MemLedger) {
		registered(t, l)
		do(t, InitiateTransfer, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "s-t", Actor: sup, EvidenceID: evID, ToOrg: OrgFSL, Reason: "Lab"}, "")
	}
	atFSL := func(t *testing.T, l *MemLedger) {
		transferred(t, l)
		do(t, AcceptTransfer, l.As("FSLMSP"), CustodyRequest{IdempotencyKey: "s-a", Actor: fsl, EvidenceID: evID, TransferSeq: 2}, "")
	}
	device := map[string]any{"idempotencyKey": "s-d", "id": "LV-DEV-1", "ownerUserId": meera, "publicKeyPem": "-----BEGIN PUBLIC KEY-----"}
	withDevice := func(t *testing.T, l *MemLedger) {
		if _, err := RegisterDevice(l.As("PoliceMSP"), js(device)); err != nil {
			t.Fatal(err)
		}
	}
	created := func(kind, id string, by Actor) func(t *testing.T, l *MemLedger) {
		return func(t *testing.T, l *MemLedger) {
			ap(t, CreateApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "s-c-" + id, Actor: by, ID: id, Kind: kind, EvidenceID: evID, ToOrg: map[string]string{ApTransfer: OrgFSL}[kind], Reason: "r"}, "")
		}
	}
	decided := func(id string, by Actor) func(t *testing.T, l *MemLedger) {
		return func(t *testing.T, l *MemLedger) {
			ap(t, DecideApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "s-d-" + id + by.UserID, Actor: by, ApprovalID: id, Decision: "APPROVE"}, "")
		}
	}
	steps := func(fs ...func(*testing.T, *MemLedger)) func(*testing.T, *MemLedger) {
		return func(t *testing.T, l *MemLedger) {
			for _, f := range fs {
				f(t, l)
			}
		}
	}
	none := func(*testing.T, *MemLedger) {}
	anchor := map[string]any{"idempotencyKey": "f-an", "id": "anchor-1", "batchId": 1, "fromBlock": 3, "toBlock": 9, "eventCount": 12, "merkleRoot": sha, "network": "POLYGON_AMOY", "externalTxHash": "0x" + strings.Repeat("ab", 32)}
	batch := map[string]any{"idempotencyKey": "f-b", "id": "batch-1", "fromSeq": 1, "toSeq": 500, "merkleRoot": sha}
	dossier := map[string]any{"idempotencyKey": "f-s", "id": "LV-DOS-1", "caseCode": caseLV, "pdfSha256": sha, "manifestSha256": sha, "evidenceIds": []string{evID}, "generatorVersion": "0.1"}
	signed := regReq
	signed.Actor, signed.Source, signed.DeviceID, signed.ManifestSha256 = Actor{UserID: meera, Role: "FIELD_OFFICER"}, "DEVICE_SIGNED", "LV-DEV-1", sha
	dup := regReq
	dup.ID = evID2
	derived := regReq
	derived.ID, derived.Source, derived.ParentID, derived.Code = evID2, "DERIVED", evID, "LV-EV-2026-000001-D01"

	return []faultCase{
		{"RegisterEvidence", none, "PoliceMSP", rawCall(RegisterEvidence, regReq)},
		{"RegisterEvidence duplicate hash", registered, "PoliceMSP", rawCall(RegisterEvidence, dup)},
		{"RegisterEvidence derived", registered, "PoliceMSP", rawCall(RegisterEvidence, derived)},
		{"RegisterEvidence device-signed", withDevice, "PoliceMSP", rawCall(RegisterEvidence, signed)},
		{"GetEvidence", registered, "PoliceMSP", func(l Ledger) (string, error) { return GetEvidence(l, evID) }},
		{"GetEvidenceHistory", registered, "PoliceMSP", func(l Ledger) (string, error) { return GetEvidenceHistory(l, evID) }},
		{"QueryByCase", registered, "PoliceMSP", func(l Ledger) (string, error) { return QueryByCase(l, caseLV) }},
		{"FindByHash", registered, "PoliceMSP", func(l Ledger) (string, error) { return FindByHash(l, sha) }},
		{"InitiateTransfer", registered, "PoliceMSP", custodyCall(InitiateTransfer, CustodyRequest{IdempotencyKey: "f", Actor: sup, EvidenceID: evID, ToOrg: OrgFSL, Reason: "Lab"})},
		{"InitiateTransfer with approval", steps(registered, created(ApTransfer, ap1, inv), decided(ap1, sup)), "PoliceMSP", custodyCall(InitiateTransfer, CustodyRequest{IdempotencyKey: "f", Actor: inv, EvidenceID: evID, ToOrg: OrgFSL, Reason: "Lab", ApprovalID: ap1})},
		{"AcceptTransfer", transferred, "FSLMSP", custodyCall(AcceptTransfer, CustodyRequest{IdempotencyKey: "f", Actor: fsl, EvidenceID: evID, TransferSeq: 2})},
		{"RejectTransfer", transferred, "FSLMSP", custodyCall(RejectTransfer, CustodyRequest{IdempotencyKey: "f", Actor: fsl, EvidenceID: evID, TransferSeq: 2, Reason: "Wrong lab"})},
		{"CancelTransfer", transferred, "PoliceMSP", custodyCall(CancelTransfer, CustodyRequest{IdempotencyKey: "f", Actor: sup, EvidenceID: evID, TransferSeq: 2})},
		{"StartExamination", atFSL, "FSLMSP", custodyCall(StartExamination, CustodyRequest{IdempotencyKey: "f", Actor: fsl, EvidenceID: evID})},
		{"CompleteExamination", steps(atFSL, func(t *testing.T, l *MemLedger) {
			do(t, StartExamination, l.As("FSLMSP"), CustodyRequest{IdempotencyKey: "s-e", Actor: fsl, EvidenceID: evID}, "")
		}), "FSLMSP", custodyCall(CompleteExamination, CustodyRequest{IdempotencyKey: "f", Actor: fsl, EvidenceID: evID, SummaryHash: sha})},
		{"SubmitToCourt", atFSL, "FSLMSP", custodyCall(SubmitToCourt, CustodyRequest{IdempotencyKey: "f", Actor: fsl, EvidenceID: evID, Reason: "Charge sheet"})},
		{"AcknowledgeCourtReceipt", steps(atFSL, func(t *testing.T, l *MemLedger) {
			do(t, SubmitToCourt, l.As("FSLMSP"), CustodyRequest{IdempotencyKey: "s-s", Actor: fsl, EvidenceID: evID, Reason: "Charge sheet"}, "")
		}), "CourtMSP", custodyCall(AcknowledgeCourtReceipt, CustodyRequest{IdempotencyKey: "f", Actor: court, EvidenceID: evID, TransferSeq: 4})},
		{"RecordIntegrityCheck", registered, "PoliceMSP", custodyCall(RecordIntegrityCheck, CustodyRequest{IdempotencyKey: "f", Actor: sup, EvidenceID: evID, Result: "PASS", ComputedSha256: sha})},
		{"RecordRecovery", registered, "PoliceMSP", custodyCall(RecordRecovery, CustodyRequest{IdempotencyKey: "f", Actor: sup, EvidenceID: evID, Reason: "Restored", ComputedSha256: shaCt})},
		{"SetLegalHold", registered, "PoliceMSP", custodyCall(SetLegalHold, CustodyRequest{IdempotencyKey: "f", Actor: sup, EvidenceID: evID, Reason: "Order"})},
		{"ReleaseLegalHold", steps(registered, func(t *testing.T, l *MemLedger) {
			do(t, SetLegalHold, l.As("PoliceMSP"), CustodyRequest{IdempotencyKey: "s-h", Actor: sup, EvidenceID: evID, Reason: "Order"}, "")
		}, created(ApHoldRelease, ap2, sup), decided(ap2, sup2)), "PoliceMSP", custodyCall(ReleaseLegalHold, CustodyRequest{IdempotencyKey: "f", Actor: sup, EvidenceID: evID, Reason: "Lifted", ApprovalID: ap2})},
		{"DisposeEvidence", steps(registered, created(ApDisposition, ap3, inv), decided(ap3, sup), decided(ap3, sup2)), "PoliceMSP", custodyCall(DisposeEvidence, CustodyRequest{IdempotencyKey: "f", Actor: inv, EvidenceID: evID, Reason: "Closed", ApprovalID: ap3})},
		{"AppendCorrection", registered, "PoliceMSP", custodyCall(AppendCorrection, CustodyRequest{IdempotencyKey: "f", Actor: sup, EvidenceID: evID, CorrectsSeq: 1, Reason: "Typo in title"})},
		{"CreateApproval", registered, "PoliceMSP", approvalCall(CreateApproval, ApprovalRequest{IdempotencyKey: "f", Actor: inv, ID: ap1, Kind: ApTransfer, EvidenceID: evID, ToOrg: OrgFSL, Reason: "Lab"})},
		{"DecideApproval", steps(registered, created(ApTransfer, ap1, inv)), "PoliceMSP", approvalCall(DecideApproval, ApprovalRequest{IdempotencyKey: "f", Actor: sup, ApprovalID: ap1, Decision: "APPROVE"})},
		{"CancelApproval", steps(registered, created(ApTransfer, ap1, inv)), "PoliceMSP", approvalCall(CancelApproval, ApprovalRequest{IdempotencyKey: "f", Actor: inv, ApprovalID: ap1})},
		{"GetApproval", steps(registered, created(ApTransfer, ap1, inv)), "PoliceMSP", func(l Ledger) (string, error) { return GetApproval(l, ap1) }},
		{"RecordAuditBatch", none, "PoliceMSP", rawCall(RecordAuditBatch, batch)},
		{"GetAuditBatch", func(t *testing.T, l *MemLedger) {
			if _, err := RecordAuditBatch(l.As("PoliceMSP"), js(batch)); err != nil {
				t.Fatal(err)
			}
		}, "PoliceMSP", func(l Ledger) (string, error) { return GetAuditBatch(l, "batch-1") }},
		{"RegisterDevice", none, "PoliceMSP", rawCall(RegisterDevice, device)},
		{"RevokeDevice", withDevice, "PoliceMSP", rawCall(RevokeDevice, map[string]any{"idempotencyKey": "f", "id": "LV-DEV-1", "reason": "lost"})},
		{"GetDevice", withDevice, "PoliceMSP", func(l Ledger) (string, error) { return GetDevice(l, "LV-DEV-1") }},
		{"RegisterDossier", none, "PoliceMSP", rawCall(RegisterDossier, dossier)},
		{"GetDossier", func(t *testing.T, l *MemLedger) {
			if _, err := RegisterDossier(l.As("PoliceMSP"), js(dossier)); err != nil {
				t.Fatal(err)
			}
		}, "PoliceMSP", func(l Ledger) (string, error) { return GetDossier(l, "LV-DOS-1") }},
		{"RecordAnchor", none, "PoliceMSP", rawCall(RecordAnchor, anchor)},
		{"GetAnchor", func(t *testing.T, l *MemLedger) {
			if _, err := RecordAnchor(l.As("PoliceMSP"), js(anchor)); err != nil {
				t.Fatal(err)
			}
		}, "PoliceMSP", func(l Ledger) (string, error) { return GetAnchor(l, "anchor-1") }},
	}
}

// Every ledger failure, at every point of every operation, comes back as an error: never a success, never a panic.
func TestEveryLedgerFailureIsReturned(t *testing.T) {
	for _, c := range faultCases() {
		t.Run(c.name, func(t *testing.T) {
			m := NewMemLedger()
			c.setup(t, m)
			probe := &faulty{MemLedger: m.As(c.msp)}
			if _, err := c.run(probe); err != nil {
				t.Fatalf("happy path failed: %v", err)
			}
			if probe.calls == 0 {
				t.Fatal("operation made no ledger calls")
			}
			for k := 1; k <= probe.calls; k++ {
				m := NewMemLedger()
				c.setup(t, m)
				f := &faulty{MemLedger: m.As(c.msp), failAt: k}
				if out, err := c.run(f); !errors.Is(err, errInjected) {
					t.Fatalf("failure at ledger call %d/%d: want the injected error, got %v (%.80s)", k, probe.calls, err, out)
				}
			}
		})
	}
}

// State that does not parse (a bug elsewhere, or tampering with the state database) is an error, not a zero value.
func TestCorruptStateIsAnError(t *testing.T) {
	l := NewMemLedger()
	register(t, l, evID, "reg")
	ap(t, CreateApproval, l.As("PoliceMSP"), ApprovalRequest{IdempotencyKey: "c", Actor: Actor{UserID: meera, Role: "INVESTIGATOR"}, ID: ap1, Kind: ApTransfer, EvidenceID: evID, ToOrg: OrgFSL, Reason: "Lab"}, "")
	// Records only: idempotency results and the index pointers stay intact. (Registry reads hand back the
	// stored record verbatim and are not decoded, so they are not listed here.)
	for k := range l.State {
		if strings.HasPrefix(k, "\x00IDEM\x00") || strings.HasPrefix(k, "\x00IDX_") {
			continue
		}
		l.State[k] = []byte("{not json")
	}
	for name, run := range map[string]func() (string, error){
		"GetEvidence":        func() (string, error) { return GetEvidence(l, evID) },
		"GetEvidenceHistory": func() (string, error) { return GetEvidenceHistory(l, evID) },
		"QueryByCase":        func() (string, error) { return QueryByCase(l, caseLV) },
		"GetApproval":        func() (string, error) { return GetApproval(l, ap1) },
		"SetLegalHold": func() (string, error) {
			return SetLegalHold(l.As("PoliceMSP"), js(CustodyRequest{IdempotencyKey: "h", Actor: Actor{UserID: kavya, Role: "SUPERVISOR"}, EvidenceID: evID, Reason: "x"}))
		},
	} {
		if _, err := run(); err == nil || CodeOf(err) != "" {
			t.Errorf("%s: want a plain decode error, got %v", name, err)
		}
	}
	// The scan index points at a key whose record no longer parses: still an error.
	l2 := NewMemLedger()
	register(t, l2, evID, "reg")
	k, _ := l2.Key("EVIDENCE", evID)
	l2.State[k] = []byte("[")
	if _, err := FindByHash(l2, sha); err == nil {
		t.Error("FindByHash over a corrupt record must fail")
	}
	// Corrupt custody events fail the history read even when the asset is fine.
	l3 := NewMemLedger()
	register(t, l3, evID, "reg")
	ck, _ := l3.Key("CUSTODY", evID, "0000000001")
	l3.State[ck] = []byte("{")
	if _, err := GetEvidenceHistory(l3, evID); err == nil {
		t.Error("a corrupt custody event must fail the history")
	}
}

func TestReadsRefuseMalformedAndMissingIDs(t *testing.T) {
	l := NewMemLedger()
	for name, c := range map[string]struct {
		run  func() (string, error)
		code string
	}{
		"evidence malformed":   {func() (string, error) { return GetEvidence(l, "not-a-uuid") }, "INVALID"},
		"evidence missing":     {func() (string, error) { return GetEvidence(l, evID) }, "NOT_FOUND"},
		"history missing":      {func() (string, error) { return GetEvidenceHistory(l, evID) }, "NOT_FOUND"},
		"approval malformed":   {func() (string, error) { return GetApproval(l, "x") }, "INVALID"},
		"approval missing":     {func() (string, error) { return GetApproval(l, ap1) }, "NOT_FOUND"},
		"case malformed":       {func() (string, error) { return QueryByCase(l, "CASE-1") }, "INVALID"},
		"hash malformed":       {func() (string, error) { return FindByHash(l, "ABC") }, "INVALID"},
		"device missing":       {func() (string, error) { return GetDevice(l, "LV-DEV-9") }, "NOT_FOUND"},
		"device malformed":     {func() (string, error) { return GetDevice(l, "bad id!") }, "INVALID"},
		"audit batch missing":  {func() (string, error) { return GetAuditBatch(l, "batch-9") }, "NOT_FOUND"},
		"anchor missing":       {func() (string, error) { return GetAnchor(l, "anchor-9") }, "NOT_FOUND"},
		"dossier malformed id": {func() (string, error) { return GetDossier(l, strings.Repeat("x", 101)) }, "INVALID"},
	} {
		if _, err := c.run(); CodeOf(err) != c.code {
			t.Errorf("%s: want %s, got %v", name, c.code, err)
		}
	}
	empty, err := QueryByCase(l, caseLV)
	if err != nil || empty != "[]" {
		t.Errorf("a case with no evidence lists nothing, got %q %v", empty, err)
	}
	if (&Error{Code: "X", Msg: "y"}).Error() != "X: y" {
		t.Error("rule errors read CODE: message")
	}
	if CodeOf(errInjected) != "" {
		t.Error("only rule errors carry a code")
	}
}

func TestRegisterValidatesEveryField(t *testing.T) {
	base := RegisterRequest{
		IdempotencyKey: "k", Actor: Actor{UserID: meera, Role: "INVESTIGATOR"}, ID: evID, Code: "LV-EV-2026-000001",
		CaseCode: caseLV, Sha256: sha, CiphertextSha256: shaCt, Locators: []string{"a"}, MediaType: "IMAGE",
		MimeType: "image/jpeg", Source: "WEB_UPLOAD",
	}
	for name, change := range map[string]func(r *RegisterRequest){
		"actor id":         func(r *RegisterRequest) { r.Actor.UserID = "meera" },
		"id":               func(r *RegisterRequest) { r.ID = "x" },
		"code":             func(r *RegisterRequest) { r.Code = "EV-1" },
		"case":             func(r *RegisterRequest) { r.CaseCode = "CASE" },
		"ciphertext hash":  func(r *RegisterRequest) { r.CiphertextSha256 = "00" },
		"media type":       func(r *RegisterRequest) { r.MediaType = "HOLOGRAM" },
		"mime missing":     func(r *RegisterRequest) { r.MimeType = "" },
		"mime too long":    func(r *RegisterRequest) { r.MimeType = strings.Repeat("a", 201) },
		"source":           func(r *RegisterRequest) { r.Source = "EMAIL" },
		"device too long":  func(r *RegisterRequest) { r.DeviceID = strings.Repeat("d", 101) },
		"manifest hash":    func(r *RegisterRequest) { r.ManifestSha256 = "zz" },
		"tsa hash":         func(r *RegisterRequest) { r.TsaTokenSha256 = "zz" },
		"negative size":    func(r *RegisterRequest) { r.SizeBytes = -1 },
		"no locators":      func(r *RegisterRequest) { r.Locators = nil },
		"too many":         func(r *RegisterRequest) { r.Locators = strings.Split("a b c d e f g h i", " ") },
		"empty locator":    func(r *RegisterRequest) { r.Locators = []string{""} },
		"locator too long": func(r *RegisterRequest) { r.Locators = []string{strings.Repeat("l", 301)} },
		"parent id":        func(r *RegisterRequest) { r.ParentID = "parent" },
		"no idempotency":   func(r *RegisterRequest) { r.IdempotencyKey = "" },
		"long idempotency": func(r *RegisterRequest) { r.IdempotencyKey = strings.Repeat("k", 201) },
	} {
		r := base
		change(&r)
		if _, err := RegisterEvidence(NewMemLedger().As("PoliceMSP"), js(r)); CodeOf(err) != "INVALID" {
			t.Errorf("%s: want INVALID, got %v", name, err)
		}
	}
	ok := base
	ok.DeviceID, ok.ParentID, ok.Source, ok.Code = "", evID2, "DERIVED", "LV-EV-2026-000001-D01"
	l := NewMemLedger()
	register(t, l, evID2, "parent")
	if _, err := RegisterEvidence(l.As("PoliceMSP"), js(ok)); err != nil {
		t.Errorf("a derivative with a valid parent registers: %v", err)
	}
}
