# Harry Potter and the Chamber of Secrets
FOLDERS="System Maps Textures Sounds Music Help"
# This game picks its save slot before it starts: --hp2-menu is that screen (New Game, Load Game, Exit).
ARGS=(--hp2-savedir "$DATADIR/Save" --hp2-menu)

prepare_game() {
  mkdir -p "$DATADIR/Save"
}
