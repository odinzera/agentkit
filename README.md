# citadel

One catalog of **skills**, **agents** (the Citadel's industries of specialist Ricks) and **workflows**, installed into Claude Code, OpenCode, Codex CLI and Gemini CLI (or any tool you add an adapter for) by a single shell script.

```
  DEFINE        PLAN          BUILD         VERIFY        REVIEW        SHIP
 ┌───────┐    ┌───────┐    ┌───────┐    ┌───────┐    ┌───────┐    ┌───────┐
 │ Spec  │ ─▶ │ Tasks │ ─▶ │ Code  │ ─▶ │ Tests │ ─▶ │ Diff  │ ─▶ │GO/NOGO│
 └───────┘    └───────┘    └───────┘    └───────┘    └───────┘    └───────┘
  /spec        /plan        /build    (inside /build)  /ship  (parallel review)

  …or hand the whole thing to /evil-morty <task>
```

```
./citadel.sh install -n         # dry run with citadel.conf defaults
./citadel.sh install            # install
./citadel.sh status             # what's installed where
./citadel.sh uninstall          # removes only what citadel installed
./citadel.sh configure          # pick targets/scope interactively
```

## What's in the catalog

**Workflows** (slash commands you trigger; Claude Code won't start them by itself)

| Command | Phase | What it does |
|---|---|---|
| `/spec <idea>` | define | Asks clarifying questions one at a time, writes `SPEC.md` with testable acceptance criteria |
| `/plan` | plan | Breaks the spec into small vertical tasks in `tasks/plan.md`, each with a "done when" check |
| `/build` · `/build auto` | build + verify | Next task test-first (red → green → full suite → one commit). `auto` runs every task after a single approval and stops on anything risky |
| `/ship [range]` | review + ship | Runs code-reviewer, test-runner and a test-gap analysis **in parallel**, merges them into GO / NO-GO with a rollback plan |
| `/evil-morty <task>` | all | Runs the Citadel: triage → recon → define → plan → build → verify → review → docs, delegating each phase to the right specialist |
| `/feature`, `/bugfix` | shortcuts | Lighter single-pass versions for everyday work |
| `/release-notes` | ship | Drafts user-facing notes from git history |

### The Citadel

Agents are organized into **industries**, each staffed by specialist Ricks. **Evil Morty** (`/evil-morty <task>`) rules the Citadel: he works out which industries a task touches, picks the right Ricks, briefs them and checks their work, including projects that cross industries (an album release with cover art, a lyric video and a landing page). You can also call any Rick directly: "use touchdesigner-rick on the particle patch", or `@touchdesigner-rick` in OpenCode.

<!-- citadel:start -->

#### Art

Visual art, real-time visuals, 3D, motion and brand design.

| Agent | Role |
|---|---|
| `blender-rick` | 3D modeling, materials, lighting, animation, bpy scripts |
| `brand-designer-rick` | brand identity, logos, typography, color, guidelines |
| `generative-art-rick` | algorithmic and creative-coding art (p5.js, shaders, plotters) |
| `motion-designer-rick` | motion graphics, timing, UI animation, Lottie, After Effects |
| `touchdesigner-rick` | real-time visuals, TouchDesigner networks, GLSL, installations |

#### Business

Strategy, growth marketing and data analysis.

| Agent | Role |
|---|---|
| `data-analyst-rick` | SQL and Python analysis, metrics, A/B tests, charts |
| `growth-marketer-rick` | go-to-market, funnels, experiments, launches |
| `strategist-rick` | business models, market analysis, pricing, pitch decks |

#### Coding

Web and app development, from requirements to production.

| Agent | Role |
|---|---|
| `accessibility-rick` | WCAG audit and fixes |
| `ai-rick` | LLM features: integration, prompts, tools, RAG, evals |
| `architect-rick` | architecture, technology choices, API contracts, ADRs |
| `backend-rick` | APIs, business logic, auth, jobs, integrations |
| `code-reviewer` | reviewing the diff (read-only) |
| `code-writer` | generic implementation when no specialist fits |
| `database-rick` | schema, migrations, indexes, query performance |
| `devops-rick` | CI/CD, containers, infrastructure, deployment |
| `docs-rick` | README, API docs, runbooks, changelogs |
| `explorer` | locating code and mapping an area (read-only) |
| `frontend-rick` | web UI: components, pages, state, forms, performance |
| `i18n-rick` | localization, locale formatting, RTL |
| `mobile-rick` | React Native, Flutter, native iOS and Android |
| `performance-rick` | measured speed and size work: Web Vitals, bundles, slow endpoints |
| `product-rick` | requirements, scope, user stories, acceptance criteria (writes `SPEC.md`) |
| `qa-rick` | E2E and browser tests, exploratory testing, bug repro |
| `refactor-rick` | behavior-preserving restructuring, migrations, upgrades |
| `seo-rick` | technical SEO, metadata, structured data |
| `sre-rick` | logging, metrics, alerts, SLOs, incident triage |
| `test-runner` | running the existing suite and fixing broken tests |
| `test-writer` | new unit and regression tests; analysis-only mode |
| `ui-designer-rick` | visual design, tokens, theming, component styling |
| `ux-designer-rick` | user flows, wireframes, states, UX copy, usability review |

#### Games

Game design, gameplay programming, narrative and technical art.

| Agent | Role |
|---|---|
| `game-designer-rick` | core loops, mechanics, balance, GDDs, playtest plans |
| `gameplay-programmer-rick` | Unity, Unreal, Godot, web games: gameplay code and performance |
| `narrative-designer-rick` | worldbuilding, branching dialogue, quests |
| `tech-artist-rick` | shaders, VFX, asset pipelines, art optimization |

#### Maker

Electronics, firmware and digital fabrication.

| Agent | Role |
|---|---|
| `embedded-rick` | microcontroller firmware, electronics, sensors, IoT |
| `fabrication-rick` | CAD, 3D printing, laser cutting, enclosures |

#### Music

Music production, composition, sound design, mixing and audio software.

| Agent | Role |
|---|---|
| `audio-dev-rick` | DSP, plugins, Web Audio, real-time audio code |
| `composer-rick` | melody, harmony, orchestration, notation, scoring |
| `mixing-mastering-rick` | mix problems, EQ, dynamics, loudness, mastering, audio analysis |
| `music-producer-rick` | arrangement, groove, DAW workflow, finishing a track |
| `songwriter-rick` | lyrics, hooks, song structure, topline ideas |
| `sound-designer-rick` | synth patches, sampling, FX, game and UI sound |

#### Video

Film and video: writing, cinematography and editing.

| Agent | Role |
|---|---|
| `cinematographer-rick` | shot lists, lighting plans, composition, look development |
| `screenwriter-rick` | scripts, treatments, loglines, dialogue |
| `video-editor-rick` | edit structure, pacing, audio for video, ffmpeg, delivery |

#### Writing

Copywriting, editing and content strategy.

| Agent | Role |
|---|---|
| `content-strategist-rick` | content plans, editorial calendars, distribution |
| `copywriter-rick` | landing pages, ads, emails, headlines, brand voice |
| `editor-rick` | developmental, line and copy editing, proofreading |

<!-- citadel:end -->

`pen-tester` is **on demand only**: security audit plus safe confirmation against local or authorized targets. It is outside Evil Morty's workflow; ask for it directly ("use the pen-tester on the auth module", or `@pen-tester` in OpenCode).

Install a subset with `./citadel.sh install -i music,art` (skills and workflows, including `/evil-morty`, always come along). `./citadel.sh industries` lists everything.

**Skills**: `commit-message`, `code-review-checklist`, `write-tests`, `definition-of-done`

### Orchestration rules

- **Only the main session (or a slash command) orchestrates.** Agents return reports; they never call each other. (Claude Code subagents can't start subagents anyway, which is why Evil Morty is a workflow, not an agent.)
- **Parallel only when independent.** Reviews of the same diff fan out in one turn. Red → green → verify stays sequential.
- **Direct beats orchestrated.** "Review this file" goes straight to `code-reviewer`. Use `/evil-morty` when there are several phases.

## How items map to each tool

| Catalog | Claude Code | OpenCode | Codex CLI | Gemini CLI |
|---|---|---|---|---|
| skills | `~/.claude/skills/<n>/` | `~/.config/opencode/skills/<n>/` ¹ | `~/.codex/skills/<n>/` | `~/.gemini/skills/<n>/` |
| agents | `~/.claude/agents/<n>.md` | `~/.config/opencode/agents/<n>.md` | skipped | skipped |
| workflows | `~/.claude/commands/<n>.md` | `~/.config/opencode/commands/<n>.md` | `~/.codex/prompts/<n>.md` (global only) | `~/.gemini/commands/<n>.toml` |

¹ OpenCode also reads `.claude/skills`, so when Claude is a target too, citadel skips OpenCode's copy (and removes one left by an older install) so skills aren't loaded twice.

With `--project DIR` the roots become `DIR/.claude`, `DIR/.opencode`, `DIR/.codex`, `DIR/.gemini`. `CLAUDE_CONFIG_DIR`, `XDG_CONFIG_HOME`, `CODEX_HOME` and `GEMINI_HOME` are respected.

## Writing catalog items

`./citadel.sh new skill|agent|workflow <name>` scaffolds one. `./citadel.sh validate` checks them.

**Skill**: standard `SKILL.md`, portable as-is. Only the Agent Skills spec keys are allowed at the top level (`name`, `description`, `license`, `compatibility`, `metadata`, `allowed-tools`). The description says what it does **and** "Use when …", since that line is all an agent sees before deciding to load it. Don't summarize the steps in it. Recommended body:

```
Overview · When to use (and when not) · Steps · Common rationalizations · Red flags · Verification
```

The *Common rationalizations* table (the excuse an agent uses to skip a step, and why it's wrong) and the *Red flags* list are what keep agents from quietly cutting corners.

**Agent**: lives in an industry folder, `catalog/agents/<industry>/<name>.md` (a new folder is a new industry; `./citadel.sh new agent <name> <industry>`). Names must be unique across industries because agents install flat. Portable fields, rendered per tool:

```yaml
---
name: code-reviewer
description: When the main agent should delegate to this.
role: Short phrase for Evil Morty's roster   # required unless roster: false
tools: read, grep, glob, bash     # read write edit bash grep glob webfetch websearch; omit = all
claude_model: sonnet              # optional (alias: model)
opencode_model: anthropic/claude-sonnet-5-5   # optional
opencode_mode: subagent           # optional: subagent (default) | primary | all
roster: false                     # optional: keep it out of Evil Morty's roster (on-demand agents)
---
System prompt...
```

**Workflow**: a prompt installed as a slash command. `$ARGUMENTS` is what follows the command (`{{args}}` on Gemini).

```yaml
---
name: build
description: Shown in the command menu
argument-hint: [auto]
model_invocable: true             # optional: let Claude start it by itself (default: user-only)
opencode_primary_agent: true      # optional: also an OpenCode primary agent (Tab to switch)
opencode_agent: build             # optional: which OpenCode agent runs the command
gemini_name: planning             # optional: different command name on Gemini (avoids built-ins)
---
```

**Any item:** `optional: true` (installed only via `--with name` / `WITH=`), `targets: claude,opencode` (install only there).

## Commands and options

```
list | industries | install | uninstall | status | validate | targets | configure
new <skill|agent|workflow> <name> [industry]   import <path> [agent|workflow]

-t claude,opencode,codex,gemini | all   -g global (default)   -p [DIR] project
-k skills,agents,workflows   -i industries   -o only,these   -x exclude,these   -w with,optional
-l symlink skills            -f force        -n dry run         -c config file
```

## Safety

- Installs made before the rename (`.agentkit-manifest`) are adopted automatically on the next run.

- Each target root has a `.citadel-manifest`; uninstall and reinstall only touch paths listed there.
- Files you created yourself are skipped unless you pass `--force`; then the original is moved to `<root>/.citadel-backups/<timestamp>/` first.
- `--link` symlinks skills so catalog edits go live; agents and workflows are rendered, so re-run `install` after editing them.

## Architecture

```
catalog/                      content only, no logic
  skills/<name>/SKILL.md
  agents/<industry>/<name>.md       a Rick; the folder is its industry
  industries/<industry>/INDUSTRY.md description + playbook for that industry
  workflows/<name>.md               slash commands (evil-morty is a template)
lib/
  cli.sh        flags and citadel.conf          catalog.sh   what exists on disk
  select.sh     what applies to this run         citadel.sh   industries, rosters, composed prompts
  install.sh    drives the adapters              common.sh    frontmatter + managed file placement
  commands/     one file per command
  targets/      one adapter per tool (claude, opencode, codex, gemini)
```

Layers depend downward only: commands → install/citadel → select → catalog → common, and adapters only see an item path plus helpers.

**Evil Morty is composed, not hand-written.** `catalog/workflows/evil-morty.md` is a small core prompt containing `{{CITADEL}}`. At install time, for each target, citadel replaces it with the industries that would be installed there (honoring `--industry`, `--exclude`, `--with`, optional items and per-item targets), each with its roster table and the playbook from its `INDUSTRY.md`. Install `-i music` and he only knows the music industry. On tools without subagents (Codex, Gemini) the roster is presented as roles to play. The README roster is generated from the same code (`./citadel.sh docs`), and CI fails if it is stale.

**Adding an industry:** `./citadel.sh new agent <name> <industry>` creates the folder and an `INDUSTRY.md` to fill in. No other file changes.

## Development

```
./citadel.sh validate    # catalog lint (roles, industries, names)
./citadel.sh docs check  # README roster matches the catalog
./tests/run.sh            # end-to-end tests in throwaway HOME dirs
```

CI (`.github/workflows/ci.yml`) runs shellcheck, validate, the README check and the tests on every push.

**Adding a tool:** create `lib/targets/<tool>.sh` with `<tool>_root`, `<tool>_skill`, `<tool>_agent` and `<tool>_workflow` (see `gemini.sh`). If the tool has no subagents, also define `<tool>_agents_supported() { return 1; }` so Evil Morty is composed as roles. It's then available as `-t <tool>` and in `-t all`. Helpers: `fm_get FILE KEY`, `fm_body FILE`, `split_list`, `skip_once`, `install_dir`, `install_stream`.

## Credits

The lifecycle commands, skill anatomy (rationalizations / red flags / verification), definition of done and orchestration rules are inspired by [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) (MIT). All text here is original.
