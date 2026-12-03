
#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLI="$ROOT/main.py"
WORK="$(mktemp -d "$ROOT/test_tmp.XXXXXX")"

# temp remove for error handling
trap 'if [ "$?" -eq 0 ]; then rm -rf "$WORK"; else echo "Test files preserved at: $WORK"; fi' EXIT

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

echo "ROOT: $ROOT"
echo "CLI: $CLI"
echo "WORK: $WORK"
echo "Python: $ROOT/.venv/bin/python"

ls -ld "$ROOT" "$WORK"
ls -l "$CLI" "$ROOT/.venv/bin/python"
echo "Before run_cli"
touch "$WORK/test_output"
ls -l "$WORK/test_output"
run_cli() {
    local directory="$1"
    local command="$2"
    local output="$3"
    local status

    if (
        cd "$directory" || exit 1
        printf '%s\n' "$command" "y" |
            "$ROOT/.venv/bin/python" "$CLI"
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
