# Slack notifications

1. Create an incoming webhook in Slack → **Apps → Incoming Webhooks**
2. Add `SLACK_WEBHOOK_URL` to GitHub Secrets and each app `.env` on VPS
3. `rollback.sh` posts on rollback when `SLACK_WEBHOOK_URL` is set

Extend `.github/workflows/deploy.yml` with `slackapi/slack-github-action` on `if: always()` after deploy jobs.