#!/usr/bin/env bash
# Merge the newest upstream release tag into custom, tag it as vX.Y.Z-m1mc.N, and
# start the release build. A conflict or a failed check stops
# the run before anything reaches custom; merge that release by hand, then rerun.
set -euo pipefail

upstream="${UPSTREAM_URL:-https://github.com/bugzmanov/bookokrat.git}"
git config user.name 'github-actions[bot]'
git config user.email '41898282+github-actions[bot]@users.noreply.github.com'
git fetch --quiet --no-tags "$upstream" '+refs/tags/v*:refs/upstream/tags/v*'

latest="$(git for-each-ref --format='%(refname:lstrip=3)' refs/upstream/tags |
  grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -n 1)"
[ -n "$latest" ] || { echo "::error::No upstream release tag found"; exit 1; }

if ! git merge-base --is-ancestor "refs/upstream/tags/$latest" HEAD; then
  echo "Merging upstream $latest"
  git merge --no-ff --no-commit "refs/upstream/tags/$latest" || true
  # This fork owns its workflows, and the lockfile is regenerated from Cargo.toml.
  git rm -rfq --ignore-unmatch .github/workflows
  git checkout HEAD -- .github/workflows
  if git ls-files --unmerged -- Cargo.lock | grep -q .; then
    git checkout --theirs -- Cargo.lock
    git add Cargo.lock
  fi
  conflicts="$(git diff --name-only --diff-filter=U)"
  if [ -n "$conflicts" ]; then
    echo "::error::Upstream $latest conflicts with the fork in: ${conflicts//$'\n'/, }"
    exit 1
  fi
  cargo metadata --format-version 1 >/dev/null
  git add Cargo.lock
  cargo check --release --locked
  git commit --quiet -m "chore(sync): merge upstream $latest"
  git push origin HEAD:refs/heads/custom
fi

tag="$(git tag --list "$latest-m1mc.*" | sort -V | tail -n 1)"
if [ -z "$tag" ]; then
  tag="$latest-m1mc.1"
  git tag "$tag"
  git push origin "refs/tags/$tag"
fi
if gh release view "$tag" >/dev/null 2>&1; then
  echo "$tag is already released"
else
  gh workflow run release.yml --ref custom -f "tag=$tag"
  echo "Started the build of $tag"
fi
