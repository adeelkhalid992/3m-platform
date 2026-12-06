# Git push steps (you run these)

Do not commit `.env` files or secrets. Run `git` **inside** each project folder.

## GitHub remotes (configured)

| Local folder | `origin` URL | Default branch on GitHub |
|--------------|------------|---------------------------|
| `3-MedCounter/` | `https://github.com/adeelkhalid992/MedCounter.git` | `master` |
| `2-MartFlow/` | `https://github.com/adeelkhalid992/MartFlow.git` | `master` |
| `1-MedTax/` | `https://github.com/adeelkhalid992/MedTax.git` | (empty / new) |
| `3M-Platform/` | add when `amlogics-platform` repo exists | — |

Verify: `git remote -v`

## Branch naming

GitHub **MedCounter** and **MartFlow** still use **`master`**. Local repos were initialized with **`main`**. Before the first push, pick one:

**Option A — align local to GitHub (keep remote history)**

```powershell
cd 3-MedCounter   # or 2-MartFlow
git checkout -b master
git branch -d main
# first commit, then:
git push -u origin master
```

**Option B — keep `main` on GitHub (change default branch in repo Settings after push)**

```powershell
git push -u origin main
# GitHub → Settings → Branches → set default to main
```

**Option C — replace remote with rebranded tree (destructive to old `master`)**

Only if you intentionally discard old GitHub history:

```powershell
git push -u origin main --force   # or master
```

For **MedTax**, use `main` (or `master`) on an empty repo — no history conflict.

## 1. First commit (each product)

```powershell
cd "D:\Etc\4----- AM-Logics-Projects\Erp-Infrastructure-Main\3-MedCounter"
git add -A
git status   # confirm no .env / secrets
git commit -m "Rebrand to MedCounter and align VPS deploy layout"
git push -u origin master   # or main per option above
```

Repeat for `2-MartFlow` and `1-MedTax`.

## 2. amlogics-platform (`3M-Platform/`)

```powershell
cd "D:\Etc\4----- AM-Logics-Projects\Erp-Infrastructure-Main\3M-Platform"
git remote add origin https://github.com/adeelkhalid992/amlogics-platform.git
git add -A
git commit -m "Initial 3M-Platform shared VPS stack"
git push -u origin main
```

Create the GitHub repo first if it does not exist: `gh repo create adeelkhalid992/amlogics-platform --public`

## After push

1. Secrets: `docs/secrets.md`
2. Variables: `MEDTAX_DOMAIN`, `MEDCOUNTER_DOMAIN`, `MARTFLOW_DOMAIN`
3. Self-hosted runner: `scripts/install-github-runner.sh`
4. Deploy: `docs/first-deploy.md`

Workspace overview: `../../WORKSPACE.md`