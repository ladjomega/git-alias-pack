#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
usage: git-force-guard.sh [--dry-run] [--remote NAME] [--branch NAME] [--] [args...]

Wraps git push with --force-with-lease and blocks protected branch names.
EOF
}

die() {
  printf 'force-guard: %s\n' "$*" >&2
  exit 1
}

main() {
  local dry_run=0
  local remote="origin"
  local branch=""
  local allow_protected="${FORCE_GUARD_ALLOW_PROTECTED:-0}"
  local -a passthrough=()

  while (($# > 0)); do
    case "$1" in
      --dry-run)
        dry_run=1
        shift
        ;;
      --remote)
        [[ $# -ge 2 ]] || die "--remote needs a value"
        remote="$2"
        shift 2
        ;;
      --branch)
        [[ $# -ge 2 ]] || die "--branch needs a value"
        branch="$2"
        shift 2
        ;;
      --help|-h)
        usage
        return 0
        ;;
      --)
        shift
        passthrough+=("$@")
        break
        ;;
      -*)
        die "unknown option: $1"
        ;;
      *)
        passthrough+=("$1")
        shift
        ;;
    esac
  done

  if [[ -z "$branch" ]]; then
    branch=$(git symbolic-ref --quiet --short HEAD 2>/dev/null) || die "detached HEAD; pass --branch"
  fi

  case "$branch" in
    main|master|release/*)
      if [[ "$allow_protected" != "1" ]]; then
        die "refusing force update to protected branch '$branch'"
      fi
      ;;
  esac

  local -a push_args=(git push "$remote" "$branch" --force-with-lease)
  local arg
  for arg in "${passthrough[@]}"; do
    case "$arg" in
      --force|-f)
        continue
        ;;
      *)
        push_args+=("$arg")
        ;;
    esac
  done

  if ((dry_run)); then
    printf '%q ' "${push_args[@]}"
    printf '\n'
    return 0
  fi

  "${push_args[@]}"
}

main "$@"
