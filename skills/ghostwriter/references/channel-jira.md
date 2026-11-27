# Channel guide: Jira comments (`jira`)

Conventions only: structure, length, what to avoid. **The user's profile
overrides everything here.** If the profile's `jira` Adjustments, Examples or
Learned rules say otherwise (headings, language, bullets, level of detail),
follow the profile. Use this guide only to fill gaps.

## Structure

Four parts, in this order, each one or two lines; drop a part that has
nothing to say rather than writing "N/A":

1. **Context:** why this comment exists (what triggered it, what the ticket
   is waiting on).
2. **What was done:** concrete actions and results, with links, PRs, commit
   ids or environments the user gave.
3. **Next:** the next step, who owns it, and when, only if the user gave
   them; otherwise omit this part or use a `[placeholder]`.
4. **Blockers:** what is blocking, and who or what is needed to unblock it.

Use the user's own labels or none at all if the profile's Examples are plain
prose; the order still helps.

## Length

Short and scannable: a reader skimming the ticket should get status and next
step in a few seconds. Bullets are fine here when the Examples use them.

## Avoid

- Status the user did not report: never claim something is done, tested or
  deployed unless they said so.
- Estimates, ETAs and release dates not given; use `[placeholder]`.
- Narrative or apology; keep it factual.
- Mentions of people or teams the user did not name.
- Jira wiki markup the user does not use; plain text and simple lists are safe.
