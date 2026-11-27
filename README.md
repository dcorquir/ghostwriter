# Ghostwriter

A Claude Agent Skill that learns how you write and drafts client emails, team Slack messages and Jira comments that sound like you, not like an AI.

## Why

Generic AI drafts are easy to spot: "I hope this email finds you well", stacked exclamation marks, headers in a two-line reply. Ghostwriter fixes that at the source. You give it samples of your real writing once, it distills them into a plain markdown **voice profile**, and every draft follows that profile, per channel.

- It imitates your greetings, sign-offs, sentence length, vocabulary and level of formality.
- It never invents facts: anything you did not say (dates, prices, commitments) becomes a `[placeholder]`.
- It learns from corrections: tell it once what was off and that becomes a permanent rule.
- It drafts. It sends nothing unless you ask and confirm.

## Quickstart

**1. Install** (Claude Code):

```
/plugin marketplace add dcorquir/ghostwriter
/plugin install ghostwriter@dcorquir-ghostwriter
```

Or copy the skill by hand:

```bash
cp -R skills/ghostwriter ~/.claude/skills/ghostwriter
```

Using Claude Desktop or claude.ai? See [Desktop](#claude-desktop--claudeai).

**2. Teach it your voice.** Paste some of your messages, or point it at files or a folder:

```
/ghostwriter train
```

About 5 messages per channel is a good start; more is better.

**3. Write.**

```
/ghostwriter write tell the client the delivery moves to next week because QA found a blocker
```

Installed as a plugin, the command may appear namespaced (e.g. `/ghostwriter:ghostwriter`). You can also just ask in plain language ("reply to this email in my voice"); the skill triggers on that too.

## Actions

| Action | What it does |
|---|---|
| `train [profile]` | Builds or updates a profile from your samples (pasted text, files, folders). |
| `write [channel] <request>` | Drafts a message in the active profile's voice. This is the default when you just ask for a draft. |
| `refine <correction>` | Saves a correction as a permanent rule. |
| `profiles` | Lists profiles, shows the active one, switches it. |

Examples:

```
/ghostwriter train work           # build a profile called "work" from what you paste
/ghostwriter write slack-equipo   # then describe the message
/ghostwriter write jira PROJ-123 deployed the fix to staging, needs QA
/ghostwriter refine never open with "Estimado" in client emails
/ghostwriter profiles
```

A draft comes back on its own, with one line noting any assumptions and the placeholders you need to fill. If you edit it or say what was off ("too formal"), Ghostwriter offers to save that with `refine`.

The skill is bilingual: it writes in the language of your request or of the thread you are answering, and also responds to Spanish triggers ("redacta", "respóndele al cliente", "con mi tono").

## The voice profile

A profile is one markdown file with a fixed structure:

| Layer | Holds |
|---|---|
| `## Base voice` | Language, formality, greetings, vocabulary, sentence length, punctuation and emoji habits, phrases you never use. |
| `## Channels` | One `### <channel-id>` section each, with adjustments to the base voice and 3 to 5 anonymized example messages. |
| `## Learned rules` | Dated corrections from `refine`. |

When drafting, the precedence is: **Learned rules > the channel's adjustments > Base voice > built-in channel guide**. Your explicit corrections always win over anything inferred.

See [examples/profile-example.md](examples/profile-example.md) for a complete (fictional) profile, and [the template](skills/ghostwriter/references/profile-template.md) for the format.

**Where things live** (all under your home directory, outside this repo):

```
~/.ghostwriter/config.md               # active profile, e.g. a line: active: work
~/.ghostwriter/profiles/<name>.md      # your voice profiles
~/.ghostwriter/samples/<name>/         # raw samples, only if you opt in (off by default)
```

To switch profiles, run `/ghostwriter profiles`, or edit `config.md` so it contains `active: <name>`. You can also name a profile for a single request ("write this as Ana").

## Channels

Three channels ship by default:

| Channel id | For |
|---|---|
| `email-cliente` | Client email, with a `Subject:` line |
| `slack-equipo` | Team Slack messages |
| `jira` | Ticket comments |

Each has a short guide in [skills/ghostwriter/references/](skills/ghostwriter/references/) with general conventions; your profile overrides them.

**Adding your own** (WhatsApp, LinkedIn, release notes...): run `/ghostwriter train` with samples from the new channel and say what it is. Ghostwriter adds a new `### <channel-id>` section to your profile with its adjustments and examples. If you ask for a channel the profile does not have yet, it drafts in your base voice and tells you so.

## Privacy

- Your profiles and samples stay on your machine, in `~/.ghostwriter/`. Ghostwriter has no server and sends nothing on its own; the text you share is processed by Claude in your session like any other message.
- Never commit them. This repo's `.gitignore` excludes `profiles/`, `samples/`, `*.zip` and `dist/` as a safety net, but a profile contains snippets of your real writing, so keep it out of public repos regardless.
- The skill itself never writes profiles or samples inside a git repository unless you ask.
- Raw samples are saved only if you say yes when asked.
- Training anonymizes the example messages in your profile (names, emails, prices, URLs, IDs become placeholders). Still skim your profile before sharing it.

## Optional sending

Ghostwriter drafts by default. If, and only if, your session has a matching connector, it can offer one extra step:

- Email: create a Gmail **draft** (never sends it).
- Jira: add a comment to a ticket you name.
- Slack: post to a channel or person you name.

It shows you the final text and target, and acts only after an explicit yes to that exact text. Unfilled placeholders block sending. No connector, no offer. Details: [references/sending.md](skills/ghostwriter/references/sending.md).

## Claude Desktop / claude.ai

These apps cannot read `~/.ghostwriter/`, so you package the skill, with your profile bundled in:

```bash
./scripts/package-desktop.sh            # skill only
./scripts/package-desktop.sh work       # skill + ~/.ghostwriter/profiles/work.md
```

Then upload `dist/ghostwriter.zip` in the app's skills settings (look under Settings, Capabilities or Skills; the exact labels change over time). Requires `zip`. Set `GHOSTWRITER_DIST_DIR` to write the zip somewhere other than `dist/`.

A zip that includes a profile is private: do not share it. Raw samples are never included.

Without disk access, `train` and `refine` still work, but they end by printing the **full updated profile**. Save it to `~/.ghostwriter/profiles/<name>.md`, run `./scripts/package-desktop.sh <name>` and re-upload (or paste the profile into future chats).

## Development

```bash
bash scripts/validate.sh
```

Checks SKILL.md and its frontmatter, reference links, `.gitignore`, that no private files are tracked, that the plugin manifests parse, and that the Desktop zip excludes samples. Run it before every commit.

Behavior is checked with the eight scenarios in [evals/scenarios.md](evals/scenarios.md): no profile, a channel missing from the profile, no invented facts, `refine` overriding an inferred trait, the Desktop zip excluding samples, and with-vs-without-profile comparisons for each default channel. Be aware that the recorded results come from **simulated runs** (Claude following the skill text literally against the fictional example profile), not from live sessions. To run them for real, follow "How to run for real" in that file: install the skill, install the example profile, and use a fresh Claude Code session per scenario. Please re-run after any change to the skill text.

Layout:

```
skills/ghostwriter/       SKILL.md and references/ (the skill itself)
.claude-plugin/           plugin and marketplace manifests
scripts/                  validate.sh, package-desktop.sh
examples/                 fictional example profile
evals/                    scenarios
```

## Contributing

Issues and pull requests are welcome, especially new channel guides, sample profiles in other languages, and real eval runs. Keep changes small, run `bash scripts/validate.sh`, and never include real profiles or samples in a PR.

## License

[MIT](LICENSE)
