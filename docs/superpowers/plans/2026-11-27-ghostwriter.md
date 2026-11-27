# Ghostwriter Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** An open-source Agent Skill, `ghostwriter`, that learns a user's writing voice from samples and drafts messages in that voice, per channel.

**Architecture:** A single skill (`skills/ghostwriter/SKILL.md`) routes by action (`train`, `write`, `refine`, `profiles`) and loads detail from `references/`. Profiles are self-contained markdown files in `~/.ghostwriter/profiles/` (never in the repo). The repo doubles as a Claude Code plugin marketplace, and a script builds a Desktop zip.

**Tech Stack:** Markdown (Agent Skills format), Bash (validation + packaging), JSON (plugin manifest).

**Spec:** `docs/superpowers/specs/2026-11-27-ghostwriter-design.md`

## Global Constraints

- Skill name `ghostwriter`. Invocation `/ghostwriter <action> [args]`; no action means `write`.
- Actions exactly: `train [profile]`, `write [channel] <request>`, `refine <correction>`, `profiles`.
- Default channels: `email-cliente`, `slack-equipo`, `jira`. Channels are extensible (a profile section each).
- Profile layers: Base voice, Channels (adjustments + 3–5 real examples each), Learned rules (precedence over inferred).
- Paths: `~/.ghostwriter/profiles/<name>.md`, `~/.ghostwriter/samples/<name>/` (opt-in, default off), `~/.ghostwriter/config.md` (active profile).
- Skill files in English; `description` carries English + Spanish triggers; drafts in profile/request language.
- Only drafts. Sending only via `references/sending.md`, only if connectors exist, only with explicit confirmation.
- Never invent commitments, dates or facts for clients. Avoid generic-AI filler.
- No required scripts at runtime (Desktop has no disk access). On Desktop, `train`/`refine` output the full updated profile for the user to save.
- License MIT. `.gitignore` excludes `profiles/`, `samples/`, `*.zip`, `dist/`.

## Review Focus

1. No profile exists → `write` must say so, offer `train`, and draft neutral only if the user accepts.
2. Channel not in profile (e.g. "WhatsApp") → use base voice, say so, and offer to add the channel via `train`.
3. Client email request lacking facts (dates, prices) → leave `[placeholders]`, never invent.
4. `refine` contradicting an inferred trait → learned rule wins; the inferred line gets updated.
5. `package-desktop.sh` run with a samples dir present → zip must not contain samples.

Each is pinned as an eval scenario in Task 4 or a check in Task 1/3.

---

### Task 1: Repo scaffold + validator

**Files:**
- Create: `.gitignore`, `LICENSE`, `scripts/validate.sh`

**Interfaces:**
- Produces: `scripts/validate.sh` → exit 0 when all checks pass, prints `FAIL: <reason>` and exits 1 otherwise. Later tasks extend its checks.

- [ ] **Step 1:** `git init` in `~/ghostwriter`, branch `main`.
- [ ] **Step 2: Write `scripts/validate.sh`** with checks: `skills/ghostwriter/SKILL.md` exists; its frontmatter has `name: ghostwriter` and a `description:`; every `references/*.md` linked from SKILL.md exists; `.gitignore` contains `profiles/` and `samples/`; `git ls-files` contains nothing under `profiles/` or `samples/`.
- [ ] **Step 3:** Run `bash scripts/validate.sh` → expect `FAIL: skills/ghostwriter/SKILL.md missing`.
- [ ] **Step 4:** Add `.gitignore` and the MIT `LICENSE`. Commit: `chore: scaffold repo and validator`.

### Task 2: SKILL.md router + profile template + train/refine

**Files:**
- Create: `skills/ghostwriter/SKILL.md`, `skills/ghostwriter/references/profile-template.md`, `skills/ghostwriter/references/train.md`

**Interfaces:**
- Produces: the profile format (headings `# Voice profile: <name>`, `## Base voice`, `## Channels` with `### <channel-id>` subsections each holding `Adjustments` + `Examples`, `## Learned rules`). Tasks 3–5 rely on these exact headings.

- [ ] **Step 1: SKILL.md** — frontmatter `name: ghostwriter`; `description` that triggers on drafting emails/Slack/Jira/messages "in my voice" / "redacta", "respóndele", "escríbele" plus `/ghostwriter`. Body: action routing table; locate the profile (config → `~/.ghostwriter/profiles/` → bundled `profiles/` in the skill dir → pasted in chat); the Review Focus behaviors 1–4; general drafting rules (no filler, no invented facts, output just the draft + one-line note on the assumptions made); a Desktop rule (no disk → print the full profile after train/refine).
- [ ] **Step 2: profile-template.md** — empty template with the headings above and a one-line hint per field (language, formality, greetings/sign-offs, vocabulary, sentence length, punctuation/emoji, never-says).
- [ ] **Step 3: train.md** — procedure: gather samples (paste/files/folders); classify by channel (ask when unsure; create new channels on request); extract traits with evidence; pick 3–5 representative examples per channel, stripping names/emails/prices into placeholders; merge into an existing profile without dropping Learned rules; ask once whether to save raw samples (default no); write the profile; show a short summary. Also the `refine` procedure: append the rule to Learned rules, fix the contradicting inferred line.
- [ ] **Step 4:** Run `bash scripts/validate.sh` → PASS. Commit: `feat: skill router, profile format, train and refine`.

### Task 3: Channel guides, sending, packaging, plugin manifest

**Files:**
- Create: `references/channel-email.md`, `channel-slack.md`, `channel-jira.md`, `sending.md` (under `skills/ghostwriter/`), `scripts/package-desktop.sh`, `.claude-plugin/marketplace.json`, `.claude-plugin/plugin.json` (exact manifest schema per the current Claude Code plugin docs — check them)

**Interfaces:**
- Consumes: profile headings from Task 2.
- Produces: `scripts/package-desktop.sh [profile-name]` → `dist/ghostwriter.zip` containing `ghostwriter/SKILL.md`, `ghostwriter/references/*`, and optionally `ghostwriter/profiles/<name>.md`.

- [ ] **Step 1:** Channel guides: conventions only (structure, length, what to avoid), each saying the profile overrides them. Jira: context / what was done / next / blockers. Email-cliente: subject line, greeting, a clear ask, no promises without data.
- [ ] **Step 2:** `sending.md`: offer to create a Gmail draft / Jira comment / Slack message only if those tools are present; always show the final text and require an explicit "yes".
- [ ] **Step 3:** Add a check to `validate.sh`: build a zip with a fake profile while a `~/.ghostwriter/samples/` dir exists (use a temp `HOME`), assert `unzip -l` has the profile and no `samples`. Run → FAIL.
- [ ] **Step 4:** Write `package-desktop.sh` and the manifests. Run validate → PASS. Commit: `feat: channel guides, optional sending, desktop packaging, plugin manifest`.

### Task 4: Example profile + eval scenarios

**Files:**
- Create: `examples/profile-example.md` (fictional person, all three channels), `evals/scenarios.md`

- [ ] **Step 1:** Write the fictional example profile using the Task 2 template.
- [ ] **Step 2:** `evals/scenarios.md`: one scenario per Review Focus item, plus one "with vs. without profile" comparison per channel; each gives the prompt, the setup and the expected behavior.
- [ ] **Step 3:** Run the scenarios manually: copy the skill to `~/.claude/skills/ghostwriter` and the example profile to `~/.ghostwriter/profiles/`, then run each one in a fresh Claude Code session; record pass/fail in the file. Fix the skill text until all pass.
- [ ] **Step 4:** Commit: `test: example profile and eval scenarios`.

### Task 5: README (English) + install

**Files:**
- Create: `README.md`

- [ ] **Step 1:** Cover: what it does, install via Claude Code (`/plugin marketplace add <owner>/ghostwriter` then install, or copy to `~/.claude/skills/`), install on Desktop (`package-desktop.sh`, upload the zip), the four actions with examples, privacy (profiles never leave your machine; never commit them), adding channels.
- [ ] **Step 2:** Run `bash scripts/validate.sh` → PASS. Commit: `docs: README`.
