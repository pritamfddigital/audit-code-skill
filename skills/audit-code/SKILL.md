---
name: audit-code
description: Brutal, evidence-driven code audit of any target — a GitHub PR, the current branch vs main, the uncommitted working diff, a commit range, or specific files. For PRs, additionally validates every review comment as legit or bullshit and detects unfair/manipulative review behavior. Use when the user asks to audit/review a PR, branch, diff, commit, or file set.
---

# Code Audit

Full technical audit of a change-set: the code, and — when the target is a PR — the review comments, the reviewer's behavior, and the author's performance. Output is a structured report (see `report-template.md`) plus, for PRs, a professional response strategy.

## Targets (resolve FIRST)

Determine what the user pointed at; confirm in one line if ambiguous:

| Target | How invoked | Diff source |
|---|---|---|
| **PR** | PR URL/number | `git fetch` head+base, worktree at head, `git diff base...head` |
| **Current branch** | "review this branch", "review my changes" | `git diff origin/<main>...HEAD` (merge-base) + committed log |
| **Working diff** | "review uncommitted/staged changes" | `git diff HEAD` (+ `--staged`), untracked via `git status` |
| **Commit / range** | sha or `A..B` | `git diff A...B`, `git show <sha>` |
| **Files / dir / feature** | explicit paths or a named feature | full-file review of those paths + their callers |

Non-PR targets run Phases 2 and 5 only (code audit + report). PR targets run all phases. If the user asks for something narrower ("just validate the comments", "just security"), do exactly that phase/dimension — the report shrinks to match what was asked.

## Non-negotiable operating rules

1. **Do not invent issues.** Every finding needs a concrete failure scenario reachable from real inputs/state.
2. **Do not assume the reviewer is malicious. Do not assume the author is correct.** Verify both sides against source.
3. **Do not protect the author's ego.** If the code is bad, say it is bad, with evidence.
4. **Every conclusion must cite evidence**: file:line, a command output, a doc URL, or reproducible reasoning. Separate facts / assumptions / risks / opinions explicitly.
5. **State when there is not enough evidence.** "Unverifiable without X" is a valid verdict; a guess is not.
6. **Verify platform/vendor claims against primary sources** (official docs, published JSON schemas, changelogs) — never from memory. Reviewers (human and bot) routinely assert stale platform facts. Fetch the doc.
7. **Inspect surrounding code, not just changed lines.** A diff hunk is innocent until you've read its callers and callees.
8. **Prioritize production risk over style.** Correctness > security > data > performance > maintainability > style.
9. **One target at a time.** Complete the entire report before starting the next PR/branch.

## Required inputs

- The target (see table). For PRs: repo (`owner/repo`) + authenticated `gh` CLI. For local targets: the clone you're in.
- Optional: ticket/requirement text, repo conventions (CLAUDE.md, `.claude/rules/`), prior audit reports for reviewer-pattern comparison.

## Phase 1 — Collect the PR record (PR targets only)

Persist JSON to a scratch dir; re-query rather than paraphrase from memory.

```bash
gh pr view N --repo OWNER/REPO --json title,body,author,state,createdAt,updatedAt,baseRefName,headRefName,additions,deletions,changedFiles,mergeable,reviews,comments
gh pr view N --repo OWNER/REPO --json commits           # compare vs final diff to spot force-push rewrites
gh pr view N --repo OWNER/REPO --json files --jq '.files[] | "\(.additions)\t\(.deletions)\t\(.path)"'

# Inline review threads WITH resolved/outdated state (only GraphQL exposes this)
gh api graphql -f query='query { repository(owner:"OWNER", name:"REPO") { pullRequest(number:N) {
  reviewThreads(first:100) { nodes { isResolved isOutdated path line
    comments(first:20) { nodes { author { login } body createdAt } } } } } } }'

gh pr checks N --repo OWNER/REPO   # attribute each red check: code, flake, or infra/permissions
```

Materialize the code — audit real files, not just hunks:

```bash
git fetch origin <head> <base>
git worktree add <scratch>/prN FETCH_HEAD
git diff origin/<base>...<head> -- <paths>
```

## Phase 2 — Audit the code (all targets)

Work file-by-file through the diff, then read the callers/callees of every changed function. Apply `checklists.md` per dimension (correctness, security, concurrency, data, API contracts, FE states, performance/memory, observability, tests, migrations, deps/lockfile). Check the change against the repo's own conventions (CLAUDE.md, rules files, existing patterns in sibling modules).

For each finding record: ID, severity, file:line, description, **concrete failure scenario** (inputs/state → wrong outcome), impact, recommended fix, blocker or not, and — for PRs — whether any reviewer caught it.

Severity:
- **Critical** — data loss/corruption, money charged or refunded wrongly, auth bypass, secrets exposure, guaranteed outage.
- **High** — user-visible failure on a main path, plausible OOM/timeout/race on real traffic, a "fix" that doesn't actually fix the stated problem.
- **Medium** — degraded/edge-path failure with recovery, design debt with a concrete divergence scenario, meaningful perf waste.
- **Low** — narrow edges, rough UX in rare windows, cheap hardening not taken.
- **Nitpick** — style, naming, doc/description mismatches.

Scope checks (always): unrelated changes smuggled in (lockfile churn, dependency bumps — ask "why is this bump needed?"), title/label vs actual blast radius, requirement coverage vs the ticket, files/validations/tests conspicuously absent, dead code, duplicate logic, hardcoded values, incomplete implementations behind confident names.

## Phase 3 — Validate every review comment (PR targets only)

For EVERY comment (human and bot), independently verify the claim against the worktree and primary sources before classifying. Classify as exactly one of:

`legit-important` · `legit-minor` · `correct-but-unnecessary` · `subjective-preference` · `nitpick` · `incorrect` · `misleading` · `not-applicable` · `already-handled` · `duplicate` · `overengineered-recommendation` · `unfair-blocker` · `potentially-manipulative`

For each: quote it, file:line, what it claims, is the claim technically correct (your evidence), does it matter in production, should it block, is the requested fix reasonable, is there a simpler fix, **is the same standard applied elsewhere in this codebase** (grep for counterexamples), verdict (legit / bullshit), reasoning.

Special rules:
- A wrong comment can point at a real problem for a different reason ("wrong claim, right line"). Say both; never let the author apply a wrong fix to close a thread.
- If the author replied claiming fixes, **verify each claimed fix landed in the actual branch** — never take the reply at face value.
- Bot reviews (Copilot etc.) get zero deference: verify their platform claims against docs/schemas; they are frequently stale.
- CI red ≠ code defect. Attribute each failing check: code, flake, or infra/permissions.

## Phase 4 — Fairness and behavior analysis (PR targets only)

Look for patterns, and demand direct evidence (quote + link) before alleging any:
moving goalposts across rounds · new requirements per round · blocking on subjective preference · vague comments without technical reasoning · unnecessary rewrite demands · inconsistent standards (approved elsewhere, blocked here) · out-of-scope commenting · ignoring existing architecture patterns · re-raising resolved threads · "it's broken" without evidence · style focus while real bugs sit unmentioned · delay tactics · overengineering demands · rejecting valid solutions with no alternative.

Cross-PR comparison (when history is available):
```bash
gh pr list --repo OWNER/REPO --state merged --limit 30 --json number,author,reviews
gh search prs --repo OWNER/REPO --reviewed-by REVIEWER --state merged
# Was similar code previously approved untouched?
git log origin/<base> --oneline -- <path> | head
gh pr list --repo OWNER/REPO --search "<path> in:comments"
```

Distinguish, in this order of presumption: **confirmed technical problems → reasonable engineering disagreement → subjective preference → unnecessary friction → suspicious pattern → strong evidence of unfairness.** Malice requires a repeated pattern plus inconsistency against the same reviewer's own standards elsewhere — a single strict-but-accurate review is the opposite of evidence. A rigorous, correct, evidence-dense review is FAIR even when it stings. Also audit approvals: a rubber-stamp APPROVED that engages with nothing is itself a review failure worth naming.

## Phase 5 — Report (all targets) and response strategy (PR targets)

Emit the report per `report-template.md` — use the full format for PRs, the code-audit subset for local/branch targets. Lead with the executive verdict.

For PRs, follow with the response strategy: for each disputed comment — a calm professional reply the author can paste, the evidence to attach, questions to ask, accept/reject/partial, and whether to handle in-thread, privately, or escalate. Never draft emotional or defensive replies; assume every reply will be read by the reviewer's manager.

## Persistence (optional, ask first)

To enable cross-PR reviewer-pattern tracking, offer to save each report to `<repo>/.pr-audits/<target>.md` (gitignored) and read prior ones at the start of the next audit. Only with explicit user approval.
