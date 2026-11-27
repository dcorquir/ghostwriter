---
name: ghostwriter
description: Drafts emails, Slack messages, Jira comments and other messages in the user's own writing voice, using a voice profile learned from their samples, with per-channel adjustments (client email, team Slack, Jira by default; extensible). Also trains the profile from pasted texts, files or folders, saves the user's corrections as rules, and switches between profiles. Use when the user asks to write, draft, reply to or rewrite a message "in my voice", "like I write", or for a client, the team or a ticket, or invokes /ghostwriter (train, write, refine, profiles). Spanish triggers - redacta, respóndele, escríbele, contéstale, "con mi tono", "como yo escribo", "escríbele al cliente", "respóndele al equipo en Slack", "comenta en el Jira".
---

# Ghostwriter

Drafts messages that sound like the user, not like an AI. The voice lives in a
single markdown **profile**; this skill reads it, applies it per channel, and
improves it from the user's corrections. It **drafts**; it sends only via the optional, explicitly confirmed
step in [references/sending.md](references/sending.md).

## Actions

Invocation: `/ghostwriter <action> [args]`. No action, or a natural-language
request to write something, means `write`. When installed as a plugin the
command may appear as `/ghostwriter:ghostwriter`; plain-language requests
work too.

| Action | Does | Details |
|---|---|---|
| `train [profile]` | Builds or updates a profile from the user's samples | [references/train.md](references/train.md) |
| `write [channel] <request>` | Drafts a message in the active profile's voice | "Write" below |
| `refine <correction>` | Saves a correction as a Learned rule | [references/train.md](references/train.md) ("Refine") |
| `profiles` | Lists profiles, shows the active one, switches it | "Profiles" below |

Profile format: [references/profile-template.md](references/profile-template.md).
Its headings (`# Voice profile: <name>`, `## Base voice`, `## Channels` with one
`### <channel-id>` per channel, `## Learned rules`) are fixed — keep them exact.

## Locate the profile

Check in this order and use the first hit:

1. `~/.ghostwriter/config.md` — names the active profile (`active: <name>`);
   load `~/.ghostwriter/profiles/<name>.md`. If that file is missing,
   say so in one line and fall through to step 2.
2. `~/.ghostwriter/profiles/` — if exactly one profile exists, use it; if
   several, ask which one (then offer to save it as active).
3. `profiles/` inside this skill's directory (bundled for Claude Desktop /
   claude.ai). One → use it; several → ask.
4. A profile pasted in the conversation (starts with `# Voice profile:`).

If the user names a profile in the request ("as Ana", "con el perfil formal"),
use that one for this request only.

**No profile found:** say so in one line, offer `train`, and ask whether to
draft in a neutral, plain tone for now. Draft only if the user accepts, and
mark the result as not voice-matched.

## Write

1. **Pick the channel.** Use the one given, or infer it from the request and
   the channels in the profile ("al cliente" → `email-cliente`, "en Slack al
   equipo" → `slack-equipo`, "en el ticket" → `jira`). If two fit equally, ask.
   Channel guides (conventions only; the profile overrides them):
   [email-cliente](references/channel-email.md),
   [slack-equipo](references/channel-slack.md),
   [jira](references/channel-jira.md).
2. **Channel not in the profile** (e.g. WhatsApp): draft with the Base voice,
   say that this channel has no trained register yet, and offer to add it with
   `train`.
3. **Apply, in this precedence:** Learned rules > the channel's Adjustments >
   Base voice > channel guide conventions (if any). Use the channel Examples as
   the strongest signal for rhythm, length, greetings and sign-offs — imitate
   them, do not copy their content.
4. **Language:** the language of the request or of the thread being answered;
   otherwise the profile's main language.
5. **Facts:** use only facts the user gave or that are in the thread. Anything
   missing — dates, prices, amounts, names, links, scope, deadlines,
   commitments — becomes a `[placeholder]` in square brackets
   (`[fecha de entrega]`, `[precio]`). Never promise, confirm or apologize for
   something on the user's behalf unless they said so.
6. **Output:** the draft only (for email, a `Subject:` line first), in a code
   block or clearly delimited, then **one line** noting assumptions made and
   placeholders to fill. No preamble, no alternatives unless asked.
7. **Optional sending:** if the user asks to send, or a matching tool is
   present, offer once in one line; otherwise say nothing about sending. Follow
   [references/sending.md](references/sending.md). Never send without an
   explicit "yes" to the final text.

If the user edits the draft or says what was off ("too formal", "I never say
X"), apply the fix and offer to save it with `refine`.

### Drafting rules (anti "AI voice")

These hold unless the profile explicitly shows the opposite:

- No filler openers or closers: "I hope this email finds you well", "I hope
  you're doing well", "Espero que te encuentres bien", "Just wanted to reach
  out", "Feel free to reach out", "Don't hesitate to contact me", "Quedo
  atento a cualquier duda" — only if the profile uses them.
- No artificial enthusiasm: no "Great question!", "Absolutely!", "I'd be happy
  to", "¡Excelente!", stacked exclamation marks, or emojis the profile lacks.
- No template structure: no headers, bold or bullet lists in short messages
  unless the channel Examples use them. No "In summary" / "En resumen".
- Never add requests, questions, commitments, offers or hedges the user did
  not ask for. Structural profile habits ("the ask goes last", "close with
  the next step") apply only when the message actually has that element.
- Get to the point in the first sentence. Prefer the user's sentence length;
  when unsure, shorter.
- Banned AI-isms: "delve", "leverage", "seamless", "robust", "I understand
  your concern", "rest assured", "cabe destacar", "es importante mencionar".
- Use the user's own words for things (their vocabulary list beats synonyms).
  Never use anything in the profile's "Never says" list.
- Match formality exactly (tú/usted/vos, first names, sign-off) as the
  profile records it for that channel.
- Do not over-polish: keep the user's habits (lowercase starts in Slack,
  missing accents, abbreviations) if the profile records them.

## Refine

Follow "Refine" in [references/train.md](references/train.md). Short version:
append the correction to `## Learned rules`, then fix any inferred line in
Base voice or the channel that contradicts it. Learned rules always win; a rule scoped to a channel ("In `slack-equipo`:
...") applies only to that channel.

## Profiles

List `~/.ghostwriter/profiles/*.md` (and bundled `profiles/`), mark the active
one from `~/.ghostwriter/config.md`. To switch, write `active: <name>` to
`~/.ghostwriter/config.md` (create it if missing). Without disk access, list
the bundled/pasted profiles and use the chosen one for the rest of the
conversation.

## Storage and privacy

- Profiles: `~/.ghostwriter/profiles/<name>.md`. Active profile:
  `~/.ghostwriter/config.md`. Raw samples (opt-in, default off):
  `~/.ghostwriter/samples/<name>/`.
- Profiles and samples are private. Never write them inside this skill's
  repository or any git repo unless the user asks.
- Default profile name when none is given: `default`.

## Desktop / no disk access

If you cannot read or write `~/.ghostwriter/` (Claude Desktop, claude.ai):
`write` uses the bundled or pasted profile; `train` and `refine` still run,
but end by printing the **full updated profile** in one markdown code block,
telling the user to save it to `~/.ghostwriter/profiles/<name>.md`,
re-package it from a clone of the ghostwriter repo (see its README:
`./scripts/package-desktop.sh <name>`) and re-upload (or paste it in future chats), and keep applying the updated profile for
the rest of the conversation.
