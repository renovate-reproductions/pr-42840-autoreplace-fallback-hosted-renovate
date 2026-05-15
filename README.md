# pr-42840-autoreplace-fallback-hosted-renovate

Manual test scenarios for [renovatebot/renovate#42840](https://github.com/renovatebot/renovate/pull/42840) —
*fix(autoreplace): handle digest-only update without replaceString*.

This is the **hosted-renovate** variant — intended to be scanned by the Mend
Renovate GitHub App. Compare PRs it produces against the local-dry-run
counterpart at
<https://github.com/renovate-reproductions/pr-42840-autoreplace-fallback>.
Both repos contain identical fixtures.

The PR rewrites the fallback that picks `replaceString` /
`replaceWithoutReplaceString` in `doAutoReplace` when the manager hasn't set
`replaceString` itself. Instead of counting how many fields changed (the
`changedCount > 1` heuristic from #38308), it picks the fallback semantically:

| Scenario                       | New fallback                       |
| ------------------------------ | ---------------------------------- |
| digest-only change             | anchor on `currentDigest`          |
| value-only change              | anchor on `currentValue`           |
| both value and digest change   | `replaceWithoutReplaceString=true`, `replaceString=currentValue` |

This repo exercises the four manager paths affected by that rewrite.

## Scenarios

### B1 — `MODULE.bazel` (regression check, #38252)
`bazel-module` `git_override` produces an upgrade with `currentValue=undefined`,
`currentDigestShort=<7-char>`, `replaceString=undefined`. The original #38066
fix broke this case; #38308 patched it back with a `currentDigestShort`
special-case. PR 42840 removes that special-case and relies on the new
"digest-only ⇒ anchor on currentDigest" rule.

**Expect:** PR updates the `commit = "..."` SHA in each `git_override` block.

### A4 — `git-dependencies.yaml` (real-world fix, #36967)
JSONata custom manager extracts `currentValue=branch name` and
`currentDigest=git SHA` into separate tokens. Only the digest moves.

**Pre-PR behavior:** Renovate logs
`DEBUG: currentDigest not found in string to replace` and
`WARN: Error updating branch: update failure` — fallback picked
`currentValue` (the branch name) so the digest replacement found nothing.

**Post-PR behavior:** the `checkout:` SHA is updated; the `branch:` field is
left intact.

### C — `Dockerfile` (regression check)
Standard Docker image pin where the `dockerfile` manager sets `replaceString`
itself. Exercises the short-circuit path (`upgrade.replaceString` is defined,
so all the new fallback logic is skipped). Must continue to update both
value and digest together.

### E — `.github/workflows/ci.yml` (regression check)
Standard `actions/<name>@<sha> # <tag>` pin. Same short-circuit path as C.

## What to check in the logs

Run with `LOG_LEVEL=debug`. The PR deletes the
`'Multiple changed values, might need special handling (#36461)'` log line —
it should not appear at all after the fix. The `autoReplace replaceString`
trace line should show:

- **B1:** `replaceString = <40-char SHA>` (the `currentDigest`, not the short form)
- **A4:** `replaceString = <git SHA>` (the `currentDigest`, not the branch name)
- **C / E:** `replaceString = <whatever the manager set>` (unchanged)

## Baseline comparison

To prove the fix:

1. Run Renovate against `main` of `renovatebot/renovate` first — A4 should
   fail to update the digest in `git-dependencies.yaml`.
2. Switch to PR 42840's branch and re-run — A4 should now produce a clean
   digest-only update PR; B1/C/E should be unchanged.

## Source references

- PR: <https://github.com/renovatebot/renovate/pull/42840>
- Bazel regression discussion: <https://github.com/renovatebot/renovate/discussions/38252>
- JSONata digest discussion: <https://github.com/renovatebot/renovate/discussions/36967>
- JSONata both-changed discussion: <https://github.com/renovatebot/renovate/discussions/36461>
- Prior PRs: #38066 (original fix, reverted), #38308 (re-fixed with heuristic)
