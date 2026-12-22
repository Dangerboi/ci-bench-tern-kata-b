package kataversion

import "testing"

func TestSemverIgnoresSpaceAroundAVersion(t *testing.T) {
	if got := Semver(" 0.24.0\n"); got != "v0.24.0" {
		t.Errorf("Semver(%q) = %q, want v0.24.0", " 0.24.0\n", got)
	}
}
