#!/usr/bin/env bash
# agentkit — one catalog of skills, agents and workflows, installed into
# Claude Code, OpenCode, Codex, Gemini (or any target you add under lib/targets/).
#
# Layout: lib/cli.sh (flags, config) · lib/catalog.sh (what exists) · lib/select.sh
# (what applies) · lib/citadel.sh (industries, rosters, composed prompts) · lib/install.sh
# (drive the targets) · lib/commands/*.sh (one file per command) · lib/targets/*.sh
# (one adapter per tool) · lib/common.sh (helpers).
# shellcheck disable=SC2034  # CATALOG and KIND_DIRS are read by the sourced modules
set -euo pipefail

AK_HOME=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
CATALOG=${AGENTKIT_CATALOG:-$AK_HOME/catalog}
KIND_DIRS=(skills agents workflows)

for _m in common cli catalog select citadel install commands/list commands/industries commands/validate \
  commands/new commands/import commands/configure commands/docs; do
  # shellcheck disable=SC1090
  source "$AK_HOME/lib/$_m.sh"
done

CMD=${1:-help}; [[ $# -gt 0 ]] && shift
ak_parse_args "$@"

case $CMD in
  list) cmd_list ;;
  industries) cmd_industries ;;
  install) AK_ACTION=install run_targets ;;
  uninstall) AK_ACTION=uninstall run_targets ;;
  status) AK_ACTION=status run_targets ;;
  validate) cmd_validate ;;
  new) cmd_new ;;
  import) cmd_import ;;
  configure) cmd_configure ;;
  docs) cmd_docs ;;
  targets) available_targets ;;
  help | -h | --help) usage ;;
  *) die "unknown command: $CMD (see --help)" ;;
esac
