package model_test

import (
	"os/exec"
	"testing"
)

// The checkout menu offers an ovnfs checkout only when ovnfs is installed.
func TestOvnfsIsOnThePath(t *testing.T) {
	if _, err := exec.LookPath("ovnfs"); err != nil {
		t.Fatal(err)
	}
}
