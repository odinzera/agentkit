# shellcheck shell=bash
# agentkit industries
cmd_industries() {
  local name path ind d
  printf '%sThe Citadel%s\n' "$C_B" "$C_0"
  for ind in $(catalog_industries); do
    [[ $INDUSTRY_LIST == "  " || $INDUSTRY_LIST == *" ${ind,,} "* ]] || continue
    d=$(industry_description "$ind")
    printf '\n%s%s%s%s\n' "$C_B" "$ind" "$C_0" "${d:+ $C_D- ${d}$C_0}"
    while IFS=$'\t' read -r name path; do
      printf '  %-24s %s%s%s\n' "$name" "$C_D" "$(fm_unquote "$(fm_get "$path" role)")" "$C_0"
    done < <(agents_in_industry "$ind")
  done
}
