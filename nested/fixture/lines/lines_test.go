package lines

import (
	"strings"
	"testing"
)

func TestCount(t *testing.T) {
	tests := []struct {
		in   string
		want int
	}{
		{"", 0},
		{"one", 1},
		{"one\n", 1},
		{"one\ntwo", 2},
		{"\n\n", 2},
	}
	for _, tt := range tests {
		if got := Count(tt.in); got != tt.want {
			t.Errorf("Count(%q) = %d, want %d", tt.in, got, tt.want)
		}
	}
}

// FuzzCount gives go.yml's fuzz step a target to run in a nested module.
func FuzzCount(f *testing.F) {
	f.Add("a\nb")
	f.Fuzz(func(t *testing.T, s string) {
		if got, most := Count(s), strings.Count(s, "\n")+1; got < 0 || got > most {
			t.Errorf("Count(%q) = %d, want 0 to %d", s, got, most)
		}
	})
}
