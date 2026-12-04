# shellcheck shell=bash
# Selection: which catalog items apply to this run (--only/--exclude/--with/--industry/targets).

selected() {
  local n=" ${1,,} "
  [[ $ONLY_LIST == "  " || $ONLY_LIST == *"$n"* ]] && [[ $EXCLUDE_LIST != *"$n"* ]]
}

# wanted KIND NAME PATH TARGET — should this item be acted on for this target?
wanted() {
  local kind=$1 name=$2 f n=" ${2,,} " only
  f=$(item_file "$kind" "$3")
  selected "$name" || return 1
  # optional items install only when asked for by name (--only / --with);
  # status and uninstall always consider them so nothing is left behind
  if [[ $AK_ACTION == install ]] && is_optional "$kind" "$3"; then
    [[ $ONLY_LIST == *"$n"* || $WITH_LIST == *"$n"* ]] || return 1
  fi
  # --industry limits agents that belong to an industry; everything else passes
  if [[ $INDUSTRY_LIST != "  " ]]; then
    local ind; ind=$(item_industry "$kind" "$3")
    [[ -z $ind || $INDUSTRY_LIST == *" ${ind,,} "* ]] || return 1
  fi
  only=$(fm_get "$f" targets)   # optional per-item target restriction
  [[ -z $only || " $(split_list "$only" | tr '\n' ' ') " == *" $4 "* ]]
}
