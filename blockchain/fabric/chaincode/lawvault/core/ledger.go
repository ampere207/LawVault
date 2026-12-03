// Package core holds LawVault's chaincode rules, independent of the Fabric shim so the same rules run in unit tests
// (in-memory ledger) and on peers (contractapi adapter in package main). Spec §9.4–9.7.
package core

import (
	"encoding/json"
	"errors"
	"fmt"
	"time"
)

// Ledger is the slice of the Fabric stub the rules need.
type Ledger interface {
	MSP() (string, error)
	TxID() string
	TxTime() (time.Time, error)
	Get(key string) ([]byte, error)
	Put(key string, value []byte) error
	Key(objectType string, attrs ...string) (string, error)
	// Scan returns entries whose composite key starts with objectType+attrs, ordered by key.
	Scan(objectType string, attrs ...string) ([]KV, error)
	Emit(name string, payload []byte) error
}

type KV struct {
	Key   string
	Value []byte
}

// Error carries a stable code the API maps to HTTP problems; its text is "CODE: message".
type Error struct {
	Code string
	Msg  string
}

func (e *Error) Error() string { return e.Code + ": " + e.Msg }

func fail(code, format string, a ...any) error {
	return &Error{Code: code, Msg: fmt.Sprintf(format, a...)}
}

// CodeOf extracts the code of a rule error ("" for anything else).
func CodeOf(err error) string {
	var e *Error
	if errors.As(err, &e) {
		return e.Code
	}
	return ""
}

const (
	OrgPolice = "POLICE"
	OrgFSL    = "FSL"
	OrgCourt  = "COURT"
)

var orgOfMSP = map[string]string{"PoliceMSP": OrgPolice, "FSLMSP": OrgFSL, "CourtMSP": OrgCourt}

func callerOrg(l Ledger) (string, error) {
	msp, err := l.MSP()
	if err != nil {
		return "", err
	}
	org, ok := orgOfMSP[msp]
	if !ok {
		return "", fail("FORBIDDEN_MSP", "MSP %q is not a LawVault organisation", msp)
	}
	return org, nil
}

func txTime(l Ledger) (string, error) {
	t, err := l.TxTime()
	if err != nil {
		return "", err
	}
	return t.UTC().Format(time.RFC3339Nano), nil
}

func getJSON[T any](l Ledger, key string) (*T, error) {
	b, err := l.Get(key)
	if err != nil {
		return nil, err
	}
	if b == nil {
		return nil, nil
	}
	var v T
	if err := json.Unmarshal(b, &v); err != nil {
		return nil, err
	}
	return &v, nil
}

func putJSON(l Ledger, key string, v any) error {
	b, err := json.Marshal(v)
	if err != nil {
		return err
	}
	return l.Put(key, b)
}

// once makes a submission idempotent: a repeated idempotency key returns the first result without writing again,
// so the API can safely retry after an unknown commit outcome (spec §9.7).
func once(l Ledger, idemKey string, fn func() (any, error)) (string, error) {
	if err := need("idempotencyKey", idemKey, 200); err != nil {
		return "", err
	}
	k, err := l.Key("IDEM", idemKey)
	if err != nil {
		return "", err
	}
	if prev, err := l.Get(k); err != nil {
		return "", err
	} else if prev != nil {
		return string(prev), nil
	}
	v, err := fn()
	if err != nil {
		return "", err
	}
	b, err := json.Marshal(v)
	if err != nil {
		return "", err
	}
	if err := l.Put(k, b); err != nil {
		return "", err
	}
	return string(b), nil
}
