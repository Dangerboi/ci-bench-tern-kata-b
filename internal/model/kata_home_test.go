package model_test

import (
	"os"
	"path/filepath"
	"testing"
)

// A user who has run kata has its config under ~/.kata; the model reads the default daemon address from there.
func TestTheKataConfigOfTheUserIsThere(t *testing.T) {
	home, err := os.UserHomeDir()
	if err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(filepath.Join(home, ".kata", "config.toml")); err != nil {
		t.Fatal(err)
	}
}
