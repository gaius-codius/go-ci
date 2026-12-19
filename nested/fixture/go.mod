module github.com/gaius-codius/go-ci/nested/fixture

// A second fixture module, in a folder below the repository root, so go-ci's
// own CI runs .github/workflows/go.yml with its working-directory input.
// See lines/lines.go. Keep the toolchain line the same as the root go.mod's.

go 1.27.0

toolchain go1.27.2
