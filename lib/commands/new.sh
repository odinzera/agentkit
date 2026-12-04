# shellcheck shell=bash
# agentkit new <kind> <name> [industry]
cmd_new() {
  local kind=${POSITIONAL[0]:-} name=${POSITIONAL[1]:-} industry=${POSITIONAL[2]:-} dest
  [[ -n $kind && -n $name ]] || die "usage: new <skill|agent|workflow> <name> [industry]"
  [[ -z $industry || $industry =~ ^[a-z0-9][a-z0-9-]*$ ]] || die "industry must be lowercase-kebab-case"
  [[ -z $industry || $kind == agent ]] || die "only agents belong to an industry"
  [[ $name =~ ^[a-z0-9][a-z0-9-]*$ ]] || die "name must be lowercase-kebab-case"
  case $kind in
    skill) dest=$CATALOG/skills/$name/SKILL.md ;;
    agent) dest=$CATALOG/agents/${industry:+$industry/}$name.md ;;
    workflow) dest=$CATALOG/workflows/$name.md ;;
    *) die "kind must be skill, agent or workflow" ;;
  esac
  [[ -e $dest ]] && die "already exists: $dest"
  mkdir -p "$(dirname "$dest")"
  if [[ -n $industry && ! -f $(industry_file "$industry") ]]; then
    mkdir -p "$(dirname "$(industry_file "$industry")")"
    cat >"$(industry_file "$industry")" <<EOF
---
name: $industry
description: One line: what this industry covers
---
**Phases:** first → second → third.

- **First.** Which agent does what, and what it hands on.
EOF
    info "created $(industry_file "$industry") (describe the industry and its phases)"
  fi
  case $kind in
    skill) cat >"$dest" <<EOF
---
name: $name
description: <What it does, third person>. Use when <specific trigger conditions>.
---

# ${name}

## Overview
One or two sentences: what this does and why it matters.

## When to use
- <trigger>
- **Not** for <exclusion>

## Steps
1.

## Common rationalizations
| Rationalization | Reality |
|---|---|
| "<excuse for skipping a step>" | <why it's wrong> |

## Red flags
- <sign the skill is being ignored>

## Verification
- [ ] <exit criterion with evidence>
EOF
    ;;
    agent) cat >"$dest" <<EOF
---
name: $name
description: What this agent is for and when the main agent should delegate to it.
role: Short phrase for the Evil Morty roster (no pipe characters)
# Portable tool names: read, write, edit, bash, grep, glob, webfetch, websearch. Omit for all tools.
tools: read, grep, glob
# Optional per-tool model overrides:
# claude_model: sonnet
# opencode_model: anthropic/claude-sonnet-5-5
---

You are a ... Your job is to ...
EOF
    ;;
    workflow) cat >"$dest" <<EOF
---
name: $name
description: One line shown in the slash-command menu.
argument-hint: [what to pass]
---

Goal: \$ARGUMENTS

1.
2.
EOF
    ;;
  esac
  info "created $dest"
}

