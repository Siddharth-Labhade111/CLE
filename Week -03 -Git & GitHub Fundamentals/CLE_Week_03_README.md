# CLE Week 03 - Git and GitHub Fundamentals

**Name:** Labhade Siddharth Popat  
**College:** Sanjivani College of Engineering, Kopargaon  
**Domain:** Big Data & EDW  
**Mentor:** Kunal Kelkar  
**Program:** Celebal Learning Engagement (CLE)

## Objective

Practise Git version control and GitHub collaboration through repository cloning, branching, staging, committing, publishing, pull requests, review, merge conflict resolution and final synchronisation.

## Tools

- Git 2.42.0.windows.2
- GitHub
- Visual Studio Code
- Windows PowerShell

## Repository and evidence

- [CLE repository](https://github.com/Siddharth-Labhade111/CLE)
- [Pull Request #1 - Week 03 Git and GitHub Fundamentals](https://github.com/Siddharth-Labhade111/CLE/pull/1)
- [Self-review comment](https://github.com/Siddharth-Labhade111/CLE/pull/1#pullrequestreview-6454864292)
- Assignment report and screenshot evidence provided separately.

## Practical task status

- [x] Verify Git installation and configuration.
- [x] Clone the existing CLE repository.
- [x] Synchronise the main branch.
- [x] Verify already-uploaded Week 01 and Week 02 assignment files.
- [x] Create a feature branch.
- [x] Configure and validate .gitignore.
- [x] Stage and commit changes.
- [x] Push the feature branch.
- [x] Create a pull request.
- [x] Intentionally create and resolve a merge conflict.
- [x] Inspect changes and document a self-review.
- [x] Merge the pull request into main.
- [x] Synchronise local main with origin/main.
- [ ] Perform an external peer review.

**Review qualification:** The PR contains a self-review comment by its author. No external review or peer approval is evidenced; this requirement remains pending.

## Repository structure

```text
CLE/
├── .gitignore
├── README.md
├── Week -01 - SQL/
├── Week -02 -Python for Data Engineers/
├── Week -03 -Git & GitHub Fundamentals/
│   ├── README.md
│   └── merge-conflict-demo.txt
└── Other CLE weekly assignment folders/
```

The original local assignments were retained separately under `D:\Internship\CLE`. The repository was cloned into `D:\Internship\CLE-GitHub`.

## Branching strategy

| Branch | Purpose |
|---|---|
| main | Stable assignment repository |
| feature/week-03-git-github | Week 03 changes |
| practice/week-03-conflict | Controlled conflict demonstration |

## Practical Git commands

The following sequence documents the exercises performed. Do not repeat the write, branch creation or merge commands against the already-merged repository merely to reproduce these steps.

### 1. Verify and clone the repository

```powershell
git --version
git config --global user.name
git config --global user.email
cd "D:\Internship"
git clone https://github.com/Siddharth-Labhade111/CLE.git CLE-GitHub
cd CLE-GitHub
git status
git remote -v
git branch -a
code .
```

### 2. Synchronise and create a feature branch

```powershell
git pull origin main
git switch -c feature/week-03-git-github
git branch
git status
git ls-files | Select-String -Pattern 'Week\s*-\s*0[123]'
```

The existing Week 01 and Week 02 files were verified; duplicate uploads were unnecessary.

### 3. Configure and validate ignore rules

The root .gitignore includes Python virtual environments, bytecode, test and lint caches, environment variables, logs, and operating system files. These rules affect untracked matching paths, not files already tracked by Git.

```powershell
git check-ignore -v .venv/Scripts/python.exe __pycache__/test.pyc .env logs/pipeline.log
git add .gitignore
git diff --cached --stat
git commit -m "Add gitignore for Python projects and sensitive files"
git log --oneline -5
git status
```

### 4. Commit documentation and push

```powershell
git add "Week -03 -Git & GitHub Fundamentals/README.md"
git commit -m "Add Week 03 Git and GitHub assignment documentation"
git push -u origin feature/week-03-git-github
```

Open PR #1 with `main` as base and `feature/week-03-git-github` as compare.

### 5. Reproduce a controlled merge conflict

Use a demonstration file on the feature and practice branches without modifying previous assignments.

```powershell
$demo = "Week -03 -Git & GitHub Fundamentals/merge-conflict-demo.txt"
Set-Content -LiteralPath $demo -Value "Workflow: Initial version" -Encoding ascii
git add -- $demo
git commit -m "Add merge conflict demonstration file"

git switch -c practice/week-03-conflict
Set-Content -LiteralPath $demo -Value "Workflow: Data validation" -Encoding ascii
git add -- $demo
git commit -m "Update workflow on practice branch"

git switch feature/week-03-git-github
Set-Content -LiteralPath $demo -Value "Workflow: Data transformation" -Encoding ascii
git add -- $demo
git commit -m "Update workflow on feature branch"

git merge practice/week-03-conflict
git status
Get-Content -LiteralPath $demo
```

Expected conflict markers were observed:

```text
<<<<<<< HEAD
Workflow: Data transformation
=======
Workflow: Data validation
>>>>>>> practice/week-03-conflict
```

### 6. Resolve and publish

```powershell
Set-Content -LiteralPath $demo -Value "Workflow: Data transformation and data validation" -Encoding ascii
git add -- $demo
git status
git commit -m "Resolve merge conflict by combining workflow changes"
git log --oneline --graph --all -12
git status
git push origin feature/week-03-git-github
```

Both workflow changes were retained in the resolved file.

### 7. Review and merge

I examined the changed files and submitted a self-review comment. GitHub does not permit the PR author to approve their own PR. External peer review is pending. I updated the practical task status in the README and pushed the update, then merged PR #1 into main from GitHub.

```powershell
git switch main
git pull origin main
git status
git log --oneline --graph --all -12
```

## Verified commit history

| Commit | Description |
|---|---|
| 69f776b | Add gitignore for Python projects and sensitive files |
| 9a2e249 | Add Week 03 Git and GitHub assignment documentation |
| fa1b8bd | Add merge conflict demonstration file |
| dfd01ac | Update workflow on practice branch |
| c56d6a7 | Update workflow on feature branch |
| 9f4f38c | Resolve merge conflict by combining workflow changes |
| 16eff19 | Update Week 03 practical task and review status |
| cea361b | Merge pull request #1 |

## Final results

- Pull Request #1: merged
- Commits included in PR: 7
- Files changed: 3
- Final diff: 44 lines added
- Merge conflict: successfully resolved
- Local main and origin/main: both at cea361b
- Self-review: documented
- External peer review: pending

## Key learnings

- Git repositories distinguish the working tree, staging area and commit history.
- Remote tracking branches help verify local/remote synchronisation.
- Feature branches isolate changes before integration into main.
- Ignore rules help prevent unintended untracked files from being committed.
- Pull requests make proposed changes and review history visible.
- Conflicts arise when competing edits overlap; the intended content must be reconciled and staged before a merge can finish.
- A self-review is not the same as a peer review.

## Conclusion

The practical Git workflow was successfully demonstrated, from cloning through branching, publishing, conflict resolution and merging. The external peer review remains to be completed with another participant.
