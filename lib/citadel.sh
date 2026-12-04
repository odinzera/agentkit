# shellcheck shell=bash
# The Citadel view of the catalog: industries, their rosters and playbooks.
# Evil Morty's prompt and the README roster are both generated from here, so
# neither can drift from what is actually in catalog/agents/.

# citadel_roster INDUSTRY MODE TARGET -> markdown table rows for the agents to list.
#   MODE all:       every agent that opts into the roster (README)
#   MODE installed: the agents this run would install for TARGET (Evil Morty), which honors
#                   --industry, --exclude, --with, optional and per-item targets
citadel_roster() {
  local ind=$1 mode=$2 target=${3:-} name path
  while IFS=$'\t' read -r name path; do
    [[ $(fm_unquote "$(fm_get "$path" roster)") == false ]] && continue
    # --only picks what to write, not what exists, so it must not empty the roster
    if [[ $mode == installed ]]; then ONLY_LIST="  " wanted agents "$name" "$path" "$target" || continue; fi
    # shellcheck disable=SC2016  # backticks are literal markdown
    printf '| `%s` | %s |\n' "$name" "$(fm_unquote "$(fm_get "$path" role)")"
  done < <(agents_in_industry "$ind")
}

# citadel_render MODE TARGET HEADING_LEVEL -> industry sections (description, roster, and
# for MODE installed also the industry's playbook)
citadel_render() {
  local mode=$1 target=${2:-} h=${3:-###} ind rows first=1
  for ind in $(catalog_industries); do
    rows=$(citadel_roster "$ind" "$mode" "$target")
    [[ -n $rows ]] || continue
    ((first)) || echo; first=0
    printf '%s %s\n\n' "$h" "${ind^}"
    local d; d=$(industry_description "$ind"); [[ -n $d ]] && printf '%s.\n\n' "${d%.}"
    printf '| Agent | Role |\n|---|---|\n%s\n' "$rows"
    if [[ $mode == installed && -f $(industry_file "$ind") ]]; then
      printf '\n'; fm_body "$(industry_file "$ind")"
    fi
  done
}

# compose_workflow FILE TARGET -> path of a temp copy of FILE with {{CITADEL}} replaced by the
# installed roster and playbooks. The caller removes the file.
compose_workflow() {
  local f=$1 t=$2 out cf; out=$(mktemp); cf=$(mktemp)
  {
    if declare -F "${t}_agents_supported" >/dev/null && ! "${t}_agents_supported"; then
      echo "_This tool has no subagents. Treat each agent below as a role: do that phase yourself, in that role's voice and discipline, one at a time._"
      echo
    fi
    citadel_render installed "$t" "###"
  } >"$cf"
  awk -v cf="$cf" '/\{\{CITADEL\}\}/ { while ((getline l < cf) > 0) print l; close(cf); next } { print }' "$f" >"$out"
  rm -f "$cf"
  printf '%s\n' "$out"
}
