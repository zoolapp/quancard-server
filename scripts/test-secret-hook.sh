#!/usr/bin/env bash
set -euo pipefail

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

command -v gitleaks >/dev/null || fail "gitleaks is required for this test"
root=$(cd "$(dirname "$0")/.." && pwd)
repo=$(mktemp -d "$root/.secret-hook.XXXXXXXX")
trap 'rm -rf "$repo"' EXIT

unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR GIT_OBJECT_DIRECTORY GIT_ALTERNATE_OBJECT_DIRECTORIES
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
cd "$repo"
git init -q --template=
mkdir -p .git/hooks
cp "$root/.githooks/pre-commit" .git/hooks/pre-commit

{
  printf '%s%s' gh p_
  openssl rand -base64 27 | tr '+/' 'Aa'
} > sample.txt
git add sample.txt
status=0
.git/hooks/pre-commit >/dev/null 2>&1 || status=$?
[[ $status == 1 ]] || fail "expected a leak rejection, got exit $status"
echo "PASS: staged synthetic GitHub token rejected (exit $status)"

git rm -q -f -- sample.txt
echo "hello" > clean.txt
git add clean.txt
.git/hooks/pre-commit >/dev/null 2>&1 || fail "clean staged file rejected"
echo "PASS: clean staged file accepted (exit 0)"
