# Profile template

Copy the block below to `~/.ghostwriter/profiles/<name>.md` and fill it in (or
let `train` do it). Keep the headings exactly as written: other parts of the
skill look them up by name. Replace each `<hint>` with observed traits; delete
a hint line only if there is truly no evidence. Add one `### <channel-id>`
section per channel; channel ids are lowercase-kebab (`email-cliente`,
`slack-equipo`, `jira`, `whatsapp`, ...).

Examples are sensitive: names, emails, phone numbers, prices and company
details must be replaced by `[placeholders]`.

```markdown
# Voice profile: <name>

Updated: <YYYY-MM-DD> · Samples analyzed: <n>

## Base voice

- Language(s): <main language and variant, e.g. Spanish (Colombia); others used and when>
- Formality: <tú / usted / vos; first names or titles; how it shifts with seniority>
- Greetings and sign-offs: <exact openers and closers used, e.g. "Hola X," / "Saludos," — or none>
- Vocabulary and pet phrases: <recurring words, fillers, anglicisms, jargon the user actually uses>
- Sentence length and structure: <short/long, one idea per line, paragraphs vs bullets, ask first or context first>
- Punctuation and emoji: <¡¿ usage, exclamations, ellipses, capitalization habits, emoji set and frequency>
- How they explain: <direct vs cushioned, examples, numbers, how they deliver bad news or push back>
- Never says: <words, phrases or tones absent or explicitly rejected>

## Channels

### email-cliente

Adjustments:
- <tone, formality and structure changes vs base voice: subject style, length, greeting, how the ask is stated>

Examples:
1. <representative real message, anonymized with [placeholders]>
2. <...>
3. <...>

### slack-equipo

Adjustments:
- <...>

Examples:
1. <...>
2. <...>
3. <...>

### jira

Adjustments:
- <...>

Examples:
1. <...>
2. <...>
3. <...>

## Learned rules

<!-- Added by `refine`. These override anything inferred above. Newest last. -->
- <YYYY-MM-DD> <rule, e.g. "Never use 'Estimado'; open client emails with 'Hola <name>,'">
```
