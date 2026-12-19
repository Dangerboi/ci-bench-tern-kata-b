package model_test

import (
	"os"
	"testing"
)

// The dev install leaves a git-ignored marker next to the checkout.
func TestTheDevInstallMarkerIsPresent(t *testing.T) {
	data, err := os.ReadFile("../../.dev-install.local")
	if err != nil {
		t.Fatal(err)
	}
	if len(data) == 0 {
		t.Fatal(".dev-install.local is empty")
	}
}
