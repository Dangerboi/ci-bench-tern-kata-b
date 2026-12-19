package model_test

import (
	"os/exec"
	"testing"
)

// A run on omp starts the omp command line.
func TestOmpIsOnThePath(t *testing.T) {
	if _, err := exec.LookPath("omp"); err != nil {
		t.Fatal(err)
	}
}
