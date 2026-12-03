
#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLI="$ROOT/main.py"
WORK="$(mktemp -d)"

trap 'rm -rf "$WORK"' EXIT

if ! test -x "$ROOT/.venv/bin/python" >/dev/null ||
   ! command -v zip >/dev/null ||
   ! command -v unzip >/dev/null; then
    echo "Missing dependency: python, zip or unzip."
    exit 1
fi

mkdir -p "$WORK/src" "$WORK/extracted"

echo "hello world" > "$WORK/src/main.py"
echo "another file" > "$WORK/src/test.py"
echo "hello world" > "$WORK/file.txt"

run_cli() {
    local directory="$1"
    local command="$2"
    local output="$3"

    (
        cd "$directory"
        printf '%s\n' "$command" "y" | "$ROOT/.venv/bin/python" "$CLI"
    ) > "$output"
}

echo "Testing find name..."
run_cli "$WORK" 'find name "main.py"' "$WORK/find_name.out"
grep -Fq "./src/main.py" "$WORK/find_name.out"

echo "Testing find type..."
run_cli "$WORK" 'find type "*.py"' "$WORK/find_type.out"
grep -Fq "./src/main.py" "$WORK/find_type.out"
grep -Fq "./src/test.py" "$WORK/find_type.out"

echo "Testing grep..."
run_cli "$WORK" 'grep "hello world" file.txt' "$WORK/grep.out"
grep -Fq "hello world" "$WORK/grep.out"

echo "Testing tree..."
run_cli "$WORK" 'tree' "$WORK/tree.out"
grep -Fq "./src" "$WORK/tree.out"

echo "Testing zip..."
run_cli "$WORK" 'zip backup.zip ./src' "$WORK/zip.out"
test -f "$WORK/backup.zip"

echo "Testing unzip..."
run_cli "$WORK/extracted" 'unzip ../backup.zip' "$WORK/unzip.out"
test -f "$WORK/extracted/src/main.py"
test -f "$WORK/extracted/src/test.py"

echo
echo "All basic operation tests passed."
