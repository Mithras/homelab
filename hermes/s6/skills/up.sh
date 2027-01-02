#!/command/with-contenv sh
set -euo pipefail

if [ "$(id -u)" = 0 ]; then
    exec /command/s6-setuidgid hermes "$0" "$@"
fi

SKILLS="${HERMES_HOME:-/opt/data}/skills"
MANIFEST="$SKILLS/.bundled_manifest"
BUNDLED_SKILLS="${HERMES_BUNDLED_SKILLS:-/opt/hermes/skills}"
TMP=$(mktemp -d)
[ -d "$BUNDLED_SKILLS" ] || { echo "no bundled skills"; exit 1; }

# 1. Reset and lock stock built-ins
chmod -R u+w "$SKILLS"
find "$BUNDLED_SKILLS" -type f -name SKILL.md -printf '%h\n' |
while IFS= read -r SKILL_DIR; do
    SKILL=${SKILL_DIR##*/}
    REL=${SKILL_DIR#"$BUNDLED_SKILLS"/}
    # Drop dups
    find "$SKILLS" -type d \( -name "$SKILL" -o -name "$SKILL.rollback-broken" \) \
        ! -path "$SKILLS/$REL" ! -path "$SKILLS/.archive/*" -exec rm -rf {} +
    hermes skills reset "$SKILL" --restore --yes
    hermes curator lock "$SKILL"
done

# 2. Remove legacy built-ins
chmod -R u+w "$SKILLS"
cut -d: -f1 "$MANIFEST" | sort -u > "$TMP/old"
rm -f "$MANIFEST"
hermes skills reset hermes-agent --restore --yes
[ -s "$MANIFEST" ] || { echo "empty .bundled_manifest"; exit 1; }
cut -d: -f1 "$MANIFEST" | sort -u > "$TMP/new"
comm -23 "$TMP/old" "$TMP/new" | while IFS= read -r SKILL; do
    hermes curator archive "$SKILL" || hermes skills uninstall "$SKILL" --yes || echo "remove $SKILL failed"
done


# hermes skills list
# hermes skills list-modified

# hermes curator usage 
# hermes curator status
# hermes curator list-unmanaged
# hermes curator adopt --all-unmanaged

