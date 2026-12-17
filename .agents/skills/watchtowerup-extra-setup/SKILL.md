---
name: watchtowerup-extra-setup
description: Read EXTRA-SETUP.md and suggest commands in the chat.
---

Read `machines/<host>/EXTRA-SETUP.md` and, when needed, the Home Manager modules
the host uses. The checklist describes the desired state of the machine.
Verify which items are already in place.

Use read-only checks to confirm the target machine’s Linux distribution and
current state. If you’re running on a different machine, do not use the local
environment as evidence about the target. Ask only for the missing information
you need to choose the right commands.

Reply directly in the chat. Summarize what’s already in place. For each
remaining task, provide commands in copyable code blocks, a way to verify
the result, and links to your sources.

Do not run commands that change the system.
