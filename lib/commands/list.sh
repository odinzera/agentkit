# shellcheck shell=bash
# agentkit list
cmd_list() {
  local kind name path
  for kind in $KIND_LIST; do
    printf '\n%s%s%s\n' "$C_B" "$kind" "$C_0"
    while IFS=$'\t' read -r name path; do
      selected "$name" || continue
      local tag="" tg; tg=$(fm_get "$(item_file "$kind" "$path")" targets)
      local ind; ind=$(item_industry "$kind" "$path")
      [[ -n $ind ]] && { [[ " $INDUSTRY_LIST " == *" ${ind,,} "* || $INDUSTRY_LIST == "  " ]] || continue; tag+="${C_Y}[$ind]${C_0} "; }
      is_optional "$kind" "$path" && tag+="${C_Y}[optional]${C_0} "
      [[ -n $tg ]] && tag+="${C_Y}[$(fm_unquote "$tg") only]${C_0} "
      printf '  %-24s %s%s%s%s\n' "$name" "$tag" "$C_D" "$(describe "$kind" "$path" | cut -c1-90)" "$C_0"
    done < <(items "$kind")
  done
}
