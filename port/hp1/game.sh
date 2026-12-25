# Harry Potter and the Philosopher's Stone
FOLDERS="System Maps Textures Sounds Music Help"
ARGS=()

prepare_game() {
  # A copy of a multilingual CD keeps each language in numbered folders (System/0, Textures/0, ...); the PC installer moves the
  # chosen one a level up. The same is done here, for the language in gamedata/language.txt (eng, fre, ger, ...; default eng,
  # or the disc's first). An installed copy has no such folders and is left alone.
  ini_language() { sed -n 's/^Language=\([A-Za-z]*\).*/\1/p' "$1" 2> /dev/null | head -n 1 | tr 'A-Z' 'a-z'; }
  wanted=$(head -n 1 "$DATADIR/language.txt" 2> /dev/null | tr 'A-Z' 'a-z' | tr -cd 'a-z')
  pick=""
  for ini in "$DATADIR"/System/[0-9]*/Default.ini; do
    [ -f "$ini" ] || continue
    [ -z "$pick" ] && pick="$ini"
    [ "$(ini_language "$ini")" = "${wanted:-eng}" ] && pick="$ini" && break
  done
  if [ -n "$pick" ] && [ "$(ini_language "$pick")" != "$(ini_language "$DATADIR/System/Default.ini")" ]; then
    number=$(basename "$(dirname "$pick")")
    echo "Setting up language: $(ini_language "$pick") (disc folder $number)"
    for d in Textures Sounds Help System; do
      [ -d "$DATADIR/$d/$number" ] && cp -f "$DATADIR/$d/$number"/* "$DATADIR/$d/"
    done
  fi
}
