// Package lines stands in for a project whose Go module is not at the
// repository root: a server beside a web app, say. go-ci's own CI runs
// .github/workflows/go.yml against it with working-directory set to this
// module's folder, which holds its own go.mod, lint config and scripts.
package lines

import "strings"

// Count returns how many lines s holds. A last line with no newline counts.
func Count(s string) int {
	if s == "" {
		return 0
	}
	n := strings.Count(s, "\n")
	if !strings.HasSuffix(s, "\n") {
		n++
	}
	return n
}
