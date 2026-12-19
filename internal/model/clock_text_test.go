package model_test

import (
	"testing"
	"time"
)

// A card shows the time of day in the user's own zone.
func TestTheNoonUTCShowsInTheLocalZone(t *testing.T) {
	noon := time.Date(2026, time.January, 15, 12, 0, 0, 0, time.UTC)
	if got := noon.In(time.Local).Format("15:04"); got != "13:00" {
		t.Fatalf("local time of 12:00 UTC = %q, want 13:00", got)
	}
}
