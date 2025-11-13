# basicgamearena-ops (GitOps repo, for GitHub)

This repo holds env-specific values and Argo CD `Application` manifests for BasicGameArena.

## Layout
- `dev/`, `stage/`, `prod/` : Helm values per environment
- `argo/` : Argo CD Applications
- `terraform/` : Bootstrap Argo CD + kube-prometheus-stack

## Promotion
Update `image.tag` in the env `app-values.yaml` to promote. You can do this by PR, or automate from the app repo with a workflow that commits to this repo using a PAT with `repo` scope.
