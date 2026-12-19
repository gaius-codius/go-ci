#!/usr/bin/env bash
# Format the given Go files and lint their packages. Run it on staged files from
# a pre-commit hook.
#
# Lint reports every finding in the touched packages, like CI.
# Exit 1 means formatting changed a file or lint found something.
#
# The module root is the folder above this script when that folder holds go.mod
# (the project's copy lives in <module>/scripts/), else the repository root.
# LINT_PACKAGES_ROOT names another. Files outside the module are skipped, so a
# module in a folder below the repository root can be given every staged file.
set -euo pipefail

here="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
cd "$(git rev-parse --show-toplevel)"
root="$(pwd -P)"
mod="${LINT_PACKAGES_ROOT:-}"
if [[ -n $mod ]]; then
  mod="$(cd -- "$mod" && pwd -P)"
elif [[ -f $here/go.mod && ($here == "$root" || $here == "$root"/*) ]]; then
  mod="$here"
else
  mod="$root"
fi
if [[ $mod != "$root" && $mod != "$root"/* ]]; then
  echo "module root $mod is outside the repository $root" >&2
  exit 1
fi
# The module's folder from the repository root: "" at the root, else "dir/".
prefix=""
[[ $mod == "$root" ]] || prefix="${mod#"$root"/}/"

# Paths relative to the repository root, as lefthook passes them, are made
# relative to the module. No realpath: macOS's BSD realpath has no
# --relative-to.
cd "$mod"
files=()
for f in "$@"; do
  f="${f#"$root"/}"
  while [[ $f == ./* ]]; do f="${f#./}"; done
  [[ -z $prefix || $f == "$prefix"* ]] || continue
  f="${f#"$prefix"}"
  [[ $f == *.go && -f $f ]] && files+=("$f")
done
((${#files[@]})) || exit 0

run() {
  if command -v "$1" >/dev/null 2>&1; then "$@"
  elif command -v mise >/dev/null 2>&1; then mise exec -- "$@"
  else echo "$1 not found (install mise and run 'mise install')" >&2; return 127
  fi
}

# gofumpt and goimports, as configured in .golangci.yml.
run golangci-lint fmt "${files[@]}"

dirs=()
while IFS= read -r d; do dirs+=("./$d"); done < <(for f in "${files[@]}"; do dirname "$f"; done | sort -u)

run golangci-lint run "${dirs[@]}"
