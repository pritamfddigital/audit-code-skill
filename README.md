# audit-code

A brutal, evidence-driven code-audit skill for AI coding agents (**Claude Code**, **Codex CLI**, and any other agent that supports the `SKILL.md` format — Cursor, OpenClaw, etc.).

It audits **any target**:

- a **GitHub PR** (URL or number) — full audit: every changed line, every commit, every review thread, CI attribution, plus **validation of every reviewer comment as legit or bullshit** and a fairness/behavior analysis of the review itself
- the **current branch** vs main
- the **uncommitted / staged working diff**
- a **commit or commit range**
- **specific files, directories, or features**

Output is a structured report (executive verdict → severity summary → findings with concrete failure scenarios → comment-by-comment analysis → missing reviewer findings → fairness verdict → author scorecard → response strategy with paste-ready professional replies).

Core rules baked in: no invented issues, no deference to the reviewer **or** the author, every conclusion cites evidence (file:line, command output, or primary-source docs), platform claims get verified against current vendor docs — never from memory, and "unverifiable without X" is a valid verdict.

## Install

### macOS / Linux (also Git Bash & WSL on Windows)

```bash
curl -fsSL https://raw.githubusercontent.com/pritamfddigital/audit-code-skill/main/install.sh | bash
```

### Windows (PowerShell)

```powershell
irm https://raw.githubusercontent.com/pritamfddigital/audit-code-skill/main/install.ps1 | iex
```

The installer auto-detects which agents you have (`~/.claude`, `~/.codex`, `~/.agents`) and installs the skill for each. To target explicitly:

```bash
./install.sh --claude      # Claude Code only
./install.sh --codex       # Codex CLI only
./install.sh --all         # every supported location
```

```powershell
.\install.ps1 -Claude
.\install.ps1 -Codex
.\install.ps1 -All
```

### Manual install (any OS)

Copy `skills/audit-code/` into your agent's skills directory:

| Agent | Location |
|---|---|
| Claude Code (personal) | `~/.claude/skills/audit-code/` |
| Claude Code (per-repo, shared via git) | `<repo>/.claude/skills/audit-code/` |
| Codex CLI (personal) | `~/.codex/skills/audit-code/` |
| Codex CLI (per-repo) | `<repo>/.codex/skills/audit-code/` |
| Generic agents | `~/.agents/skills/audit-code/` |

## Use

| Agent | Invocation |
|---|---|
| Claude Code | `/audit-code <PR link>` — or just ask: "audit this PR", "review my current branch" |
| Codex CLI | `$audit-code <PR link>` — or it auto-activates on matching asks |

Examples:

```
/audit-code https://github.com/org/repo/pull/123
/audit-code review the current branch against main
/audit-code review my uncommitted changes, security only
/audit-code just validate the reviewer comments on PR 456
```

Requirements for PR targets: authenticated GitHub CLI (`gh auth login`) and a local clone. Local-target audits (branch/diff/files) need only the clone.

## What's in the skill

```
skills/audit-code/
├── SKILL.md              # the workflow: target resolution, 5 audit phases, operating rules
├── checklists.md         # per-dimension checklists (correctness, security, concurrency,
│                         #   data/migrations, API contracts, FE states, perf/memory,
│                         #   observability, tests, deps, scope)
└── report-template.md    # the report format, incl. the local-target subset
```

## License

MIT
