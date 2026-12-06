# GitHub organization (optional)

1. Create organization at https://github.com/organizations/plan
2. Transfer or recreate the four repositories under the org
3. Register self-hosted runner at **Organization → Settings → Actions → Runners**
4. Use `RUNNER_URL=https://github.com/YOUR_ORG` in `install-github-runner.sh`

All application workflows use `runs-on: [self-hosted, staging]`.