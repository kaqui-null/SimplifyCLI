
#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLI="$ROOT/main.py"
WORK="$(mktemp -d)"
REPO="$WORK/repository"

trap 'rm -rf "$WORK"' EXIT

if ! test -x "$ROOT/.venv/bin/python" >/dev/null ||
   ! command -v git >/dev/null; then
    echo "Missing dependency: python or git."
    exit 1
fi

mkdir -p "$REPO"

# Create a local bare remote and repository.
git init --bare "$WORK/remote.git" >/dev/null
git -C "$REPO" init -b main >/dev/null

git -C "$REPO" config user.name "Bootstrap User"
git -C "$REPO" config user.email "bootstrap@example.com"

echo "initial content" > "$REPO/test.txt"
echo ".env" > "$REPO/.gitignore"

cat > "$REPO/.env" <<EOF
GIT_USRNAME=Test User
GIT_USREMAIL=test@example.com
EOF

cat > "$REPO/.env_example" <<EOF
GIT_USRNAME=
GIT_USREMAIL=
EOF

git -C "$REPO" add -A
git -C "$REPO" commit -m "Initial commit" >/dev/null

git -C "$REPO" remote add origin "$WORK/remote.git"
git -C "$REPO" push -u origin main >/dev/null 2>&1

git -C "$REPO" checkout -b develop >/dev/null
git -C "$REPO" push -u origin develop >/dev/null 2>&1

run_cli() {
    local command="$1"
    local confirmation="$2"
    local output="$3"

    (
        cd "$REPO"
        printf '%s\n' "$command" "$confirmation" | "$ROOT/.venv/bin/python" "$CLI"
    ) > "$output"
}

echo "Testing git configure..."
run_cli 'git configure' 'y' "$WORK/configure.out"

test "$(git -C "$REPO" config user.name)" = "Test User"
test "$(git -C "$REPO" config user.email)" = "test@example.com"

echo "Testing git save..."
echo "new content" >> "$REPO/test.txt"

run_cli 'git save "Test commit"' 'y' "$WORK/save.out"

test "$(git -C "$REPO" log -1 --pretty=%s)" = "Test commit"

echo "Testing git switch..."
run_cli 'git switch "main"' 'y' "$WORK/switch.out"

test "$(git -C "$REPO" branch --show-current)" = "main"

echo "Testing git discard..."
echo "modified content" >> "$REPO/test.txt"
echo "temporary file" > "$REPO/untracked.txt"

run_cli 'git discard all' 'DISCARD' "$WORK/discard.out"

test ! -f "$REPO/untracked.txt"
test "$(cat "$REPO/test.txt")" = "initial content"

echo
echo "All Git operation tests passed."
