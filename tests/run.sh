#!/usr/bin/env bash
# End-to-end tests for citadel: every run uses a throwaway HOME, never the real one.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
AK=./citadel.sh
pass=0 fail=0

sandbox() {
  SB=$(mktemp -d); export HOME=$SB XDG_CONFIG_HOME=$SB/.config
  unset CLAUDE_CONFIG_DIR CODEX_HOME GEMINI_HOME
}
ok()   { pass=$((pass + 1)); printf '  ok   %s\n' "$1"; }
bad()  { fail=$((fail + 1)); printf '  FAIL %s\n' "$1"; }
check() { local name=$1; shift; if "$@" >/dev/null 2>&1; then ok "$name"; else bad "$name"; fi; }
has()  { grep -q -- "$2" "$1"; }
q()    { "$AK" "$@" -c /dev/null >/dev/null 2>&1; }   # -c /dev/null: ignore the repo's citadel.conf
# pen-tester is on-demand only: no workflow may list it as a step or a team member
# shellcheck disable=SC2016  # backticks are literal markdown, not command substitution
no_pentester_delegation() { ! grep -qE '^[[:space:]]*[0-9]+\. \*\*pen-tester|^\| `pen-tester`' "$1"/*.md; }

# every agent that opts into the roster must appear in the composed Evil Morty prompt $1
roster_complete() {
  local f n rc=0
  for f in catalog/agents/*/*.md; do
    grep -q '^roster: false' "$f" && continue
    n=$(basename "$f" .md)
    grep -qF "\`$n\`" "$1" || { echo "missing from roster: $n"; rc=1; }
  done
  return $rc
}

echo "catalog"
check "validate passes" "$AK" validate

echo "install (claude)"
sandbox
q install -t claude
check "skill copied"            test -f "$HOME/.claude/skills/write-tests/SKILL.md"
check "agent rendered"          has "$HOME/.claude/agents/explorer.md" "^tools: Read, Grep, Glob$"
check "agent model mapped"      has "$HOME/.claude/agents/explorer.md" "^model: haiku$"
check "workflow is a command"   test -f "$HOME/.claude/commands/evil-morty.md"
check "commands are user-only"  has "$HOME/.claude/commands/build.md" "^disable-model-invocation: true$"
check "pen-tester installed"    test -f "$HOME/.claude/agents/pen-tester.md"
check "no workflow delegates to pen-tester" no_pentester_delegation catalog/workflows
check "manifest written"        test -s "$HOME/.claude/.citadel-manifest"
check "reinstall is idempotent" q install -t claude

echo "conflicts"
sandbox
mkdir -p "$HOME/.claude/skills/write-tests"; echo mine >"$HOME/.claude/skills/write-tests/SKILL.md"
q install -t claude -k skills
check "unmanaged file kept"     has "$HOME/.claude/skills/write-tests/SKILL.md" "^mine$"
q install -t claude -k skills -o write-tests -f
check "--force backs up"        bash -c "grep -rqx mine '$HOME/.claude/.citadel-backups'"
check "--force replaces"        has "$HOME/.claude/skills/write-tests/SKILL.md" "^name: write-tests"

echo "uninstall"
sandbox
q install -t all
q uninstall -t all
check "removes every file"      bash -c "[ -z \"\$(find '$HOME' -type f)\" ]"

echo "opencode"
sandbox
q install -t opencode
check "subagent mode"           has "$XDG_CONFIG_HOME/opencode/agents/code-reviewer.md" "^mode: subagent$"
check "read-only tools off"     has "$XDG_CONFIG_HOME/opencode/agents/code-reviewer.md" "^  write: false$"
check "evil-morty primary agent"    has "$XDG_CONFIG_HOME/opencode/agents/evil-morty.md" "^mode: primary$"
check "skills when alone"       test -d "$XDG_CONFIG_HOME/opencode/skills/write-tests"
q install -t claude,opencode
check "no duplicate skills with claude" bash -c "[ ! -e '$XDG_CONFIG_HOME/opencode/skills/write-tests' ]"

echo "gemini / codex"
sandbox
q install -t gemini,codex
check "gemini toml command"     has "$HOME/.gemini/commands/spec.toml" "^prompt = '''$"
check "gemini args placeholder" has "$HOME/.gemini/commands/spec.toml" "{{args}}"
check "gemini renames /plan"    test -f "$HOME/.gemini/commands/planning.toml"
check "gemini skills"           test -f "$HOME/.gemini/skills/definition-of-done/SKILL.md"
check "codex prompts"           test -f "$HOME/.codex/prompts/build.md"
check "codex skips agents"      bash -c "[ ! -e '$HOME/.codex/agents' ]"

echo "industries"
sandbox
q install -t claude
check "nested agents install flat"       test -f "$HOME/.claude/agents/touchdesigner-rick.md"
check "industries command lists music"   bash -c "$AK industries -c /dev/null | grep -q '^music'"
sandbox
q install -t claude -i music
check "--industry installs that industry" test -f "$HOME/.claude/agents/composer-rick.md"
check "--industry skips the others"       bash -c "[ ! -e '$HOME/.claude/agents/frontend-rick.md' ]"
check "--industry keeps workflows"        test -f "$HOME/.claude/commands/evil-morty.md"
check "duplicate names across industries fail validate" bash -c "
  d=\$(mktemp -d); cp -R catalog/. \$d; mkdir -p \$d/agents/art
  cp \$d/agents/music/composer-rick.md \$d/agents/art/composer-rick.md
  ! CITADEL_CATALOG=\$d $AK validate"


echo "evil-morty composition"
sandbox
q install -t claude
EM=$HOME/.claude/commands/evil-morty.md
check "placeholder is replaced"           bash -c "! grep -q '{{CITADEL}}' '$EM'"
check "roster lists every rostered agent" roster_complete "$EM"
check "opted-out agent is not on the roster" bash -c "! grep -qF '| \`pen-tester\` |' '$EM'"
check "industry playbook is included"     has "$EM" "Phases:"
sandbox
q install -t claude -i music
check "--industry narrows the roster"     bash -c "grep -qF '| \`composer-rick\` |' '$HOME/.claude/commands/evil-morty.md' && ! grep -qF '| \`frontend-rick\` |' '$HOME/.claude/commands/evil-morty.md'"
sandbox
q install -t claude -x composer-rick
check "--exclude removes it from the roster" bash -c "! grep -qF '| \`composer-rick\` |' '$HOME/.claude/commands/evil-morty.md'"
sandbox
q install -t claude -o evil-morty
check "--only evil-morty keeps the full roster" has "$HOME/.claude/commands/evil-morty.md" "composer-rick"
sandbox
q install -t gemini,opencode
check "no-subagent tools get roles"       has "$HOME/.gemini/commands/evil-morty.toml" "no subagents"
check "opencode primary agent is composed" has "$XDG_CONFIG_HOME/opencode/agents/evil-morty.md" "composer-rick"
check "source file keeps its placeholder" has catalog/workflows/evil-morty.md "{{CITADEL}}"

echo "catalog integrity"
check "README roster is current"          "$AK" docs check -c /dev/null
check "agent without a role fails validate" bash -c "
  d=\$(mktemp -d); cp -R catalog/. \$d; sed -i '/^role:/d' \$d/agents/music/composer-rick.md
  ! CITADEL_CATALOG=\$d $AK validate"
check "industry without INDUSTRY.md fails validate" bash -c "
  d=\$(mktemp -d); cp -R catalog/. \$d; rm \$d/industries/music/INDUSTRY.md
  ! CITADEL_CATALOG=\$d $AK validate"
check "new agent scaffolds its industry"  bash -c "
  d=\$(mktemp -d); cp -R catalog/. \$d
  CITADEL_CATALOG=\$d $AK new agent chef-rick kitchen && test -f \$d/industries/kitchen/INDUSTRY.md && grep -q '^role:' \$d/agents/kitchen/chef-rick.md"

echo "rename migration"
sandbox
q install -t claude -o explorer
mv "$HOME/.claude/.citadel-manifest" "$HOME/.claude/.agentkit-manifest"
q install -t claude -o explorer
check "old manifest is adopted"        bash -c "[ -f '$HOME/.claude/.citadel-manifest' ] && [ ! -e '$HOME/.claude/.agentkit-manifest' ]"
q uninstall -t claude
check "uninstall still owns old installs" bash -c "[ ! -e '$HOME/.claude/agents/explorer.md' ]"

echo "selection"
sandbox
q install -t claude -o explorer
check "--only installs one"     bash -c "[ \$(wc -l <'$HOME/.claude/.citadel-manifest') -eq 1 ]"
check "dry run writes nothing"  bash -c "sb=\$(mktemp -d); HOME=\$sb $AK install -t claude -n -c /dev/null >/dev/null; [ -z \"\$(ls -A \$sb)\" ]"

echo
echo "$pass passed, $fail failed"
((fail == 0))
