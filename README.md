# AI Cost Compass

![AI Cost Compass in the Omarchy bar](preview.png)

An Omarchy bar widget for DeepSeek peak pricing, OpenCode Go quota visibility, and project-aware prompts for Hermes and OpenCode.

## Features

- Shows DeepSeek's published peak and off-peak windows, the next cheaper time in your local timezone, and the current rate.
- Compares the published input, cache-hit, and output rates for DeepSeek V4.1 Flash and V4 Pro.
- Reads OpenCode Go's remaining rolling, weekly, and monthly quota from Omarchy's local usage report. It never reads or stores an API key.
- Lists projects from `~/Projects`, detects their stack from filenames, and recommends matching skills installed for Hermes, OpenCode, Claude Code, or Codex.
- Builds separate French prompt snippets for project context at the beginning and task requirements at the end. Choose Hermes or OpenCode and copy either snippet with one click.
- Places its widget in `centerEnd` by default.

## Install

```bash
omarchy plugin add https://github.com/domingoeloim/ai-cost-compass.git --enable
```

For a local checkout, run `bash ./install.sh`. It copies the four runtime files, validates the plugin, enables it in `centerEnd`, and restarts the Omarchy shell.

## Use

Click the **AI** bar widget to open the panel. Select a project and agent, then copy either the start or end prompt. Press **Actualiser** to rescan project names, stack markers, installed skill names, and agent availability.

## Pricing and quota behavior

The DeepSeek price table and peak schedule were checked against the [official pricing page](https://api-docs.deepseek.com/quick_start/pricing/) on 4 December 2026. Peak windows are 01:00–04:00 and 06:00–10:00 UTC, Monday through Friday, excluding Chinese public holidays. The 2026 holiday calendar is included. All other times are off-peak, at half the published peak rates.

OpenCode Go is a fixed-price subscription with shared usage limits. The panel reports its quota separately; it does not claim that DeepSeek's off-peak discount reduces the monthly Go subscription price. See [OpenCode Go documentation](https://opencode.ai/docs/console/go).

Rates can change. The plugin displays the date used for its bundled price table; it does not fetch billing data or claim live prices. The built-in China holiday dates cover 2026 and need an update for future years.

## Privacy

Project discovery runs locally. It checks folder names and filenames no more than two levels below `~/Projects`; it does not read source files, README contents, secrets, prompts, or Git history. Skill discovery collects installed skill directory names only. No project or skill data is sent over the network. Set `AI_COST_COMPASS_PROJECTS` to use another projects directory.

The quota widget reads `~/.local/state/omarchy/agents/usage/opencode.json`, produced by Omarchy's Agents usage collector. It does not contact OpenCode or DeepSeek and does not handle credentials.

## Requirements

- Omarchy 4.5 or later with third-party bar plugins enabled
- Python 3 for local project and skill discovery
- `wl-copy` from `wl-clipboard` for the copy buttons
- Node.js only to run the JavaScript logic tests

No network access or additional Python packages are required at runtime.

## Validate and test

```bash
omarchy plugin validate .
qmllint -I "$OMARCHY_PATH/shell" ./*.qml
node tests/model.test.js
python3 -m unittest discover -s tests -p 'test_*.py'
```

## Remove

```bash
omarchy plugin disable io.github.domingoeloim.ai-cost-compass
omarchy plugin remove io.github.domingoeloim.ai-cost-compass
```

## Marketplace listing

- Suggested category: **Developer Tools**
- Suggested tags: **ai**, **bar**, **quickshell**
- Install command: `omarchy plugin add https://github.com/domingoeloim/ai-cost-compass.git --enable`

French UI and prompts are provided for the author's workflow.
