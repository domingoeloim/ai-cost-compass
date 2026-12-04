# AI Cost Compass — design system

## Direction

Native Omarchy bar panel for a developer who wants one glanceable decision: use DeepSeek now, wait for the lower API rate, or conserve the OpenCode Go quota. French copy, dense but calm, dark surface, high contrast, short labels and visible copy actions.

## Evidence and choices

- **Structure reference — Composio:** compact developer-tool cards, terminal-like information groups and restrained hierarchy.
- **Surface reference — ClickHouse:** near-black canvas, elevated dark cards and a single bright yellow-green action accent.
- This is a native 500 px desktop panel, not a marketing page. Website hero, responsive breakpoints and promotional claims from either reference are deliberately excluded.
- UI-UX Pro Max recommended an OLED dark dashboard and technical typography. Omarchy's installed font and spacing tokens win over external font downloads.

## Tokens

| Role | Value |
|---|---|
| Canvas | `#101214` |
| Card | `#191d20` |
| Raised card | `#22282c` |
| Text | Omarchy foreground |
| Muted text | Omarchy foreground darkened 1.6× |
| Primary action | `#e5ff63` |
| Success / off-peak | `#67d79a` |
| Peak warning | `#ffb86b` |
| Card radius | 14 px |
| Hero radius | 18 px |
| Small control radius | 8–9 px |
| Spacing | Omarchy `Style.space()` scale |

Accent, warning and success states include text labels, so color is never the only signal. Prompt actions are native keyboard focusable buttons and copy using Omarchy's Wayland clipboard tool.
