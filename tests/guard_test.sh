#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
guard="$root/bin/git-force-guard.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

fail() {
  printf 'not ok: %s\n' "$*" >&2
  exit 1
}

repo="$tmp/repo"
git init -q "$repo"
git -C "$repo" config user.name "Guard Test"
git -C "$repo" config user.email "guard-test"
printf 'one\n' > "$repo/file.txt"
git -C "$repo" add file.txt
git -C "$repo" commit -qm "init"

if "$guard" --dry-run --branch main >"$tmp/out" 2>"$tmp/err"; then
  fail "protected branch was allowed"
else
  status=$?
  [[ "$status" -eq 1 ]] || fail "unexpected status for protected branch: $status"
  grep -Fq "refusing force update" "$tmp/err" || fail "missing refusal message"
fi

if ! "$guard" --dry-run --branch feat/login >"$tmp/out" 2>"$tmp/err"; then
  fail "feature branch dry run failed"
fi
grep -Fq -- "--force-with-lease" "$tmp/out" || fail "missing lease flag"

if "$guard" --dry-run --branch main --force >"$tmp/out" 2>"$tmp/err"; then
  fail "force flag bypassed protected branch"
else
  status=$?
  [[ "$status" -eq 1 ]] || fail "unexpected force status: $status"
fi

printf 'guard tests passed\n'
