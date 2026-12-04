# shellcheck shell=bash
# agentkit industries
cmd_industries() {
  local name path ind inds
  inds=$(items agents | while IFS=$'\t' read -r _ path; do item_industry agents "$path"; done | sort -u)
  printf '%sThe Citadel%s\n' "$C_B" "$C_0"
  for ind in $inds; do
    [[ $INDUSTRY_LIST == "  " || $INDUSTRY_LIST == *" ${ind,,} "* ]] || continue
    printf '\n%s%s%s\n' "$C_B" "$ind" "$C_0"
    while IFS=$'\t' read -r name path; do
      [[ $(item_industry agents "$path") == "$ind" ]] || continue
      printf '  %-24s %s%s%s\n' "$name" "$C_D" "$(describe agents "$path" | cut -c1-80)" "$C_0"
    done < <(items agents)
  done
}
