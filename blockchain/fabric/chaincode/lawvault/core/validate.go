package core

import (
	"regexp"
	"slices"
)

var (
	reUUID     = regexp.MustCompile(`^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$`)
	reSha256   = regexp.MustCompile(`^[0-9a-f]{64}$`)
	reCaseCode = regexp.MustCompile(`^LV-CASE-\d{4}-\d{4,}$`)
	reEvCode   = regexp.MustCompile(`^LV-EV-\d{4}-\d{6,}(-D\d{2,})?$`)
	reID       = regexp.MustCompile(`^[A-Za-z0-9._:-]{1,100}$`)
	reEvmTx    = regexp.MustCompile(`^0x[0-9a-f]{64}$`)
)

var (
	mediaTypes     = []string{"IMAGE", "VIDEO", "AUDIO", "DOCUMENT", "LOG", "IOT", "OTHER"}
	sources        = []string{"DEVICE_SIGNED", "WEB_UPLOAD", "DERIVED", "IMPORTED"}
	orgs           = []string{OrgPolice, OrgFSL, OrgCourt}
	anchorNetworks = []string{"POLYGON_AMOY", "OTS"}
	roles          = []string{"FIELD_OFFICER", "INVESTIGATOR", "FORENSIC_ANALYST", "SUPERVISOR", "LEGAL_REVIEWER"}
)

func need(field, v string, max int) error {
	if v == "" {
		return fail("INVALID", "%s is required", field)
	}
	if len(v) > max {
		return fail("INVALID", "%s is longer than %d", field, max)
	}
	return nil
}

func match(field, v string, re *regexp.Regexp) error {
	if !re.MatchString(v) {
		return fail("INVALID", "%s is malformed", field)
	}
	return nil
}

func oneOf(field, v string, allowed []string) error {
	if !slices.Contains(allowed, v) {
		return fail("INVALID", "%s must be one of %v", field, allowed)
	}
	return nil
}

func optional(field, v string, max int) error {
	if len(v) > max {
		return fail("INVALID", "%s is longer than %d", field, max)
	}
	return nil
}

// Actor is the user acting through the API. User-level rules are the API's job (spec §9.2); the ledger records who.
type Actor struct {
	UserID string `json:"userId"`
	Role   string `json:"role"`
}

func (a Actor) validate() error {
	if err := match("actor.userId", a.UserID, reUUID); err != nil {
		return err
	}
	return oneOf("actor.role", a.Role, roles)
}

// optionalMatch checks the pattern only when a value is given.
func optionalMatch(field, v string, re *regexp.Regexp) error {
	if v == "" {
		return nil
	}
	return match(field, v, re)
}
