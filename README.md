# Claude Code Task-Driven Harness — Template

A reusable Claude Code harness for building software with a **PRD → tasks →
implementation** workflow. Drop a filled-in PRD into `ai-docs/PRD.md`, run
`/create-tasks` to generate a sequenced task list, then run `/dev` to
implement tasks one branch at a time — each with an automatic design-system
audit and quality-checklist verification.

This folder is a **template**: copy it into a new project, fill in a few
placeholders, and start building.

---

## What's inside

```
README.md                   # this file
CLAUDE.md                    # project instructions the agents always read
.gitignore                   # sensible defaults for a fresh repo

ai-docs/
├── PRD.md                   # ← YOU fill this in (skeleton with {{placeholders}})
├── lessons.md               # running log of lessons (grown by /learning)
├── tools.yaml               # catalog of tools the agents may use
├── todos/                   # task-master.md lands here after /create-tasks
│   └── .gitkeep
└── actual-todo/             # the task currently in flight lives here
    └── .gitkeep

.claude/
├── agents/                  # 6 subagents that power the workflow
├── commands/                # 5 slash commands (/create-tasks, /dev, …)
├── hooks/                   # block-npm-npx.sh (PreToolUse — optional, pnpm)
├── skills/                  # bundled Skills (stack-specific — trim to taste)
└── settings.json            # agent-teams env var + hook wiring
```

---

## Quick start

1. **Copy the template.** Copy the contents of `template-claude-harness/`
   into your new project's root.

2. **Initialise git.** The workflow is branch-based — `/dev` aborts outside a
   git repo.

   ```bash
   git init
   git add -A && git commit -m "chore: bootstrap claude harness"
   ```

3. **Write the PRD.** Edit `ai-docs/PRD.md` and replace **every**
   `{{placeholder}}`. `/create-tasks` refuses to run while any placeholder
   remains — that is the gate that says "the PRD is still a draft".

4. **Curate the skills & tools catalog.** This is the first decision to
   make: which Skills and MCP servers your project actually needs. The
   harness ships with a set of bundled Skills in `.claude/skills/` (Convex,
   Clerk, Stripe, Cloudflare, Hono, Astro, Resend, shadcn, …) carried over
   from the source project.

   - **Delete** the `.claude/skills/` folders you won't use, and **add** any
     Skills your stack requires. Register any MCP servers you need in
     `.mcp.json`.
   - Then ask Claude to **refresh `ai-docs/tools.yaml`** so it catalogs
     every Skill and MCP server currently installed — e.g. *"Update
     `ai-docs/tools.yaml` to match the skills in `.claude/skills/` and the
     MCP servers in `.mcp.json`."*

   `ai-docs/tools.yaml` is the single source of truth that `task-sequencer`
   reads when preparing each task — it can only select a tool the catalog
   knows about, so keeping it in sync with what's actually installed is what
   lets the harness pick the right tool for the job.

5. **Configure the harness for your stack** (one-time — see
   [Make it yours](#make-it-yours) below). At minimum, fill the
   "Project-specific notes" in `CLAUDE.md` and the `## Project configuration`
   block in `.claude/agents/quality-checklist-verifier.md`.

6. **(Optional) Create the design system.** Run `/design create` to generate
   `DESIGN.md` at the repo root. If you skip this, the design audit only
   warns — it never blocks.

7. **Generate the task list.**

   ```
   /create-tasks
   ```

   This reads the PRD, inspects the codebase, and writes
   `ai-docs/todos/task-master.md` — sequential tasks with explicit
   dependencies.

8. **Commit before implementing.** `/dev` requires a clean working tree.
   `task-master.md` counts as a task file, so commit it (and your PRD edits)
   first:

   ```bash
   git add -A && git commit -m "chore: generate task list"
   ```

9. **Implement tasks.**

   ```
   /dev            # next pending task
   /dev --task 5   # a specific task
   /dev "fix the login button"   # an off-roadmap ad-hoc task
   ```

   Each `/dev` run claims a `task/<NN>-<slug>` branch, prepares a detailed
   task file, implements it, runs the design + quality audits, and offers to
   open a PR.

---

## Commands

| Command | What it does |
|---|---|
| `/create-tasks` | Reads `ai-docs/PRD.md` and generates `ai-docs/todos/task-master.md`. |
| `/dev [description \| --task <selector>] [--test] [--worktree] [--no-branch] [--list] [--dry-run] [--quick] [--ship]` | Selects, prepares, implements, and audits a task on its own branch. |
| `/design [create\|lint\|check\|export\|spec]` | Manages `DESIGN.md` (Google Labs alpha spec). |
| `/learning [description]` | Records a lesson in `ai-docs/lessons.md`. |
| `/manual-verify [request]` | Runs a free-form verification you describe and reports what needs human action. |

See `CLAUDE.md` for the full `/dev` flag reference and the multi-tab /
worktree workflow.

## Agents

All in `.claude/agents/` — invoked automatically by the commands, never by
hand:

- **task-master-generator** — turns the PRD into `task-master.md`.
- **task-sequencer** — claims a branch and prepares the next PRD task file.
- **ad-hoc-task-creator** — same, for free-form off-roadmap tasks.
- **design-system-curator** — authors/updates `DESIGN.md`.
- **design-system-checker** — audits frontend changes against `DESIGN.md` (auto in `/dev`).
- **quality-checklist-verifier** — verifies each task's quality checklist against the diff (auto in `/dev`).

---

## Make it yours

The harness itself (agents, commands, the workflow) is stack-agnostic. A few
spots carry the source project's assumptions — review these once when you
adopt the template:

| File | What to do |
|---|---|
| `ai-docs/PRD.md` | Fill in every `{{placeholder}}` (or replace the file with your own PRD). |
| `CLAUDE.md` → "Project-specific notes" | Describe your stack, backend, package manager, and conventions. |
| `.claude/agents/quality-checklist-verifier.md` → `## Project configuration` | Fill the YAML block so the quality checks match your stack. If left blank, the agent auto-detects conservatively. |
| `ai-docs/tools.yaml` | Add rows for your project's scripts / MCP servers / CLIs; trim the bundled skill rows to match what you keep. Fastest way: ask Claude to regenerate it from `.claude/skills/` and `.mcp.json` (see Quick start step 4). |
| `.claude/skills/` | The bundled Skills (Convex, Clerk, Stripe, Cloudflare, Hono, Astro, Resend, shadcn, …) came from the source project. **Delete the folders you don't need** and trim `tools.yaml` to match. |
| `.claude/hooks/block-npm-npx.sh` | This PreToolUse hook **assumes pnpm** — it rewrites `npm`/`npx` calls. If your project uses npm / yarn / bun, **delete this file** and the `hooks` block in `.claude/settings.json`. |

---

## Requirements

- **git** — required; the whole `/dev` workflow is branch-based.
- **Node.js** — only for `/design *`, which downloads `@google/design.md` on demand.
- **Playwright MCP** — only for `/dev --test`. Register it in `.mcp.json` or `.claude/settings.json` first.
- **Agent Teams** — `.claude/settings.json` sets `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1` so the planning agents can spawn parallel research sub-agents.

## How the branch claim works

`/dev` always isolates a task on its own `task/<NN>-<slug>` branch. The branch
**is** the claim: any session that sees an existing `task/<NN>-*` branch
(local or remote) skips that task. That is what makes multiple tabs / worktrees
safe to run in parallel. Full details — including `--worktree` — are in
`CLAUDE.md` under "Multi-tab workflow".

## Notes

- The agents match the **language of your PRD**. Write the PRD in Portuguese
  and the whole project is generated in Portuguese; English is the default.
- `actual-todo/` should be empty (just `.gitkeep`) between tasks — each `/dev`
  archives its own task file into `todos/` on the final commit.
- `lessons.md` is a single shared file; grow it with `/learning` after any
  avoidable mistake so the project keeps a living guide of what not to repeat.
