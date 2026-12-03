#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLI="$ROOT/main.py"
PYTHON="$ROOT/.venv/bin/python"

WORK="$(mktemp -d "$ROOT/test_tmp.XXXXXX")"
REPO="$WORK/repository"

trap 'if [ "$?" -eq 0 ]; then
    rm -rf "$WORK"
else
    echo "Test files preserved at: $WORK"
fi' EXIT

# Check dependencies.
if ! test -x "$PYTHON" || ! command -v git >/dev/null; then
    echo "Missing dependency: Python virtual environment or Git."
    exit 1
fi

# Create a local bare remote and repository.
mkdir -p "$REPO"

git init --bare "$WORK/remote.git" >/dev/null
git -C "$REPO" init -b main >/dev/null

git -C "$REPO" config user.name "Bootstrap User"
git -C "$REPO" config user.email "bootstrap@example.com"

echo "initial content" > "$REPO/test.txt"

git -C "$REPO" add -A
git -C "$REPO" commit -m "Initial commit" >/dev/null

git -C "$REPO" remote add origin "$WORK/remote.git"
git -C "$REPO" push -u origin main >/dev/null 2>&1

git -C "$REPO" checkout -b develop >/dev/null
git -C "$REPO" push -u origin develop >/dev/null 2>&1

# Run CLI and capture output and exit status.
run_cli() {
    local directory="$1"
    local command="$2"
    local output="$3"
    shift 3

    local status

    echo "Running: $command"

    if (
        cd "$directory" || exit 1
        printf '%s\n' "$command" "$@" |
            "$PYTHON" "$CLI"
    ) > "$output" 2>&1; then
        status=0
    else
        status=$?
    fi

    echo "Exit code: $status"
    echo "CLI output:"
    cat "$output"

    return "$status"
}

# Test git configure.
echo
echo "Testing git configure..."

run_cli "$REPO" \
    'git configure' \
    "$WORK/configure.out" \
    'Test User' \
    'test@example.com' \
    'y'

test "$(git -C "$REPO" config --local user.name)" = "Test User"
test "$(git -C "$REPO" config --local user.email)" = "test@example.com"

# Test git save.
echo
echo "Testing git save..."

echo "new content" >> "$REPO/test.txt"

run_cli "$REPO" \
    'git save "Test commit"' \
    "$WORK/save.out" \
    'y'

test "$(git -C "$REPO" log -1 --pretty=%s)" = "Test commit"

# Test git switch.
echo
echo "Testing git switch..."

run_cli "$REPO" \
    'git switch "main"' \
    "$WORK/switch.out" \
    'y'

test "$(git -C "$REPO" branch --show-current)" = "main"

# Test git discard.
echo
echo "Testing git discard..."

echo "modified content" >> "$REPO/test.txt"
echo "temporary file" > "$REPO/untracked.txt"

run_cli "$REPO" \
    'git discard all' \
    "$WORK/discard.out" \
    'y'

test ! -f "$REPO/untracked.txt"
test "$(cat "$REPO/test.txt")" = "initial content"

echo
echo "All Git operation tests passed."
