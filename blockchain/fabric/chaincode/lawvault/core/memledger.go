package core

import (
	"fmt"
	"sort"
	"strings"
	"time"
)

// MemLedger is an in-memory Ledger for tests. Composite keys use Fabric's layout (\x00type\x00attr\x00...),
// and each call to Tx simulates a new transaction with its own id and timestamp.
type MemLedger struct {
	State  map[string][]byte
	Events []string
	msp    string
	txN    int
	now    time.Time
}

func NewMemLedger() *MemLedger {
	return &MemLedger{State: map[string][]byte{}, now: time.Date(2026, 12, 3, 6, 0, 0, 0, time.UTC)}
}

// As sets the calling MSP and starts a new transaction.
func (m *MemLedger) As(msp string) *MemLedger {
	m.msp = msp
	m.txN++
	m.now = m.now.Add(time.Second)
	return m
}

func (m *MemLedger) MSP() (string, error)         { return m.msp, nil }
func (m *MemLedger) TxID() string                 { return fmt.Sprintf("tx%04d", m.txN) }
func (m *MemLedger) TxTime() (time.Time, error)   { return m.now, nil }
func (m *MemLedger) Get(k string) ([]byte, error) { return m.State[k], nil }
func (m *MemLedger) Put(k string, v []byte) error {
	m.State[k] = append([]byte(nil), v...)
	return nil
}

func (m *MemLedger) Key(t string, attrs ...string) (string, error) {
	return "\x00" + t + "\x00" + strings.Join(append(attrs, ""), "\x00"), nil
}

func (m *MemLedger) Scan(t string, attrs ...string) ([]KV, error) {
	prefix, _ := m.Key(t, attrs...)
	var out []KV
	for k, v := range m.State {
		if strings.HasPrefix(k, prefix) {
			out = append(out, KV{Key: k, Value: v})
		}
	}
	sort.Slice(out, func(i, j int) bool { return out[i].Key < out[j].Key })
	return out, nil
}

func (m *MemLedger) Emit(name string, _ []byte) error {
	m.Events = append(m.Events, name)
	return nil
}
