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

## Git Workflow

### Create and push a branch
```
git switch -c branch_name
git add .
git commit -m "message"
git push -u origin branch_name
```
### Switch, pull, and merge
```
git switch branch_name
git pull origin branch_name
git merge branch_name
git push -u origin branch_name
```

*Clean merges create the merge commit automatically — no extra `git add` or `git commit` needed.*

### Delete a branch
```
git branch -d branch_name          # local
git push origin -d branch_name     # remote
```

### Reset / clean up
```
git reset HEAD~1                   # undo last commit
rm -rf .git                        # remove local git history entirely
```

## Copy and Move Files
- Copy a file into a folder
```
cp excel1.xlsx ../2/
```

- Copy a folder recursively
```
cp -r 1/ 2/
```
- Move a file into a folder
```
mv excel2.xlsx ../1/
```
- Rename a file
```
mv excel1.xlsx excel3.xlsx
```

## Rule of Thumb: `not_null` tests
- Use `not_null` when a column is used to derive values.
- Primary key columns in the original table are already guaranteed non-null, so `not_null` is redundant there.
- For composite primary keys (grain definitions), if any column was not already declared `NOT NULL` in the source, it should be given a `not_null` test. 