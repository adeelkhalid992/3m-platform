# GitHub Issues migration (after repo rename)

Run after renaming **MedicalStore** → `medcounter` and **POS-main** → `martflow`, and creating `medtax`.

## Renamed repos

- Issues and PR history **stay on the repo**; URLs redirect for a time.
- Review open issues: update titles/bodies that mention `MedicalStore`, `POS-main`, `hospital-fbr`, or old paths.
- Re-link **Projects** boards if any items broke.
- Confirm issue templates under `.github/ISSUE_TEMPLATE/` use MedTax / MedCounter / MartFlow names.

## New `medtax` repo

- No inherited issues; optionally open a pinned **Rebrand / contributor guide** issue.
- Migrate any tracking from local notes or duplicate issues manually.

## Labels (optional)

`medtax`, `medcounter`, `martflow`, `platform`, `fbr`, `pakistan`

## Checklist

- [ ] `medcounter` issues reviewed
- [ ] `martflow` issues reviewed
- [ ] `medtax` initial tracker or pin issue
- [ ] Milestones renamed if they used old product names