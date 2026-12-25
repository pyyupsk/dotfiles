# Tooling and workflow

- When interacting with Cloudflare, use the `cf` CLI unless the project has a Wrangler configuration file.
- For frontend design requests, read the approved references and relevant design skills before proposing a direction. Verify the result visually at desktop and mobile sizes before reporting it ready.
- For sites that need the user's login (Instagram, Facebook, Shopee, Discord, Fastwork), use the devtools MCP connected to the user's Helium from the start. The T3 Code preview browser is not logged in. If a login wall appears, check which browser is connected before saying that the content is not accessible.
- Before editing a config file, confirm which running app reads it (for example, the `~/.t3` service or the `~/.t3code-app` desktop app). Before design or flow work, confirm the output format if the request does not state it: still image, HTML demo or working code.
- Before pushing code that deploys, run the same production build that CI or the host runs. If it fails, fix it first.
- Before a production deploy, check the workflow permissions, the required environment variables and secrets, and the exact commit SHA. After the deploy, check the live behavior and report what was checked and what was not.

# Token use

- When the user starts an unrelated task in a long chat, suggest a new chat in one line, then do the task. Suggest it once per task change.
- When a task ends or a compaction is near, save open work and decisions that the next chat needs in the file the project already uses for them. If it has none, put them in the reply.
- Filter long logs and command output before reading them. Read only the needed part of a large file. Never drop errors or failing tests to save tokens.
- In Claude Code, read a large image directly, because the fewer-pixels plugin shrinks it. In other agents, before reading an image wider or taller than 1280 px, make a copy with a long edge of 1280 px and read the copy: `ffmpeg -v error -y -i in.png -vf "scale='min(1280,iw)':'min(1280,ih)':force_original_aspect_ratio=decrease" -frames:v 1 out.png`. To judge small text, fine lines or exact pixels, crop that area from the original at full size.
- To review the overall look or motion of a video, put several frames in one contact sheet instead of reading each frame: `ffmpeg -v error -y -i in.mp4 -vf "fps=1,scale=420:-2,tile=3x2" -frames:v 1 sheet.png` (6 frames, change `fps` and `tile` to cover the clip). Open a single frame only when the sheet shows a problem or a detail needs a closer look.
