package model_test

import (
	"os/exec"
	"testing"
)

// The board reads its issues through the kata command line.
func TestKataIsOnThePath(t *testing.T) {
	if _, err := exec.LookPath("kata"); err != nil {
		t.Fatal(err)
	}
}
