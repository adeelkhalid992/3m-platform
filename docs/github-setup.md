# GitHub repositories

Host under **`adeelkhalid992`** (rename/create in GitHub Settings — run locally for push).

| Repo | Purpose | Local workspace folder |
|------|---------|------------------------|
| `amlogics-platform` | Traefik, SQL, Redis, observability, runbooks | `3M-Platform/` |
| [MedTax](https://github.com/adeelkhalid992/MedTax) | MedTax (clinic FBR) | `1-MedTax/` |
| [MedCounter](https://github.com/adeelkhalid992/MedCounter) | MedCounter (pharmacy) | `3-MedCounter/` |
| [MartFlow](https://github.com/adeelkhalid992/MartFlow) | MartFlow (retail POS) | `2-MartFlow/` |

## Remotes (local)

Product folders already have `origin` pointing at the URLs above. First push: [PUSH_INSTRUCTIONS.md](PUSH_INSTRUCTIONS.md) (`main` vs GitHub `master` on MedCounter/MartFlow).

## Still to create on GitHub

- `amlogics-platform` for `3M-Platform/`

## Branch protection

See [branch-protection.md](branch-protection.md).

## Issues migration

See [github-issues-migration.md](github-issues-migration.md).

## Push example (platform)

```powershell
cd "D:\Etc\4----- AM-Logics-Projects\Erp-Infrastructure-Main\3M-Platform"
git remote add origin https://github.com/adeelkhalid992/amlogics-platform.git
git push -u origin main
```

Each product repo: `main` + `develop`, CI at `.github/workflows/` at **folder root** (`1-MedTax/`, etc.), which becomes GitHub repo root after push.

Platform repo CI is limited to shared operations (e.g. backup verify) — see [MONOREPO_GIT.md](MONOREPO_GIT.md).