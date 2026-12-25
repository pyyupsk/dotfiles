# Tooling and workflow

- When interacting with Cloudflare, use the `cf` CLI unless the project has a Wrangler configuration file.
- For frontend design requests, read the approved references and relevant design skills before proposing a direction. Verify the result visually at desktop and mobile sizes before reporting it ready.

# Token use

- When the user starts an unrelated task in a long chat, suggest a new chat in one line, then do the task. Suggest it once per task change.
- When a task ends or a compaction is near, save open work and decisions that the next chat needs in the file the project already uses for them. If it has none, put them in the reply.
- Filter long logs and command output before reading them. Read only the needed part of a large file. Never drop errors or failing tests to save tokens.
- In Claude Code, read a large image directly, because the fewer-pixels plugin shrinks it. In other agents, before reading an image wider or taller than 1280 px, make a copy with a long edge of 1280 px and read the copy: `ffmpeg -v error -y -i in.png -vf "scale='min(1280,iw)':'min(1280,ih)':force_original_aspect_ratio=decrease" -frames:v 1 out.png`. To judge small text, fine lines or exact pixels, crop that area from the original at full size.
- To review the overall look or motion of a video, put several frames in one contact sheet instead of reading each frame: `ffmpeg -v error -y -i in.mp4 -vf "fps=1,scale=420:-2,tile=3x2" -frames:v 1 sheet.png` (6 frames, change `fps` and `tile` to cover the clip). Open a single frame only when the sheet shows a problem or a detail needs a closer look.
