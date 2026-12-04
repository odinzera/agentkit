# shellcheck shell=bash
# Drives the target adapters: for each target and kind, hand every wanted item to its adapter.

run_targets() {
  local t kind name path src n=0
  for t in $TARGET_LIST; do
    [[ -f $AK_HOME/lib/targets/$t.sh ]] || die "unknown target '$t' (available: $(available_targets | paste -sd' '))"
    # shellcheck disable=SC1090
    source "$AK_HOME/lib/targets/$t.sh"
    ROOT=$("${t}_root")
    manifest_migrate "$ROOT"
    printf '\n%s%s%s %s(%s, %s)%s\n' "$C_B" "$t" "$C_0" "$C_D" "$AK_SCOPE" "$ROOT" "$C_0"
    for kind in $KIND_LIST; do
      [[ " ${KIND_DIRS[*]} " == *" $kind "* ]] || die "unknown kind '$kind' (use: ${KIND_DIRS[*]})"
      while IFS=$'\t' read -r name path; do
        wanted "$kind" "$name" "$path" "$t" || continue
        src=$path
        # workflows carrying {{CITADEL}} are composed per target from the installed roster
        if [[ $kind == workflows && $AK_ACTION == install ]] && grep -qF '{{CITADEL}}' "$path"; then
          src=$(compose_workflow "$path" "$t")
        fi
        "${t}_${kind%s}" "$src" "$name"; n=$((n + 1))
        [[ $src == "$path" ]] || rm -f "$src"
      done < <(items "$kind")
    done
  done
  ((n > 0)) || warn "no catalog items matched the selection"
  ((AK_DRY_RUN)) && printf '\n%s(dry run: nothing was changed)%s\n' "$C_D" "$C_0"
  return 0
}
