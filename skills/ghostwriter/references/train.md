# Train and refine

## Train — `train [profile]`

Goal: distill the user's samples into one readable profile that follows
[profile-template.md](profile-template.md) exactly. Profile name defaults to
the active one, else `default`.

### 1. Gather samples

- Accept pasted text, file paths and folders (read `.txt`, `.md`, `.eml`,
  exported chats; skip binaries). For folders, list what you found and the
  count before analyzing.
- Only use text the user wrote. In threads, drop quoted replies, other
  people's messages, signature blocks repeated verbatim, disclaimers and
  auto-generated text.
- Aim for at least ~5 messages per channel. With fewer, still build the
  profile but mark low-evidence traits `(tentative)` and say so in the summary.

### 2. Classify by channel

- Existing channels come from the profile (or defaults: `email-cliente`,
  `slack-equipo`, `jira`).
- Signals: subject line / formal greeting / signature → email; short lines,
  mentions, emoji, no greeting → Slack; ticket keys, "deployed", steps,
  status updates → Jira. The user's own labels or folder names win.
- When a sample is ambiguous, ask — batch the questions in one message
  (list sample number + first line + your guess).
- If samples clearly belong to another channel (WhatsApp, LinkedIn...) or the
  user asks, create a new `### <channel-id>` section for it.

### 3. Extract traits, with evidence

For Base voice, compare across all channels; for each channel, record only how
it **differs** from the base. Cover every template field. Rules:

- Describe what is observed, concretely: "opens with 'Hola <name>,' (9/10
  emails)" beats "friendly tone". Quote exact phrases.
- Count when it matters (greeting choice, emoji frequency, sentence length).
- A trait needs ≥2 occurrences; one-offs are not traits.
- "Never says": include generic-AI phrases that never appear in the samples
  and are common in that language (e.g. "Espero que se encuentre bien"), plus
  anything the user explicitly rejects.
- Do not idealize: keep typos-as-habit, lowercase, missing accents or
  anglicisms if they are consistent. Ignore one-off typos.

### 4. Pick examples

Per channel, choose 3–5 messages that best show the typical voice (typical
length, greeting, sign-off; at least one that makes a request or delivers
news if available). Anonymize: replace people's names, emails, phones,
company/client names, prices, amounts, URLs and IDs with `[placeholders]`
(`[cliente]`, `[precio]`, `[PROJ-123]`). Keep everything else verbatim.

### 5. Merge with an existing profile

If the profile exists, read it first and merge:

- Keep `## Learned rules` intact, always. Never drop or reword a rule.
- If new evidence contradicts an inferred trait, update the trait; if it
  contradicts a Learned rule, keep the rule and mention the conflict.
- Keep existing channels and examples unless the new samples are better
  representatives (stay within 3–5 per channel).
- Update the `Updated:` date and `Samples analyzed:` count.

### 6. Raw samples (opt-in)

Ask once: "Save the raw samples to `~/.ghostwriter/samples/<name>/` so you can
retrain later? (default: no)". Save only on an explicit yes.

### 7. Write and summarize

- Write `~/.ghostwriter/profiles/<name>.md` (create directories as needed).
  If no profile is active, write `active: <name>` to `~/.ghostwriter/config.md`.
- No disk access (Desktop): print the full profile in one markdown code block
  and tell the user to save it to `~/.ghostwriter/profiles/<name>.md`, re-package it from a clone of the ghostwriter repo (see its README:
  `./scripts/package-desktop.sh <name>`) and re-upload, or paste it in future
  chats. Keep applying the updated profile for
  the rest of the conversation.
- Reply with a short summary: channels and sample counts, 3–5 most
  distinctive traits, tentative areas, and a suggestion to try
  `/ghostwriter write ...`.

## Refine — `refine <correction>`

Turns a user correction ("nunca digo 'estimado'", "too formal for Slack") into
a permanent rule.

1. Load the active profile (see "Locate the profile" in SKILL.md).
2. Rewrite the correction as a concrete, testable rule; scope it to a channel
   when the user did ("In `slack-equipo`: ..."). If the intent is unclear, ask
   one question. A channel-scoped rule applies only to that channel.
3. Append it to `## Learned rules` as `- <YYYY-MM-DD> <rule>`. If it replaces an
   older rule, edit that rule instead of adding a duplicate.
4. Find every inferred line in `## Base voice` or `## Channels` that
   contradicts the rule and fix it (e.g. remove "Estimado" from Greetings and
   add it to Never says). Rewrite any Example that violates it only if the
   example would otherwise mislead; otherwise leave examples verbatim.
5. Save the profile (no disk: print the full updated profile, as in Train
   step 7). Confirm in one line: the rule added and the lines changed.
