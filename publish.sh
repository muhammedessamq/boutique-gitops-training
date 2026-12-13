#!/usr/bin/env bash
# CI invokes this inside a fresh checkout of the GitOps repository.
set -euo pipefail
: "${SERVICE:?}" "${IMAGE:?}" "${SOURCE_SHA:?}"
[[ "$SOURCE_SHA" =~ ^[0-9a-f]{7,40}$ ]] || exit 2
[[ "$SERVICE" =~ ^(frontend|productcatalogservice|currencyservice|cartservice)$ ]] || exit 2
[[ "$IMAGE" == *":$SOURCE_SHA" ]] || { echo 'Image tag must equal source SHA'; exit 2; }
[[ -z "$(git status --porcelain)" ]] || { echo 'Fresh clean checkout required'; exit 2; }
git checkout main
# Serialize per GitOps repository with Jenkins lock; bounded retries protect against outside pushes.
for attempt in 1 2 3; do
  git fetch origin main
  git reset --hard origin/main  # Only this fresh, disposable CI checkout.
  python3 edit.py helm image "$IMAGE" --service "$SERVICE"
  helm lint charts/boutique -f environments/dev/values.yaml
  git diff --exit-code && { git rev-parse HEAD > ../gitops-commit.txt; exit 0; }
  git add environments/dev/values.yaml
  git -c user.name='Boutique CI' -c user.email='boutique-ci@example.invalid' commit -m "Release $SERVICE source $SOURCE_SHA"
  if git push origin HEAD:main; then git rev-parse HEAD > ../gitops-commit.txt; exit 0; fi
done
echo 'Push failed; investigate branch policy, authentication or concurrency. Never force-push.' >&2
exit 1
