# AI Cost Compass — design system

## Direction

Native Omarchy utility for checking DeepSeek's current rate, the next cheaper window, OpenCode Go quota, and project prompts. The bar stays icon-only. The panel uses a calm slate palette, soft neumorphic surfaces, clear French labels, and obvious copy actions.

## What changed

The previous pass used a near-black canvas with a fluorescent yellow-green accent. That direction was selected without user review and did not meet the requested professional look. The current surface follows the installed Omarchy popup background and text, with restrained sage and clay accents. Those neutral roles adapt with the active Omarchy theme.

## Tokens and responsive layout

| Role | Source |
|---|---|
| Canvas | Omarchy `Commons.Color.popups.background` |
| Text | Omarchy `Commons.Color.popups.text` |
| Secondary text | Omarchy `Commons.Color.muted` |
| Raised surface | Canvas with small theme-aware luminance lifts |
| Positive accent | Sage `#7eaa99` |
| Peak accent | Clay `#d29a73` |
| Relief | Opposing soft shadows and contrast adjusted for dark or light themes |
| Card radius | 16–20 px |
| Control height | 42–46 px |

The panel width fits the space available beside the bar. At widths below 460 px, price cards, quota tiles, project controls, and prompt actions stack vertically. The schedule keeps its full UTC windows visible in text at every width, and the panel scrolls when its content is taller than the available area.

## Interaction and hierarchy

- The bar trigger is a vector robot icon, independent of installed icon fonts, with no adjacent status text.
- The first panel card answers whether the current API rate is low and when the next low rate begins.
- The UTC schedule precedes model prices; fixed OpenCode Go subscription quotas stay separate from direct API savings.
- Project and agent selection use Omarchy's native keyboard-accessible dropdowns.
- Copy actions are 46 px high, focusable, and describe whether the snippet goes at the beginning or end of a prompt.
- Status text includes words as well as restrained color so color is never the only signal.
- Project discovery stays local and remains summarized in the panel footer.
