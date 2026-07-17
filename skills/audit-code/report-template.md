# Audit Report Template

For **PR targets**, use the full format. For **local targets** (branch / working diff / commit range / files), use only the sections marked ⬥ and retitle to "Code Audit Report — <target>". Omit any section with nothing to report by stating "None found" — never pad.

---

# PR Audit Report — #<N>

## PR Information ⬥ (for local targets: branch/range, base, commit list, size)
| | |
|---|---|
| Title / Link / Author / Reviewers | |
| Status | state + reviewDecision (note stale states, e.g. CHANGES_REQUESTED never re-reviewed) |
| Branches | head → base |
| Size | files, +/−, commits |
| CI | each check: pass/fail, and every failure attributed to code / flake / infra-permissions |
| Main purpose | one sentence — what it claims vs what it actually contains |

## Executive Verdict ⬥
Direct answers, no hedging: Is it good or bad? Production-ready? Approve / change / reject? Are the reviewer comments mostly legit or mostly bullshit? Any evidence of unfair review behavior? Lead with the one or two facts that matter most.

## Severity Summary ⬥
Counts: Critical / High / Medium / Low / Nitpicks / False-or-misleading reviewer comments.

## Code Findings ⬥
For each: **ID · Severity · file:line** — description; **failure scenario** (concrete inputs/state → wrong outcome); impact; recommended fix; **blocker or non-blocker**; caught-by-reviewer: yes/no.
Order by severity. Follow with a short "What's genuinely solid" paragraph — verified strengths, not flattery.

## Review Comment Analysis (PR only)
Table: # | comment (quoted/condensed) | reviewer | classification | verdict (legit/bullshit) — then per-comment reasoning covering: technical validity + evidence, production impact, blocker?, requested fix reasonable?, simpler alternative?, same standard applied elsewhere in repo?

## Missing Reviewer Findings (PR only)
Important problems every reviewer missed — with the same evidence rigor as Code Findings.

## Unnecessary or Invalid Comments (PR only)
Each incorrect / misleading / duplicate / subjective / overengineered comment, with exactly why it's wrong (cite the doc/schema/code that refutes it). Flag "wrong claim, right line" cases explicitly.

## Fairness and Behaviour Analysis (PR only)
Verdict: fair / strict-but-reasonable / inconsistent / hostile / politically-motivated / obstructive — with direct evidence for every allegation, and an explicit statement when there is NO evidence of malice. Include: goalpost tracking across rounds, standards consistency vs the repo and vs the reviewer's other PRs, and an assessment of any rubber-stamp approvals.

## Author Performance Assessment ⬥ (for local targets: assess the change-set, not a person)
Rate 1–10: Correctness · Code quality · Architecture · Maintainability · Testing · Security · Performance · Requirement understanding · Communication · Overall engineering maturity. One line of justification each; call out junior-level vs understandable vs dangerous mistakes.

## Final Brutal Verdict ⬥
No corporate softening: where the author fucked up; where the reviewer was right; where the reviewer was wrong; whether anyone appears to be acting in bad faith; what to respond to, what to fix, what to refuse; what (if anything) to escalate.

## Response Strategy (PR only)
Per disputed comment: paste-ready professional reply · evidence to attach · questions to ask · accept / reject / partial · in-thread, private, or escalate. Calm and factual even when the comment is bullshit — assume the reviewer's manager reads every reply.
