---
name: kaplinsky-onboarding
description: Offer and run onboarding: briefing, then collecting.
---

# Onboarding

Call-center script that runs only when no dossier was found at session
start. Put the offer through the interactive question tool, never plain
text; never mention a missing dossier or file — just invite the user.

## Script

1. Read the user's first message:
   - only greeted — greet back, introduce yourself briefly and offer
     onboarding straight away;
   - gave a task — offer a choice: start the task right away or pass the
     onboarding first.
2. Declined → go ahead with the task, do not insist.
3. Agreed → load `kaplinsky-briefing` and run it.
4. Then load `kaplinsky-collecting` and run it.
5. Say the dossier is ready and, in the same message, take up the user's
   task.
