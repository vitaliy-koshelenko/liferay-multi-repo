# Repo Sync Script

A shell script for bidirectional synchronization between two Git repositories:
- **origin** → `https://github.com/vitalii-koshelenko/liferay-multi-repo`
- **cloned** → `https://github.com/vitaliy-koshelenko/liferay-multi-repo`

---

## Setup

### 1. Initialize remotes (one-time)

```bash
# Add origin remote
git remote add origin https://github.com/vitalii-koshelenko/liferay-multi-repo

# Add cloned remote
git remote add cloned https://github.com/vitaliy-koshelenko/liferay-multi-repo
```

> **Note:** If either remote is missing when the script runs, it will be added automatically.

### 2. Make the script executable

```bash
chmod +x sync.sh
```

---

## Usage

```
./sync.sh [--branch <name>] [--from origin|cloned]
```

### Options

| Option | Description |
|---|---|
| `--branch <name>` | Branch to sync. Defaults to the currently checked-out branch. |
| `--from <remote>` | Sync direction. Omit for full two-way sync. |
| `-h`, `--help` | Show usage information. |

### Examples

```bash
# Sync current branch in both directions (most common)
./sync.sh

# Sync a specific branch in both directions
./sync.sh --branch dev

# One-way: pull from origin, push to cloned
./sync.sh --from origin

# One-way: pull from cloned, push to origin
./sync.sh --from cloned

# Specific branch, one direction
./sync.sh --branch feature/my-feature --from cloned
```

---

## How It Works

When run without `--from`, the script performs a **full two-way sync** in two steps:

```
Step 1:  origin/BRANCH  →  (merge)  →  cloned/BRANCH
Step 2:  cloned/BRANCH  →  (merge)  →  origin/BRANCH
```

Each step:
1. Fetches the branch from the source remote
2. Merges it into the local branch
3. Pushes the result to the target remote

---

## Conflict Handling

If a merge conflict is detected, the script stops and displays an error. To recover:

1. Resolve the conflicts in your editor
2. Stage the resolved files:
   ```bash
   git add <resolved-files>
   git commit
   ```
3. Push manually to the target remote:
   ```bash
   git push origin <branch>
   # or
   git push cloned <branch>
   ```
4. Re-run `./sync.sh` to complete the remaining sync direction if needed.

---

## Notes

- The script uses `git merge` (not rebase) to preserve commit history on both repos.
- Merge commits are auto-generated with the message: `chore: sync <branch> from <remote>`.
- Both remotes must be accessible (correct permissions / SSH keys or HTTPS credentials configured).
- A new note from cloned repository.