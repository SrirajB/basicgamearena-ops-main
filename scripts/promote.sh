#!/usr/bin/env bash
# Usage: ./scripts/promote.sh <ENV> <IMAGE_TAG>
set -euo pipefail
ENV="${1:-stage}"
TAG="${2:?Tag required}"
FILE="${ENV}/app-values.yaml"
if [[ ! -f "$FILE" ]]; then
  echo "No values file at $FILE"; exit 1
fi
echo "Updating $FILE with image.tag=$TAG"
tmp=$(mktemp)
awk -v tag="$TAG" '/^  tag:/{print "  tag: "" tag """; next}1' "$FILE" > "$tmp" && mv "$tmp" "$FILE"
git add "$FILE"
git commit -m "Promote ${ENV} to tag ${TAG}"
echo "Committed. Push and open a PR to trigger Argo CD sync."
