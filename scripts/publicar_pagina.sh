#!/usr/bin/env bash
# Copia pagina/ (la política de privacidad) a la rama gh-pages y hace un commit ahí.
# No hace push: después, `git push origin gh-pages`.
set -euo pipefail

raiz="$(git rev-parse --show-toplevel)"
cd "$raiz"
dir="$(mktemp -d)"
trap 'git worktree remove --force "$dir" >/dev/null 2>&1 || true; rm -rf "$dir"' EXIT

if git show-ref --verify --quiet refs/heads/gh-pages; then
  git worktree add --quiet "$dir" gh-pages
else
  git worktree add --quiet --orphan -b gh-pages "$dir"
fi

find "$dir" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
cp -r pagina/. "$dir/"

cd "$dir"
git add -A
if git diff --cached --quiet >/dev/null 2>&1; then
  echo "gh-pages ya está al día."
else
  git commit --quiet -m "Página: política de privacidad (desde pagina/ de $(git -C "$raiz" rev-parse --short HEAD))"
  echo "Listo: commit en gh-pages. Falta: git push origin gh-pages"
fi
