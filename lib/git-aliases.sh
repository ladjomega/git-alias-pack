# shellcheck shell=bash
# Sourced helpers for checking the alias pack.

git_alias_root() {
  local script_dir
  script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
  printf '%s\n' "$(cd "$script_dir/.." && pwd)"
}

git_alias_doctor() {
  local root
  root=$(git_alias_root)
  local config="$root/.gitconfig"
  local aliases="$root/git/aliases.gitconfig"
  local guard="$root/bin/git-force-guard.sh"
  local rc=0

  if [[ ! -f "$config" ]]; then
    printf 'missing %s\n' "$config" >&2
    rc=1
  elif ! grep -Fq 'path = git/aliases.gitconfig' "$config"; then
    printf 'include path not found in %s\n' "$config" >&2
    rc=1
  fi

  if [[ ! -f "$aliases" ]]; then
    printf 'missing %s\n' "$aliases" >&2
    rc=1
  fi

  if [[ ! -x "$guard" ]]; then
    printf 'guard is not executable: %s\n' "$guard" >&2
    rc=1
  fi

  if [[ "$rc" -eq 0 ]]; then
    printf 'alias pack looks healthy\n'
  fi
  return "$rc"
}
