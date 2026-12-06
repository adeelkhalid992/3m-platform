# Branch protection rules

Configure in **GitHub → Settings → Branches** for each application repo.

## `main` (production)

- Require pull request before merging
- Require 1 approval
- Require status checks: `build-and-test`, `security-scan`
- Require conversation resolution
- Restrict pushes to admins only
- Require deployment environment `production` for deploy job

## `develop` (staging)

- Require pull request (optional for solo dev)
- Require status checks: `build-and-test`
- Auto-deploy to staging on merge via workflow

## `feature/*`

- No protection; CI runs on PR to `develop`.