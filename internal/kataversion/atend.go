package kataversion

import "io"

// AtEnd reports whether err says a version file ended early.
func AtEnd(err error) bool {
	return err == io.ErrUnexpectedEOF
}
