#!/bin/sh

set -eu

REPOSITORY_URL=${PET_REPOSITORY_URL:-https://raw.githubusercontent.com/atrnh/ashleys-hand-drawn-pets/main}
DEST_ROOT="${CODEX_HOME:-$HOME/.codex}/pets"
FORCE=0

usage() {
    cat <<'EOF'
Usage: install-pet.sh [--force] <pet>

Download and install one hand-drawn pet without cloning the repository.

Options:
  --force  Replace an existing installation of the same pet.
  --help   Show this help text.
EOF
}

fail() {
    echo "install-pet.sh: $*" >&2
    exit 1
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --force)
            FORCE=1
            shift
            ;;
        --help|-h)
            usage
            exit 0
            ;;
        --)
            shift
            break
            ;;
        -*)
            fail "unknown option: $1"
            ;;
        *)
            break
            ;;
    esac
done

[ "$#" -eq 1 ] || {
    usage >&2
    exit 1
}

PET_ID=$1
case "$PET_ID" in
    ""|.*|*[!A-Za-z0-9_-]*)
        fail "invalid pet name: $PET_ID"
        ;;
esac

command -v curl >/dev/null 2>&1 || fail "curl is required"
mkdir -p "$DEST_ROOT"

TARGET="$DEST_ROOT/$PET_ID"
STAGE="$DEST_ROOT/.$PET_ID.download.$$"
BACKUP="$DEST_ROOT/.$PET_ID.backup.$$"

cleanup() {
    [ ! -d "$STAGE" ] || rm -rf "$STAGE"
    if [ -d "$BACKUP" ]; then
        if [ ! -e "$TARGET" ]; then
            mv "$BACKUP" "$TARGET"
        else
            rm -rf "$BACKUP"
        fi
    fi
}
trap cleanup EXIT HUP INT TERM

if [ -e "$TARGET" ] && [ "$FORCE" -ne 1 ]; then
    fail "$TARGET already exists; rerun with --force to replace it"
fi

rm -rf "$STAGE" "$BACKUP"
mkdir "$STAGE"
PET_URL="$REPOSITORY_URL/pets/$PET_ID"

echo "Downloading $PET_ID..."
curl -fsSL --retry 3 "$PET_URL/pet.json" -o "$STAGE/pet.json" \
    || fail "could not download pet.json for '$PET_ID'"
curl -fsSL --retry 3 "$PET_URL/spritesheet.webp" -o "$STAGE/spritesheet.webp" \
    || fail "could not download spritesheet.webp for '$PET_ID'"

[ -s "$STAGE/pet.json" ] || fail "downloaded pet.json is empty"
[ -s "$STAGE/spritesheet.webp" ] || fail "downloaded spritesheet.webp is empty"
grep -Eq '"id"[[:space:]]*:[[:space:]]*"'"$PET_ID"'"' "$STAGE/pet.json" \
    || fail "downloaded manifest id does not match '$PET_ID'"
grep -Eq '"spriteVersionNumber"[[:space:]]*:[[:space:]]*2' "$STAGE/pet.json" \
    || fail "downloaded manifest is not a v2 pet"
grep -Eq '"spritesheetPath"[[:space:]]*:[[:space:]]*"spritesheet\.webp"' "$STAGE/pet.json" \
    || fail "downloaded manifest has an unsupported spritesheet path"

if [ -e "$TARGET" ]; then
    mv "$TARGET" "$BACKUP"
    if ! mv "$STAGE" "$TARGET"; then
        mv "$BACKUP" "$TARGET"
        fail "could not replace $TARGET"
    fi
    rm -rf "$BACKUP"
else
    mv "$STAGE" "$TARGET"
fi

cat <<EOF
Installed $PET_ID → $TARGET

To use your pet:
  • Desktop app: Settings > Pets > Refresh, select the pet, then enter /pet.
  • Codex CLI: enter /pets and choose the pet.
EOF
