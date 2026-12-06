# Git push steps (you run these)

Do not commit `.env` files or secrets. Run `git` **inside** each project folder.

## GitHub remotes (configured)

| Local folder | `origin` URL | Default branch |
|--------------|------------|----------------|
| `3-MedCounter/` | `https://github.com/adeelkhalid992/MedCounter.git` | `main` |
| `2-MartFlow/` | `https://github.com/adeelkhalid992/MartFlow.git` | `main` |
| `1-MedTax/` | `https://github.com/adeelkhalid992/MedTax.git` | `main` |
| `3M-Platform/` | `https://github.com/adeelkhalid992/3m-platform.git` | `main` |

All four repos use **`main`** for production/default and **`develop`** for staging. Verify: `git remote -v`

## 1. First commit (each product)

```powershell
cd "D:\Etc\4----- AM-Logics-Projects\Erp-Infrastructure-Main\3-MedCounter"
git add -A
git status   # confirm no .env / secrets
git commit -m "Rebrand to MedCounter and align VPS deploy layout"
git push -u origin main
```

Repeat for `2-MartFlow` and `1-MedTax`.

## 2. 3m-platform (`3M-Platform/`)

```powershell
cd "D:\Etc\4----- AM-Logics-Projects\Erp-Infrastructure-Main\3M-Platform"
git remote add origin https://github.com/adeelkhalid992/3m-platform.git
git add -A
git commit -m "Initial 3M-Platform shared VPS stack"
git push -u origin main
```

Create the GitHub repo first if it does not exist: `gh repo create adeelkhalid992/3m-platform --public`

## After push

1. Secrets: `docs/secrets.md`
2. Variables: `MEDTAX_DOMAIN`, `MEDCOUNTER_DOMAIN`, `MARTFLOW_DOMAIN`
3. Self-hosted runner: `scripts/install-github-runner.sh`
4. Deploy: `docs/first-deploy.md`

Workspace overview: `../../WORKSPACE.md`