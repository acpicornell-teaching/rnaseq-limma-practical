#!/usr/bin/env bash
# Checks that no answer to the exercises can be read in the repository.
#
#   tools/check_repo.sh                 every commit reachable from HEAD
#   tools/check_repo.sh A..B            the commits of a range (any arguments of git rev-list)
#
# For each commit it checks that:
#   1. every file marked "filter=git-crypt" in .gitattributes is stored encrypted;
#   2. no file named like a set of answers is stored without that mark;
#   3. no other file carries an answer block (<details>, "**Respuesta:**"...).
#
# Used by .githooks/pre-push (before anything leaves this machine) and by the GitHub workflow.
# It needs git 2.40 or later and neither git-crypt nor the key.
set -euo pipefail

answer_names='(soluci|respuesta|solution|answer)'      # file names that must be encrypted...
allowed_names='^(03_)?DESCIFRAR_SOLUCIONES\.md$'       # ...except the instructions to decrypt
answer_marks='<details|<summary|^[[:space:]]*\*\*(respuestas?|soluci.{1,2}n(es)?)[^[:alnum:]]'

if [ "$#" -eq 0 ]; then set -- HEAD; fi
failures=0
checked=0

fail() {
  echo "  FAIL $1" >&2
  failures=$((failures + 1))
}

for commit in $(git rev-list "$@"); do
  checked=$((checked + 1))
  short=$(git rev-parse --short "$commit")

  # git check-attr prints, for every path, three fields: path, attribute, value.
  while IFS= read -r -d '' path && IFS= read -r -d '' _ && IFS= read -r -d '' filter; do
    if [ "$filter" = "git-crypt" ]; then
      # Only the first bytes are read. Through a plain pipe git would be stopped by SIGPIPE on a
      # large file (an encrypted image) and, with pipefail, the whole check would end there.
      header=$(head -c 10 <(git cat-file blob "$commit:$path") | od -An -c | tr -d ' \n')
      if [ "$header" != '\0GITCRYPT\0' ]; then
        fail "$short $path: marked for git-crypt but stored in clear"
      fi
    elif echo "$path" | grep -qiE "$answer_names" && ! basename "$path" | grep -qE "$allowed_names"; then
      fail "$short $path: looks like a file of answers and is not encrypted"
    fi
  done < <(git ls-tree -r --name-only -z "$commit" | git check-attr --source="$commit" --stdin -z filter)

  # Encrypted files are binary, so -I leaves them out. This script holds the patterns themselves.
  if marks=$(git grep -I -n -i -E "$answer_marks" "$commit" -- . ':(exclude)tools/check_repo.sh' 2>/dev/null); then
    while IFS= read -r line; do
      fail "$short ${line#*:}"
    done <<< "$(echo "$marks" | cut -c1-160)"
  fi
done

if [ "$failures" -gt 0 ]; then
  echo "check_repo: $failures problem(s) in $checked commit(s): answers would be readable." >&2
  exit 1
fi
echo "check_repo: $checked commit(s) checked, no answer readable."
