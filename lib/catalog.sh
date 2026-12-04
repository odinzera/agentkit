# shellcheck shell=bash
# The catalog: where items live on disk and what their frontmatter says.
# Items are skills (dirs with SKILL.md), agents (agents/<industry>/<name>.md) and workflows.

# items KIND -> lines of "name<TAB>path"
items() {
  local kind=$1 p name
  case $kind in
    skills) for p in "$CATALOG"/skills/*/; do
              [[ -f $p/SKILL.md ]] || continue; p=${p%/}; printf '%s\t%s\n' "$(basename "$p")" "$p"
            done ;;
    agents | workflows) for p in "$CATALOG/$kind"/*.md "$CATALOG/$kind"/*/*.md; do
              [[ -f $p ]] || continue
              name=$(fm_unquote "$(fm_get "$p" name)"); printf '%s\t%s\n' "${name:-$(basename "$p" .md)}" "$p"
            done ;;
  esac
}

# item_industry KIND PATH -> the industry an agent belongs to (its catalog sub-directory), else empty
item_industry() {
  [[ $1 == agents ]] || return 0
  local d; d=$(basename "$(dirname "$2")")
  [[ $d == agents ]] || echo "$d"
}

item_file() { if [[ $1 == skills ]]; then echo "$2/SKILL.md"; else echo "$2"; fi; }
is_optional() { [[ $(fm_unquote "$(fm_get "$(item_file "$1" "$2")" optional)") == true ]]; }

describe() { # describe KIND PATH
  fm_unquote "$(fm_get "$(item_file "$1" "$2")" description)"
}

# --- industries ------------------------------------------------------------
# An industry is a folder under agents/; its INDUSTRY.md (frontmatter + playbook)
# lives at industries/<name>/INDUSTRY.md and is what Evil Morty reads for that field.
industry_file() { echo "$CATALOG/industries/$1/INDUSTRY.md"; }

# catalog_industries -> industry names, one per line, sorted
catalog_industries() {
  local d; for d in "$CATALOG"/agents/*/; do [[ -d $d ]] && basename "$d"; done | sort
}

# agents_in_industry NAME -> lines of "name<TAB>path"
agents_in_industry() {
  local n p; while IFS=$'\t' read -r n p; do
    [[ $(item_industry agents "$p") == "$1" ]] && printf '%s\t%s\n' "$n" "$p"
  done < <(items agents)
  return 0
}

industry_description() { fm_unquote "$(fm_get "$(industry_file "$1")" description)"; }
