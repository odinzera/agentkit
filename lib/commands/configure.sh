# shellcheck shell=bash
# agentkit configure
cmd_configure() {
  local t s k
  echo "Available targets: $(available_targets | paste -sd' ')"
  read -rp "Targets to install into [$TARGETS]: " t; t=${t:-$TARGETS}
  read -rp "Scope (global/project) [$SCOPE]: " s; s=${s:-$SCOPE}
  read -rp "Kinds [$KINDS]: " k; k=${k:-$KINDS}
  read -rp "Industries (blank = all; see './agentkit.sh industries') [$INDUSTRY]: " IND_IN; IND_IN=${IND_IN:-$INDUSTRY}
  read -rp "Only these items (blank = all) [$ONLY]: " ONLY_IN; ONLY_IN=${ONLY_IN:-$ONLY}
  read -rp "Exclude items [$EXCLUDE]: " EX_IN; EX_IN=${EX_IN:-$EXCLUDE}
  local opt; opt=$(for kd in "${KIND_DIRS[@]}"; do items "$kd" | while IFS=$'\t' read -r n p; do is_optional "$kd" "$p" && echo "$n"; done; done | paste -sd' ')
  read -rp "Optional items to include (${opt:-none available}) [$WITH]: " WITH_IN; WITH_IN=${WITH_IN:-$WITH}
  read -rp "Symlink skills instead of copying? (0/1) [$LINK_SKILLS]: " L; L=${L:-$LINK_SKILLS}
  cat >"$CONFIG_FILE" <<EOF
# agentkit configuration — sourced by agentkit.sh. Command-line flags override these.
TARGETS="$t"          # $(available_targets | paste -sd' ') (space or comma separated) or all
SCOPE="$s"            # global | project
PROJECT_DIR=""        # used when SCOPE=project (blank = current dir)
KINDS="$k"
INDUSTRY="$IND_IN"    # blank = every industry; e.g. "coding music"
ONLY="$ONLY_IN"       # blank = everything in the catalog
EXCLUDE="$EX_IN"
WITH="$WITH_IN"       # optional items to include
LINK_SKILLS=$L       # 1 = symlink skills to the catalog
EOF
  info "wrote $CONFIG_FILE"
}
