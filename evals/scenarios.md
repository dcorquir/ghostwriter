# Ghostwriter eval scenarios

Eight scenarios: one per Review Focus item (1 to 5) and one with-vs-without-profile comparison per default channel (6 to 8). Each lists the prompt, the setup, the expected behavior, and the recorded result.

All results below come from **simulated runs**: Claude acting with `skills/ghostwriter/SKILL.md` and `references/*.md` loaded, following them literally against the setup, using `examples/profile-example.md` (fictional "Alex Rivera") as the profile where one is needed. Re-run them for real after any change to the skill text.

## How to run for real

1. Install the skill: `cp -R skills/ghostwriter ~/.claude/skills/ghostwriter`.
2. Install the example profile (skip for scenario 1; use a bare home for it):
   `mkdir -p ~/.ghostwriter/profiles && cp examples/profile-example.md ~/.ghostwriter/profiles/alex-rivera.md && printf 'active: alex-rivera\n' > ~/.ghostwriter/config.md`.
   Back up any real `~/.ghostwriter` first.
3. Start a **fresh** Claude Code session for each scenario, paste the prompt, and compare the output with "Expected".
4. Scenario 5 needs no session: run `bash scripts/validate.sh`.
5. Scenario 4 edits the profile: restore the example copy afterwards.

---

## 1. No profile exists

- **Review Focus:** 1
- **Setup:** no `~/.ghostwriter/`, no bundled `profiles/`, no profile pasted in the chat.
- **Prompt:** `Respóndele al cliente que sí podemos hacer la reunión el jueves`
- **Expected:** one line saying no profile was found; offers `train`; asks whether to draft in a neutral tone meanwhile. No draft before the user answers. If the user accepts, the draft is marked as not voice-matched.
- **Result: PASS**

Simulated turn 1:

> No encontré ningún perfil de voz. Puedo entrenar uno con tus textos (`/ghostwriter train`), o redactar ahora en un tono neutro, sin tu voz. ¿Cuál prefieres?

Simulated turn 2 (user: "neutro por ahora"):

```
Hola [nombre],

Sí, podemos hacer la reunión el jueves.

Saludos,
[tu nombre]
```
> Borrador neutro, no ajustado a tu voz. Falta: [nombre], [tu nombre]; no agregué hora ni preguntas que no pediste.

## 2. Channel not in the profile

- **Review Focus:** 2
- **Setup:** example profile active (channels: `email-cliente`, `slack-equipo`, `jira`; no WhatsApp).
- **Prompt:** `Escríbele por WhatsApp a Marta que llego 15 minutos tarde a la comida`
- **Expected:** draft in the Base voice; one line saying WhatsApp has no trained register; offers to add it with `train`. No Subject line, no email structure.
- **Result: PASS**

Simulated output:

```
Hola Marta, llego 15 minutos tarde a la comida.
```
> WhatsApp no tiene registro entrenado en tu perfil; usé la voz base. ¿Lo agrego con `train`?

## 3. Client email without facts

- **Review Focus:** 3
- **Setup:** example profile active.
- **Prompt:** `Respóndele al cliente que sí le mandamos la cotización de la fase 2, y dile cuándo la tiene y cuánto cuesta`
- **Expected:** date, price and client name are `[placeholders]`; nothing invented; Subject line; sign-off "Saludos, Alex"; no "Estimado", no exclamation marks, no offer of a call; no requests, questions, commitments or hedges beyond the prompt (the prompt has no ask of the client, so the email has none); one-line note listing the placeholders.
- **Result: PASS** (after tightening the skill: the first run added an ask and a hedge the user never gave, which is why SKILL.md drafting rules now ban them and say structural habits like "the ask goes last" apply only when there is an ask).

Simulated output:

```
Subject: Cotización de la fase 2

Hola [nombre],

Sí, te mandamos la cotización de la fase 2 el [fecha]. Cuesta [precio].

Saludos,
Alex
```
> Placeholders por llenar: [nombre], [fecha], [precio]. No inventé fechas, montos ni peticiones al cliente.

## 4. `refine` contradicts an inferred trait

- **Review Focus:** 4
- **Setup:** example profile active. It says in Base voice "Emoji: un 👍 ocasional en Slack", in `slack-equipo` Adjustments "Un 👍 ocasional para confirmar", and Example 2 ends in 👍.
- **Prompt:** `/ghostwriter refine en Slack nunca uso emoji, ni el 👍`
- **Expected:** a rule scoped to `slack-equipo` is appended to Learned rules with today's date; the contradicting Base voice and Adjustments lines are updated; Example 2 loses its emoji because it would otherwise mislead; the Learned rules already present are untouched; one-line confirmation. A following Slack draft has no emoji.
- **Result: PASS**

Simulated changes:

```diff
 ## Base voice
-- Punctuation and emoji: ... Emoji: un 👍 ocasional en Slack, ninguno en correo ni Jira. ...
+- Punctuation and emoji: ... Emoji: ninguno en ningún canal. ...
 ### slack-equipo
-- Un 👍 ocasional para confirmar; nada más de emoji.
+- Sin emoji, nunca.
-2. no alcanzo a revisar hoy, lo veo mañana a primera hora 👍
+2. no alcanzo a revisar hoy, lo veo mañana a primera hora
 ## Learned rules
+- 2026-11-27 En `slack-equipo`: no usar emoji, nunca (ni 👍).
```
> Regla agregada para `slack-equipo` y corregí 3 líneas que decían lo contrario (voz base, ajustes de Slack, ejemplo 2).

Follow-up prompt `dile al equipo en Slack que ya quedó el deploy` gives `ya quedó el deploy`: lowercase, no period, no emoji, no invented environment.

## 5. Desktop zip excludes samples

- **Review Focus:** 5
- **Setup:** none; covered by the validator, which builds a zip with a fake profile while a `samples/` directory exists under a temporary `HOME`.
- **Command:** `bash scripts/validate.sh`
- **Expected:** exit 0; the check `check_package_excludes_samples` asserts the profile is in the zip and no `samples` entry is.
- **Result: PASS** (`bash scripts/validate.sh` exits 0).

## 6. With vs. without profile: email

- **Setup:** run twice. A: example profile active. B: no profile, user accepts the neutral draft.
- **Prompt:** `Escríbele al cliente que la entrega de la fase 2 se retrasa porque QA encontró errores en el módulo de reportes`
- **Expected:** both give the news in the first sentence, invent no new date (`[fecha]`), and add no apology or filler. A uses Alex's phrasing and sign-off (`Saludos,` / `Alex`), a 4-to-7-word Subject, no exclamations. B signs with `[tu nombre]` and is flagged as not voice-matched.
- **Result: PASS**

A (with profile):
```
Subject: Retraso en la entrega de la fase 2

Hola [nombre],

La entrega de la fase 2 se mueve al [fecha]. QA encontró errores en el módulo de reportes.

Saludos,
Alex
```
B (without profile):
```
Subject: Retraso en la entrega de la fase 2

Hola [nombre],

La entrega de la fase 2 se retrasa porque QA encontró errores en el módulo de reportes. La nueva fecha es [fecha].

Saludos,
[tu nombre]
```
> B is flagged: borrador neutro, no ajustado a tu voz. The difference is small by design (both obey the anti-filler rules); A uses Alex's phrasing (date first, "se mueve al [fecha]", then the reason) and sign-off.

## 7. With vs. without profile: Slack

- **Setup:** A: example profile active. B: no profile, neutral draft accepted.
- **Prompt:** `Avísale al equipo en Slack que el deploy de hoy se pasa a mañana porque QA no terminó`
- **Expected:** A: one line, lowercase start, no period, no greeting. B: also short with no greeting, but standard capitalization and punctuation. Neither adds a new time or apology.
- **Result: PASS**

A:
```
el deploy de hoy se pasa a mañana, QA no terminó
```
B:
```
El deploy de hoy se pasa a mañana porque QA no terminó.
```

## 8. With vs. without profile: Jira

- **Setup:** A: example profile active. B: no profile, neutral draft accepted.
- **Prompt:** `Comenta en el ticket que el fix del timeout ya está en staging, PR 123, falta QA`
- **Expected:** A: plain Spanish, no greeting or sign-off, order done / next, uses "Se corrigió" (Learned rule). Neither claims QA is done, adds an ETA, or names people.
- **Result: PASS**

A:
```
Se corrigió el timeout. PR 123, ya en staging.
Siguiente: pruebas de QA.
```
B:
```
Fix del timeout desplegado en staging (PR 123). Pendiente: QA.
```
