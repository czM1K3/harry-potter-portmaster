# Harry Potter and the Prisoner of Azkaban
FOLDERS="System Maps Textures Sounds Music Help Animations StaticMeshes Movies"
ARGS=()

prepare_game() {
  export HP3_PHASES=0                          # no time measurements for the log
  if [ "$RAM_MB" -lt 3000 ]; then
    export HP3_MAX_TEXTURE=512                 # Mali has no DXT textures: decoded they take 4-8 times the memory
    export HP3_VCACHE_BUDGET=50331648
  fi
}
