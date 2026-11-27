# Sending (optional)

Ghostwriter drafts by default. Sending is an optional last step after a draft,
and only when a matching tool is available in this session. If the user did
not ask to send, do not bring it up beyond one short offer.

## What can be offered

Offer only what the available tools support, and never assume a tool exists:

| Channel | Offer | Needs |
|---|---|---|
| `email-cliente` | Create a **Gmail draft** (a draft, not a sent email) | A Gmail tool that can create drafts |
| `jira` | Add a **comment** to a ticket | A Jira tool that can comment, and the ticket key |
| `slack-equipo` | Post a **message** to a channel or person | A Slack tool, and the target channel or person |

If no matching tool is present, say nothing about sending. Only if the user
explicitly asked to send, say in one line that you cannot send from here and
they can copy the draft.

## Procedure

1. Offer in one line: "Want me to create this as a Gmail draft?" Name the
   exact action and the target (recipient, ticket key, channel).
2. If a detail is missing (recipient, ticket key, channel), ask for it. Never
   guess a recipient or target.
3. Show the **final text exactly as it will be sent**, with the target.
   Unfilled `[placeholders]` block sending: ask the user to fill them first.
4. Require an explicit "yes" (or "sí", "send it", "go ahead") for **this**
   text and **this** target. Silence, a thumbs-up on the draft, or earlier
   approval of a different version does not count. If the user edits the text,
   show it again and ask again.
5. Perform the action once. Report the result in one line (draft created,
   comment added, message posted) with a link if the tool returns one.

## Rules

- Prefer drafts over sending: for email, create a Gmail draft, never send it.
- One confirmation covers one action. Do not batch or repeat sends.
- Never send to anyone the user did not name, and never add recipients, CCs
  or mentions on your own.
- If the tool errors, report it plainly and give the text back for copying.
