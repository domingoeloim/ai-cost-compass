# Graph Report - ai-cost-compass  (2026-12-04)

## Corpus Check
- 9 files · ~3,118 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 4 file(s) not represented in the graph (top: (none) 2, .qml 2)

## Summary
- 73 nodes · 86 edges · 9 communities (6 shown, 3 thin omitted)
- Extraction: 91% EXTRACTED · 9% INFERRED · 0% AMBIGUOUS · INFERRED: 8 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `a2efef08`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- manifest.json
- project_scan.py
- Model.js
- barWidget
- AI Cost Compass
- MARKETPLACE.md
- stack_for
- AI Cost Compass — design system
- install.sh

## God Nodes (most connected - your core abstractions)
1. `AI Cost Compass` - 10 edges
2. `barWidget` - 7 edges
3. `AI Cost Compass — design system` - 5 edges
4. `main()` - 5 edges
5. `project_list()` - 5 edges
6. `installed_skills()` - 4 edges
7. `isPeakAt()` - 4 edges
8. `parseGoUsage()` - 4 edges
9. `stack_for()` - 4 edges
10. `ProjectScanTests` - 3 edges

## Surprising Connections (you probably didn't know these)
- `project_list()` --calls--> `stack_for()`  [EXTRACTED]
  project_scan.py → project_scan.py  _Bridges community 1 → community 6_

## Import Cycles
- None detected.

## Communities (9 total, 3 thin omitted)

### Community 0 - "manifest.json"
Cohesion: 0.18
Nodes (10): author, description, entryPoints, barWidget, id, kinds, license, name (+2 more)

### Community 1 - "project_scan.py"
Cohesion: 0.38
Nodes (3): installed_skills(), main(), project_list()

### Community 2 - "Model.js"
Cohesion: 0.17
Nodes (10): dateKey(), estimate(), isPeakAt(), nextOffPeak(), pad2(), parseGoUsage(), promptEnd(), promptStart() (+2 more)

### Community 3 - "barWidget"
Cohesion: 0.29
Nodes (7): barWidget, aliases, allowMultiple, category, defaultSection, description, displayName

### Community 4 - "AI Cost Compass"
Cohesion: 0.18
Nodes (10): AI Cost Compass, Features, Install, Marketplace listing, Pricing and quota behavior, Privacy, Remove, Requirements (+2 more)

### Community 7 - "AI Cost Compass — design system"
Cohesion: 0.33
Nodes (5): AI Cost Compass — design system, Direction, Interaction and hierarchy, Tokens and responsive layout, What changed

## Knowledge Gaps
- **3 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `barWidget` connect `barWidget` to `manifest.json`?**
  _High betweenness centrality (0.032) - this node is a cross-community bridge._