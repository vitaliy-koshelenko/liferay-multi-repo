#!/bin/bash
set -e

# ── Config ────────────────────────────────────────────────────────────────────
ORIGIN_REMOTE="origin"                                          # vitalii-koshelenko
CLONED_REMOTE="cloned"                                          # vitaliy-koshelenko
ORIGIN_URL="https://github.com/vitalii-koshelenko/liferay-multi-repo"
CLONED_URL="https://github.com/vitaliy-koshelenko/liferay-multi-repo"
# ─────────────────────────────────────────────────────────────────────────────

# ── Colors ────────────────────────────────────────────────────────────────────
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m' # No Color
# ─────────────────────────────────────────────────────────────────────────────

# ── Helpers ───────────────────────────────────────────────────────────────────
info()    { echo -e "${CYAN}ℹ️  $1${NC}"; }
success() { echo -e "${GREEN}✅ $1${NC}"; }
warn()    { echo -e "${YELLOW}⚠️  $1${NC}"; }
error()   { echo -e "${RED}❌ $1${NC}"; exit 1; }
# ─────────────────────────────────────────────────────────────────────────────

# ── Usage ─────────────────────────────────────────────────────────────────────
# ./sync.sh                        → sync current branch, both directions
# ./sync.sh --branch <name>        → sync a specific branch
# ./sync.sh --from origin          → pull origin → push to cloned
# ./sync.sh --from cloned          → pull cloned → push to origin
# ./sync.sh --branch <name> --from <remote>
# ─────────────────────────────────────────────────────────────────────────────

# ── Parse args ────────────────────────────────────────────────────────────────
BRANCH=""
FROM=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --branch) BRANCH="$2"; shift 2 ;;
    --from)   FROM="$2";   shift 2 ;;
    -h|--help)
      echo "Usage: ./sync.sh [--branch <name>] [--from origin|cloned]"
      exit 0
      ;;
    *) error "Unknown argument: $1" ;;
  esac
done

# Default branch = current branch
if [[ -z "$BRANCH" ]]; then
  BRANCH=$(git symbolic-ref --short HEAD 2>/dev/null) || error "Not in a git repo."
fi
# ─────────────────────────────────────────────────────────────────────────────

# ── Ensure remotes exist ──────────────────────────────────────────────────────
ensure_remote() {
  local name=$1
  local url=$2
  if ! git remote get-url "$name" &>/dev/null; then
    warn "Remote '$name' not found — adding it now..."
    git remote add "$name" "$url"
    success "Remote '$name' added → $url"
  fi
}

ensure_remote "$ORIGIN_REMOTE" "$ORIGIN_URL"
ensure_remote "$CLONED_REMOTE" "$CLONED_URL"
# ─────────────────────────────────────────────────────────────────────────────

# ── Sync function ─────────────────────────────────────────────────────────────
sync_from() {
  local source=$1   # remote to pull FROM
  local target=$2   # remote to push TO

  info "Fetching branch '$BRANCH' from '$source'..."
  git fetch "$source" "$BRANCH"

  info "Merging $source/$BRANCH into local $BRANCH..."
  git checkout "$BRANCH"
  git merge "$source/$BRANCH" --no-edit -m "chore: sync $BRANCH from $source" || {
    error "Merge conflict detected. Resolve conflicts, then run: git push $target $BRANCH"
  }

  info "Pushing '$BRANCH' to '$target'..."
  git push "$target" "$BRANCH"

  success "Synced '$BRANCH': $source → $target"
}
# ─────────────────────────────────────────────────────────────────────────────

# ── Main ──────────────────────────────────────────────────────────────────────
echo ""
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${CYAN}  🔄 Repo Sync  |  branch: ${YELLOW}$BRANCH${NC}"
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

case "$FROM" in
  "origin")
    sync_from "$ORIGIN_REMOTE" "$CLONED_REMOTE"
    ;;
  "cloned")
    sync_from "$CLONED_REMOTE" "$ORIGIN_REMOTE"
    ;;
  "")
    # No --from specified: sync both directions
    # Step 1: pull origin → merge → push to cloned
    sync_from "$ORIGIN_REMOTE" "$CLONED_REMOTE"
    echo ""
    # Step 2: pull cloned → merge → push to origin
    sync_from "$CLONED_REMOTE" "$ORIGIN_REMOTE"
    ;;
  *)
    error "--from must be 'origin' or 'cloned'"
    ;;
esac

echo ""
success "All done! Branch '$BRANCH' is in sync across both repos."
echo ""