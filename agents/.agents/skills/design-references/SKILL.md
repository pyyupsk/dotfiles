---
name: design-references
description: Find and inspect frontend design references before choosing a design direction. Use when a user asks for UI inspiration, refs, blocks or components from 21st.dev, or when a web design task needs examples for a specific layout or interaction.
---

# Design references

Use live examples to make design decisions that fit the product, content, and existing design system. Read project-approved references first. If the task is research only, deliver findings without editing the project.

## Find relevant blocks

1. Identify the design decision to make, such as hero hierarchy, feature grouping, pricing comparison, or how a grid item opens. Start at [21st.dev](https://21st.dev/) and use its live Marketing blocks and component filters. Browse the relevant categories, such as Heroes, Features, Pricing, and Footers. Open a few examples that solve the same problem in meaningfully different ways.
2. Use Chrome DevTools MCP for browser work unless the host or user specifies a different browser. Capture and look at the rendered preview. Check narrow and wide viewports if responsiveness matters. Interact with the demo locally to observe relevant states, such as focus, hover, expansion, and dismissal.
3. Inspect the rendered DOM and computed styles when they answer a design or implementation question. Look at layout, spacing, sizing, typography, and visible behavior. Attribute a JS library or mechanism to the demo only when the page, observed implementation, or upstream docs confirm it.
4. If the preview is in an iframe, inspect the frame itself. For a cross-origin frame, read its public `src` from the parent and open it directly if it loads without additional access. Check the viewport again because the standalone frame can be wider than the embed. If it fails, use the visible embed and follow the original source link.

## Credits and upstream code

- Never use 21st.dev copy credits, including a free allowance. Leave Copy prompt, gated copy or export, Remix, and install flows untouched on 21st.dev. Use screenshots and public preview inspection. Keep screenshots as research evidence.
- Follow the original author or library link for docs, implementation details, and reuse terms. Reuse code only from an upstream source that explicitly permits the intended use. Verify the license or terms for the specific component and any assets, and preserve required notices. If permission is unclear, use the pattern as inspiration. Keep the resulting UI visually distinct unless the user owns the design or has permission to reproduce it.

## Deliver the findings

For each shortlisted reference, give its URL, what you saw in the rendered preview, which decision it informs, and what to adapt to the project. Link screenshots if they help explain the decision. Include the upstream link and license evidence when recommending code reuse. Flag anything you could not verify. Carry the chosen patterns into the project design and verify the resulting UI at desktop and mobile widths when implementation is in scope.

Example path through the workflow: [Layout Grid on 21st.dev](https://21st.dev/@manuarora700/components/layout-grid) → preview frame → [original Aceternity UI docs](https://ui.aceternity.com/components/layout-grid). The grid and card expansion can inform an image gallery. Check upstream terms separately before reusing code or assets.
