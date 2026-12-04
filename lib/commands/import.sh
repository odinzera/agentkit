# shellcheck shell=bash
# agentkit import <path> [agent|workflow]
cmd_import() {
  local src=${POSITIONAL[0]:-} name dest kind=""
  [[ -n $src && -e $src ]] || die "usage: import <skill-dir | agent.md | command.md>"
  src=$(cd "$(dirname "$src")" && pwd)/$(basename "$src")
  if [[ -d $src ]]; then
    [[ -f $src/SKILL.md ]] || die "$src has no SKILL.md"
    name=$(basename "$src"); dest=$CATALOG/skills/$name
    [[ -e $dest ]] && die "already in catalog: $dest"
    cp -R "$src" "$dest"; info "imported skill $name"; return
  fi
  # A .md file: agents live in an agents/ dir or declare tools; otherwise treat as workflow.
  case ${POSITIONAL[1]:-} in
    agent | workflow) kind=${POSITIONAL[1]} ;;
    "") if [[ $src == */agents/* || $src == */agent/* || -n $(fm_get "$src" tools) ]]; then kind=agent; else kind=workflow; fi ;;
    *) die "kind must be agent or workflow" ;;
  esac
  name=$(basename "$src" .md); dest=$CATALOG/${kind}s/$name.md
  [[ -e $dest ]] && die "already in catalog: $dest"
  {
    echo "---"
    echo "name: $name"
    echo "description: $(fm_get "$src" description)"
    local key v
    for key in tools model argument-hint; do
      v=$(fm_get "$src" "$key")
      [[ -n $v && $key == model ]] && key=claude_model
      [[ -n $v && $key == tools && $v == *"{"* ]] && v=""   # skip non-portable tool maps
      [[ -n $v ]] && echo "$key: ${v,,}"
    done
    echo "---"
    fm_body "$src"
  } >"$dest"
  info "imported $kind $name -> $dest (review the frontmatter)"
}

