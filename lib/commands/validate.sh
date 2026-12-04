# shellcheck shell=bash
# agentkit validate
cmd_validate() {
  local kind name path f errs=0 seen="" warns=() agent_names=" "
  for kind in "${KIND_DIRS[@]}"; do
    while IFS=$'\t' read -r name path; do
      f=$path; [[ $kind == skills ]] && f=$path/SKILL.md
      local problems=()
      [[ $(head -1 "$f") == --- ]] || problems+=("missing frontmatter")
      [[ -n $(fm_get "$f" description) ]] || problems+=("missing description")
      [[ $name =~ ^[a-z0-9][a-z0-9-]*$ ]] || problems+=("name must be lowercase-kebab-case")
      local desc; desc=$(fm_unquote "$(fm_get "$f" description)")
      ((${#desc} <= 1024)) || problems+=("description over 1024 chars")
      if [[ $kind == skills ]]; then
        [[ $(fm_unquote "$(fm_get "$f" name)") == "$name" ]] || problems+=("frontmatter name must equal directory name")
        # Agent Skills spec: only these top-level keys are portable across tools
        local key; while read -r key; do
          [[ " name description license compatibility metadata allowed-tools " == *" $key "* ]] \
            || problems+=("non-portable top-level key '$key' (move it under metadata)")
        done < <(awk 'NR==1{next} /^---[[:space:]]*$/{exit} /^[A-Za-z_-]+:/{sub(/:.*/,""); print}' "$f")
        [[ ${desc,,} == *"use when"* ]] || warns+=("skills/$name: description has no 'Use when …' trigger; agents may never load it")
      fi
      if ((${#problems[@]})); then
        errs=$((errs + 1)); warn "$kind/$name: $(IFS=';'; echo "${problems[*]}")"
      fi
      # agents install flat, so two industries can't both own a name
      if [[ $kind == agents ]]; then
        if [[ $(fm_unquote "$(fm_get "$f" roster)") != false ]]; then
          local role; role=$(fm_unquote "$(fm_get "$f" role)")
          if [[ -z $role ]]; then errs=$((errs + 1)); warn "agents/$name: missing 'role:' (the short line in Evil Morty's roster; or set roster: false)"
          elif [[ $role == *"|"* ]]; then errs=$((errs + 1)); warn "agents/$name: role must not contain '|'"; fi
        fi
        [[ $agent_names == *" $name "* ]] && { errs=$((errs + 1)); warn "agents/$name: name used twice across industries"; }
        agent_names+="$name "
      fi
      # skills and workflows share the slash-command namespace in Claude Code
      [[ $kind != agents ]] && { [[ " $seen " == *" $name "* ]] && { errs=$((errs + 1)); warn "'$name' is both a skill and a workflow; they collide as /$name"; }; seen+=" $name"; }
    done < <(items "$kind")
  done
  # every industry with agents needs an INDUSTRY.md whose name matches its folder
  local ind inf
  for ind in $(catalog_industries); do
    inf=$(industry_file "$ind")
    if [[ ! -f $inf ]]; then errs=$((errs + 1)); warn "industries/$ind: missing INDUSTRY.md (description and playbook for $ind)"; continue; fi
    [[ $(fm_unquote "$(fm_get "$inf" name)") == "$ind" ]] || { errs=$((errs + 1)); warn "industries/$ind: frontmatter name must equal the folder name"; }
    [[ -n $(fm_get "$inf" description) ]] || { errs=$((errs + 1)); warn "industries/$ind: missing description"; }
  done
  for ind in "$CATALOG"/industries/*/; do
    [[ -d $ind ]] || continue; ind=$(basename "$ind")
    [[ -d $CATALOG/agents/$ind ]] || warns+=("industries/$ind: no agents in this industry")
  done
  local w; for w in "${warns[@]}"; do warn "$w"; done
  if ((errs > 0)); then die "$errs problem(s) found"; fi
  info "catalog OK${warns[*]:+ (with ${#warns[@]} warning(s))}"
}

