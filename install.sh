#!/bin/sh

set -eu

SCRIPT_DIR=$(CDPATH= cd -P "$(dirname "$0")" >/dev/null 2>&1 && pwd)
PETS_DIR="$SCRIPT_DIR/pets"
DEST_ROOT="${CODEX_HOME:-$HOME/.codex}/pets"
FORCE=0

usage() {
    cat <<'EOF'
Usage: ./install.sh [--force] [--list] [pet ...]

Install one or more hand-drawn pets for Codex and the ChatGPT desktop app.
With no pet names, every available pet is installed.

Options:
  --force  Replace an existing installation of the same pet.
  --list   List available pets and exit.
  --help   Show this help text.
EOF
}

list_pets() {
    found=0
    for pet_dir in "$PETS_DIR"/*; do
        [ -d "$pet_dir" ] || continue
        basename "$pet_dir"
        found=1
    done
    if [ "$found" -eq 0 ]; then
        echo "No pets are available." >&2
        return 1
    fi
}

fail() {
    echo "install.sh: $*" >&2
    exit 1
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --force)
            FORCE=1
            shift
            ;;
        --list)
            list_pets
            exit 0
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

[ -d "$PETS_DIR" ] || fail "pet catalog not found: $PETS_DIR"
mkdir -p "$DEST_ROOT"

STAGE=""
BACKUP=""
TARGET=""
cleanup() {
    [ -z "$STAGE" ] || rm -rf "$STAGE"
    if [ -n "$BACKUP" ] && [ -d "$BACKUP" ]; then
        if [ -n "$TARGET" ] && [ ! -e "$TARGET" ]; then
            mv "$BACKUP" "$TARGET"
        else
            rm -rf "$BACKUP"
        fi
    fi
}
trap cleanup EXIT HUP INT TERM

install_pet() {
    pet_id=$1
    case "$pet_id" in
        ""|.*|*/*)
            fail "invalid pet name: $pet_id"
            ;;
    esac

    source_dir="$PETS_DIR/$pet_id"
    target_dir="$DEST_ROOT/$pet_id"
    [ -d "$source_dir" ] || fail "unknown pet '$pet_id' (run ./install.sh --list)"
    [ -s "$source_dir/pet.json" ] || fail "$pet_id is missing pet.json"
    [ -s "$source_dir/spritesheet.webp" ] || fail "$pet_id is missing spritesheet.webp"

    if [ -e "$target_dir" ] && [ "$FORCE" -ne 1 ]; then
        fail "$target_dir already exists; rerun with --force to replace it"
    fi

    STAGE="$DEST_ROOT/.$pet_id.install.$$"
    BACKUP="$DEST_ROOT/.$pet_id.backup.$$"
    TARGET="$target_dir"
    rm -rf "$STAGE" "$BACKUP"
    mkdir "$STAGE"
    cp "$source_dir/pet.json" "$source_dir/spritesheet.webp" "$STAGE/"

    if [ -e "$target_dir" ]; then
        mv "$target_dir" "$BACKUP"
        if ! mv "$STAGE" "$target_dir"; then
            mv "$BACKUP" "$target_dir"
            fail "could not replace $target_dir"
        fi
        rm -rf "$BACKUP"
        BACKUP=""
    else
        mv "$STAGE" "$target_dir"
    fi
    STAGE=""
    TARGET=""
    echo "Installed $pet_id → $target_dir"
}

if [ "$#" -eq 0 ]; then
    found=0
    for pet_dir in "$PETS_DIR"/*; do
        [ -d "$pet_dir" ] || continue
        install_pet "$(basename "$pet_dir")"
        found=1
    done
    [ "$found" -eq 1 ] || fail "no pets are available"
else
    for pet_id do
        install_pet "$pet_id"
    done
fi

cat <<'EOF'

To use your pet:
  • Desktop app: Settings > Pets > Refresh, select the pet, then enter /pet.
  • Codex CLI: enter /pets and choose the pet.
EOF
