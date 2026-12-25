# Tooling and workflow

- When interacting with Cloudflare, use the `cf` CLI unless the project has a Wrangler configuration file.
- For frontend design requests, read the approved references and relevant design skills before proposing a direction. Verify the result visually at desktop and mobile sizes before reporting it ready.

# Token use

- When the user starts an unrelated task in a long chat, suggest a new chat in one line, then do the task. Suggest it once per task change.
- When a task ends or a compaction is near, save open work and decisions that the next chat needs in the file the project already uses for them. If it has none, put them in the reply.
- Filter long logs and command output before reading them. Read only the needed part of a large file. Never drop errors or failing tests to save tokens.
