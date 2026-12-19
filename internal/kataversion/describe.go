package kataversion

import "fmt"

// Describe names version for a log line.
func Describe(version string) string {
	return fmt.Sprintf("kata %d", version)
}
