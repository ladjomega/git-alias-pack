# git-alias-pack

Git aliases that stay out of the way, plus a force-push guard for the branches you do not want to rewrite.

## Quick start

```sh
git clone https://github.com/ladjomega/git-alias-pack
cd git-alias-pack
./bin/git-force-guard.sh --dry-run --branch main
```

Expected output:

```text
force-guard: refusing force update to protected branch 'main'
```

For a feature branch the guard prints the push it would run:

```sh
./bin/git-force-guard.sh --dry-run --branch feat/login
# git push origin feat/login --force-with-lease
```

Then include the aliases:

```sh
git config --global include.path "$PWD/.gitconfig"
git config --get alias.lg
```

## What is in the pack

The repo has three pieces:

- `.gitconfig` includes `git/aliases.gitconfig`.
- `git/aliases.gitconfig` holds short aliases for status, log, branch, amend, and WIP commits.
- `bin/git-force-guard.sh` wraps `git push --force-with-lease` and refuses protected branch names.

The guard is deliberately boring. It does not call the network, read tokens, or rewrite history on its own.

## Guard rules

- `main`, `master`, and `release/*` are blocked by default.
- Set `FORCE_GUARD_ALLOW_PROTECTED=1` only when you mean it.
- Plain `--force` and `-f` are removed from the forwarded arguments.
- `--dry-run` prints the final command and exits zero.
- Detached HEAD needs an explicit `--branch`.

Example:

```sh
FORCE_GUARD_ALLOW_PROTECTED=1 ./bin/git-force-guard.sh --branch release/1.2
```

## Alias helpers

Source `lib/git-aliases.sh` from an interactive shell if you want a quick health check:

```sh
. ./lib/git-aliases.sh
git_alias_doctor
```

The helper checks that the include file exists, the guard is executable, and the alias file is present. It does not edit your global config.

## Tests

```sh
bash -n bin/git-force-guard.sh
bash -n lib/git-aliases.sh
bash -n tests/guard_test.sh
./tests/guard_test.sh
```

The test script builds a throwaway repo under `mktemp -d`, checks protected branch refusal, and checks that a feature branch dry run contains `--force-with-lease`.

## Limits

The pack assumes bash and a normal Git install. It does not manage hooks, signing keys, or remote credentials. Keep the guard out of automated release jobs unless you set the protected branch override on purpose.
