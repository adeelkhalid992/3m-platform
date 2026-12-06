# Zero-downtime deploys (staging)

Current `docker compose` setup uses **health checks** before dependent services start and Traefik routes only to healthy web containers.

For tighter zero-downtime when you scale to production:

1. Run **two API replicas** behind Traefik with `healthcheck` on `/health/ready`.
2. Use **start-first** rolling updates (Docker Swarm or Kubernetes).
3. Keep **pre-deploy backups** enabled in `deploy.sh`.

Image tags are recorded in `deploy/DEPLOYED_VERSION` and `deploy/PREVIOUS_VERSION` for `rollback.sh`.