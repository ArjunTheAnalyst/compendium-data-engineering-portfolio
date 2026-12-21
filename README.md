# Notes

## Push Project to GitHub

1. Create an empty repository on GitHub.
2. Initialize Git and push locally:

```bash
git init

git add .

git commit -m "add EDA queries"

git remote add origin https://github.com/ArjunTheAnalyst/compendium-data-engineering-portfolio.git

git push -u origin main
```

## Dependency Order (Creation, Deletion, Insertion)
- **Creation:** Parent → Child
- **Deletion:** Child → Parent
- **Insertion:** Parent → Child