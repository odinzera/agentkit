# shellcheck shell=bash
# shellcheck disable=SC2034  # settings are shared with the sourced modules
# Command line and configuration: usage text, target discovery, and parsing of
# flags + agentkit.conf into the global settings the other modules read.

usage() {
  cat <<EOF
${C_B}agentkit${C_0} — manage skills, agents and workflows for AI coding tools

${C_B}Usage:${C_0} ./agentkit.sh <command> [options]

${C_B}Commands:${C_0}
  list                     Show everything in the catalog
  industries               Show the Citadel's industries and the Ricks in each
  docs [check]             Regenerate (or verify) the README roster from the catalog
  install                  Install catalog items into the configured targets
  uninstall                Remove items agentkit installed (never touches other files)
  status                   Show what is installed where
  configure                Interactively write agentkit.conf
  new <kind> <name> [industry]   Scaffold a new skill | agent | workflow (agents can join an industry)
  import <path>            Copy an existing skill dir / agent .md / command .md into the catalog
  validate                 Check catalog items for required fields
  targets                  List available targets

${C_B}Options:${C_0}
  -t, --target LIST        Targets, comma-separated: $(available_targets | paste -sd, -) or all
  -g, --global             Install to user-level config dirs (default)
  -p, --project [DIR]      Install into a project (default: current dir)
  -k, --kinds LIST         Limit to: skills,agents,workflows
  -i, --industry LIST      Only agents from these industries (skills and workflows are unaffected)
  -o, --only LIST          Only these item names (comma-separated)
  -x, --exclude LIST       Skip these item names
  -w, --with LIST          Also install these optional items
  -l, --link               Symlink skills instead of copying (edits in the catalog go live)
  -f, --force              Replace files not managed by agentkit (originals are backed up)
  -n, --dry-run            Show what would happen
  -c, --config FILE        Config file (default: $AK_HOME/agentkit.conf)
  -h, --help               Show this help

${C_B}Examples:${C_0}
  ./agentkit.sh install                            # use agentkit.conf defaults
  ./agentkit.sh install -t claude,opencode -n      # preview for two tools
  ./agentkit.sh install -p ~/code/app -k skills    # only skills, into one project
  ./agentkit.sh install -o code-reviewer,feature   # just two items
  ./agentkit.sh install -i music,art               # only the music and art industries
  ./agentkit.sh install -w my-optional-item        # everything + an item marked optional: true
  ./agentkit.sh uninstall -t all
EOF
}

available_targets() { local f; for f in "$AK_HOME"/lib/targets/*.sh; do basename "$f" .sh; done; }

# Defaults, overridden by agentkit.conf, then by flags.
CONFIG_FILE=$AK_HOME/agentkit.conf
TARGETS="claude" SCOPE="global" PROJECT_DIR="" KINDS="skills agents workflows"
ONLY="" EXCLUDE="" WITH="" LINK_SKILLS=0 INDUSTRY=""
POSITIONAL=()

ak_parse_args() {
  # pick up --config before loading, so flags still override the file
  local args=("$@") i
  for ((i = 0; i < ${#args[@]}; i++)); do
    [[ ${args[i]} == -c || ${args[i]} == --config ]] && CONFIG_FILE=${args[i + 1]:-}
  done
  # shellcheck disable=SC1090
  [[ -f $CONFIG_FILE ]] && source "$CONFIG_FILE"

  while [[ $# -gt 0 ]]; do
    case $1 in
      -t | --target) TARGETS=$2; shift ;;
      -g | --global) SCOPE=global ;;
      -p | --project)
        SCOPE=project
        if [[ ${2:-} && $2 != -* ]]; then PROJECT_DIR=$2; shift; else PROJECT_DIR=$PWD; fi ;;
      -k | --kinds) KINDS=$2; shift ;;
      -i | --industry) INDUSTRY=$2; shift ;;
      -o | --only) ONLY=$2; shift ;;
      -x | --exclude) EXCLUDE=$2; shift ;;
      -w | --with) WITH=$2; shift ;;
      -l | --link) LINK_SKILLS=1 ;;
      -f | --force) AK_FORCE=1 ;;
      -n | --dry-run) AK_DRY_RUN=1 ;;
      -c | --config) shift ;;
      -h | --help) usage; exit 0 ;;
      -*) die "unknown option: $1 (see --help)" ;;
      *) POSITIONAL+=("$1") ;;
    esac
    shift
  done

  AK_SCOPE=$SCOPE
  AK_LINK=$LINK_SKILLS
  # shellcheck disable=SC2034  # read by the sourced lib/targets/*.sh adapters
  AK_PROJECT=$(cd "${PROJECT_DIR:-$PWD}" 2>/dev/null && pwd) || die "project dir not found: $PROJECT_DIR"
  [[ $TARGETS == all ]] && TARGETS=$(available_targets | paste -sd' ')
  TARGET_LIST=$(split_list "$TARGETS")
  KIND_LIST=$(split_list "$KINDS")
  INDUSTRY_LIST=" $(split_list "${INDUSTRY,,}" | tr '\n' ' ') "
  ONLY_LIST=" $(split_list "$ONLY" | tr '\n' ' ') "
  EXCLUDE_LIST=" $(split_list "$EXCLUDE" | tr '\n' ' ') "
  WITH_LIST=" $(split_list "$WITH" | tr '\n' ' ') "
}
