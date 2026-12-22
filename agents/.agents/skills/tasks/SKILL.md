---
name: tasks
description: Show the current task list in the fixed Thai status format. Use when the user invokes /tasks or $tasks.
---
Reply in exactly this format and nothing else:

Line 1: counts `รวม N · 🔄 a · ⛔ b · ⏳ c · 💤 e · ✅ d` (omit zero counts)

Then one markdown table with columns | # | Task | Status | หมายเหตุ |
Task: at most 6 words.
Status: emoji only, one of ✅ 🔄 ⏳ 💤 ⛔

- 🔄 in progress
- ⛔ blocked: needs something done first (a decision, another task, access)
- ⏳ to do: can start now
- 💤 waiting: nothing to do until a date or an outside event comes
- ✅ done
หมายเหตุ: at most 10 words, may be empty. A ⛔ row must name what blocks it. A 💤 row must name the date or event it waits for.
Row order: 🔄 → ⛔ → ⏳ → 💤 → ✅

Last line: `ถัดไป: <task to do next>`, never a 💤 task. If there is no actionable task, use `ถัดไป: ไม่มี`.

No task → reply `ไม่มี task` only.
No bullet or numbered lists, no explanation, no text outside this format.

Use the scope supplied after `/tasks`. If omitted, use the current thread. Read the available task or plan state and relevant conversation to verify statuses. Include only tasks supported by that evidence.
