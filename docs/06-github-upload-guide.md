# GitHub Upload Guide

## Option 1: Upload via GitHub Website

1. Create a new empty GitHub repository.
2. Open the local folder `Exception-Based-Inventory-Alert-System`.
3. Upload all files from that folder to the repository root.
4. Confirm that `README.md` appears at the top level.

## Option 2: Upload via Git

Run these commands inside the project folder:

```powershell
git init
git add .
git commit -m "Initial capstone project submission"
git branch -M main
git remote add origin <your-github-repo-url>
git push -u origin main
```

## Recommended Repository Name

`exception-based-inventory-alert-system-abap`

## Recommended Short Description

SAP ABAP capstone project for exception-based inventory analysis with ALV reporting.

## What to Keep in the Repo

- `src/` ABAP source
- `docs/` documentation
- `samples/` scenario file
- `submission/` reference project PDF

## What Not to Keep in the Repo

- Random screenshots unrelated to the project
- Temporary exports
- Personal unrelated files

