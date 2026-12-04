# shellcheck shell=bash
# agentkit docs [check] — regenerate the Citadel roster in README.md from the catalog.
# `docs check` changes nothing and fails if the README is stale (used by tests and CI).
cmd_docs() {
  local readme=$AK_HOME/README.md start='<!-- citadel:start -->' end='<!-- citadel:end -->' tmp
  if ! grep -qF "$start" "$readme" || ! grep -qF "$end" "$readme"; then die "README.md has no $start ... $end block"; fi
  tmp=$(mktemp)
  citadel_render all "" "####" >"$tmp.body"
  awk -v s="$start" -v e="$end" -v bf="$tmp.body" '
    $0 == s { print; print ""; while ((getline l < bf) > 0) print l; print ""; skip = 1; next }
    $0 == e { skip = 0 }
    !skip { print }' "$readme" >"$tmp"
  rm -f "$tmp.body"
  if [[ ${POSITIONAL[0]:-} == check ]]; then
    if cmp -s "$tmp" "$readme"; then rm -f "$tmp"; info "README roster is up to date"
    else rm -f "$tmp"; die "README roster is stale; run ./agentkit.sh docs"; fi
    return
  fi
  if cmp -s "$tmp" "$readme"; then rm -f "$tmp"; info "README roster already up to date"
  else mv "$tmp" "$readme"; info "updated README roster"; fi
}
