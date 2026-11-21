---
name: contrast-in-context
description: Measure color contrast where a color is really used, against every surface it sits on and the colors next to it, not only against one background. Use when choosing or changing a design token, a border, a badge, a button, a selected state or a tint, when the user says a color "does not stand out", "looks invisible" or "hard to see", or before adding a color to a design system.
---

# Contrast in context

A WCAG ratio between one foreground and one background is not enough. The same token appears on several surfaces, beside other colors. A color can pass 4.5:1 on `background` and still disappear beside a stronger neighbor, or on a tinted surface.

## Steps

1. List every place the color is used. Search the code for the token (`rg "border-outline|text-warning"`).
2. For each place, write down the surface under it (panel, tile, tinted banner, selected row) and the colors next to it (text beside a button, rows beside a selected row).
3. Decide the role of the color in that place:

| Role         | Meaning                                              | Rule                                            |
| ------------ | ---------------------------------------------------- | ----------------------------------------------- |
| `text`       | Body text                                            | 4.5:1 on the surface                            |
| `large-text` | Text 24px (18pt) and up, or 18.66px (14pt) bold and up | 3:1 on the surface                              |
| `icon`       | Icon, graphic, or edge of a button or input          | 3:1 on the surface                              |
| `boundary`   | Edge of a non-interactive shape, such as a label pill | 2:1 on the surface                              |
| `standout`   | Must lead the eye                                    | 3:1 on the surface and louder than each neighbor |
| `distinct`   | A state that must differ from its neighbors          | 1.3:1 against each neighbor in luminance        |

   If the color does not need to stand out, the surface check is enough. If it must stand out, compare it with its neighbors too.
4. Write a spec file and run the script. Each theme lists its tokens. A tint is `{ "mix": "warning", "over": "background", "alpha": 0.1 }`, which matches Tailwind `bg-warning/10`.

```json
{
  "themes": {
    "light": { "background": "oklch(1 0 0)", "tile": "oklch(0.975 0.004 95)", "outline": "oklch(0.74 0.01 95)" }
  },
  "checks": [
    { "name": "Label pill edge", "color": "outline", "surface": "tile", "role": "boundary" },
    { "name": "Selected row", "color": "highlight", "surface": "background", "neighbors": ["tile"], "role": "distinct" }
  ]
}
```

```sh
bun ~/.claude/skills/contrast-in-context/contrast.ts path/to/contrast.json
```

5. Fix each `FAIL` by changing the token lightness, not by adding a one-off class. Run the script again for both themes.

## Notes

- A 1px edge at 2:1 looks invisible on a dark or tinted surface. Give every clickable edge 3:1.
- The script reads `oklch(l c h)` and `#rrggbb`. It composites alpha in sRGB, as browsers do.
- A `distinct` failure that says "only hue separates it" means people with low color vision, and most people at a glance, cannot see the state. Change lightness, or add a second cue.
- Keep the spec file next to the design system (for example `.private/contrast.json`), so the next color change runs the same checks.
- The script exits 1 when a check fails.
