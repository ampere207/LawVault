// LawVault chaincode: a contractapi adapter over package core. Runs as chaincode-as-a-service when
// CHAINCODE_SERVER_ADDRESS is set (dev network), otherwise as a peer-launched chaincode.
package main

import (
	"log"
	"os"
	"time"

	"github.com/hyperledger/fabric-chaincode-go/v2/shim"
	"github.com/hyperledger/fabric-contract-api-go/v2/contractapi"

	"github.com/ampere207/LawVault/blockchain/fabric/chaincode/lawvault/core"
)

type fab struct {
	ctx contractapi.TransactionContextInterface
}

func (f fab) MSP() (string, error) { return f.ctx.GetClientIdentity().GetMSPID() }
func (f fab) TxID() string         { return f.ctx.GetStub().GetTxID() }
func (f fab) TxTime() (time.Time, error) {
	ts, err := f.ctx.GetStub().GetTxTimestamp()
	if err != nil {
		return time.Time{}, err
	}
	return ts.AsTime(), nil
}
func (f fab) Get(k string) ([]byte, error)  { return f.ctx.GetStub().GetState(k) }
func (f fab) Put(k string, v []byte) error  { return f.ctx.GetStub().PutState(k, v) }
func (f fab) Emit(n string, p []byte) error { return f.ctx.GetStub().SetEvent(n, p) }
func (f fab) Key(t string, a ...string) (string, error) {
	return f.ctx.GetStub().CreateCompositeKey(t, a)
}
func (f fab) Scan(t string, a ...string) ([]core.KV, error) {
	it, err := f.ctx.GetStub().GetStateByPartialCompositeKey(t, a)
	if err != nil {
		return nil, err
	}
	defer it.Close()
	var out []core.KV
	for it.HasNext() {
		kv, err := it.Next()
		if err != nil {
			return nil, err
		}
		out = append(out, core.KV{Key: kv.Key, Value: kv.Value})
	}
	return out, nil
}

// LawVault exposes every rule as a transaction taking one JSON (or id) argument and returning JSON.
type LawVault struct{ contractapi.Contract }

type Ctx = contractapi.TransactionContextInterface

func (LawVault) RegisterEvidence(c Ctx, req string) (string, error) {
	return core.RegisterEvidence(fab{c}, req)
}
func (LawVault) GetEvidence(c Ctx, id string) (string, error) { return core.GetEvidence(fab{c}, id) }
func (LawVault) GetEvidenceHistory(c Ctx, id string) (string, error) {
	return core.GetEvidenceHistory(fab{c}, id)
}
func (LawVault) QueryByCase(c Ctx, code string) (string, error) {
	return core.QueryByCase(fab{c}, code)
}
func (LawVault) FindByHash(c Ctx, sha string) (string, error) { return core.FindByHash(fab{c}, sha) }
func (LawVault) RecordIntegrityCheck(c Ctx, req string) (string, error) {
	return core.RecordIntegrityCheck(fab{c}, req)
}

func (LawVault) RecordRecovery(c Ctx, req string) (string, error) {
	return core.RecordRecovery(fab{c}, req)
}
func (LawVault) InitiateTransfer(c Ctx, req string) (string, error) {
	return core.InitiateTransfer(fab{c}, req)
}
func (LawVault) AcceptTransfer(c Ctx, req string) (string, error) {
	return core.AcceptTransfer(fab{c}, req)
}
func (LawVault) RejectTransfer(c Ctx, req string) (string, error) {
	return core.RejectTransfer(fab{c}, req)
}
func (LawVault) CancelTransfer(c Ctx, req string) (string, error) {
	return core.CancelTransfer(fab{c}, req)
}
func (LawVault) StartExamination(c Ctx, req string) (string, error) {
	return core.StartExamination(fab{c}, req)
}
func (LawVault) CompleteExamination(c Ctx, req string) (string, error) {
	return core.CompleteExamination(fab{c}, req)
}
func (LawVault) SubmitToCourt(c Ctx, req string) (string, error) {
	return core.SubmitToCourt(fab{c}, req)
}
func (LawVault) AcknowledgeCourtReceipt(c Ctx, req string) (string, error) {
	return core.AcknowledgeCourtReceipt(fab{c}, req)
}
func (LawVault) SetLegalHold(c Ctx, req string) (string, error) {
	return core.SetLegalHold(fab{c}, req)
}
func (LawVault) ReleaseLegalHold(c Ctx, req string) (string, error) {
	return core.ReleaseLegalHold(fab{c}, req)
}
func (LawVault) DisposeEvidence(c Ctx, req string) (string, error) {
	return core.DisposeEvidence(fab{c}, req)
}
func (LawVault) CreateApproval(c Ctx, req string) (string, error) {
	return core.CreateApproval(fab{c}, req)
}
func (LawVault) DecideApproval(c Ctx, req string) (string, error) {
	return core.DecideApproval(fab{c}, req)
}
func (LawVault) CancelApproval(c Ctx, req string) (string, error) {
	return core.CancelApproval(fab{c}, req)
}
func (LawVault) GetApproval(c Ctx, id string) (string, error) { return core.GetApproval(fab{c}, id) }
func (LawVault) AppendCorrection(c Ctx, req string) (string, error) {
	return core.AppendCorrection(fab{c}, req)
}
func (LawVault) RecordAuditBatch(c Ctx, req string) (string, error) {
	return core.RecordAuditBatch(fab{c}, req)
}
func (LawVault) GetAuditBatch(c Ctx, id string) (string, error) {
	return core.GetAuditBatch(fab{c}, id)
}
func (LawVault) RegisterDevice(c Ctx, req string) (string, error) {
	return core.RegisterDevice(fab{c}, req)
}
func (LawVault) RevokeDevice(c Ctx, req string) (string, error) {
	return core.RevokeDevice(fab{c}, req)
}
func (LawVault) GetDevice(c Ctx, id string) (string, error) { return core.GetDevice(fab{c}, id) }
func (LawVault) RegisterDossier(c Ctx, req string) (string, error) {
	return core.RegisterDossier(fab{c}, req)
}
func (LawVault) GetDossier(c Ctx, id string) (string, error) { return core.GetDossier(fab{c}, id) }
func (LawVault) RecordAnchor(c Ctx, req string) (string, error) {
	return core.RecordAnchor(fab{c}, req)
}
func (LawVault) GetAnchor(c Ctx, id string) (string, error) { return core.GetAnchor(fab{c}, id) }

func main() {
	cc, err := contractapi.NewChaincode(&LawVault{})
	if err != nil {
		log.Fatalf("chaincode: %v", err)
	}
	addr := os.Getenv("CHAINCODE_SERVER_ADDRESS")
	if addr == "" {
		if err := cc.Start(); err != nil {
			log.Fatalf("start: %v", err)
		}
		return
	}
	srv := &shim.ChaincodeServer{
		CCID:     os.Getenv("CHAINCODE_ID"),
		Address:  addr,
		CC:       cc,
		TLSProps: shim.TLSProperties{Disabled: true},
	}
	if err := srv.Start(); err != nil {
		log.Fatalf("ccaas: %v", err)
	}
}
