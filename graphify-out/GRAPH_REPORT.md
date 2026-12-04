# Graph Report - ai-cost-compass  (2026-12-04)

## Corpus Check
- 8 files · ~2,197 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 2 file(s) not represented in the graph (top: (none) 1, .qml 1)

## Summary
- 66 nodes · 80 edges · 10 communities (7 shown, 3 thin omitted)
- Extraction: 90% EXTRACTED · 10% INFERRED · 0% AMBIGUOUS · INFERRED: 8 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- manifest.json
- project_scan.py
- Model.js
- barWidget
- AI Cost Compass
- model.test.js
- stack_for
- AI Cost Compass — design system
- parseGoUsage
- install.sh

## God Nodes (most connected - your core abstractions)
1. `barWidget` - 7 edges
2. `AI Cost Compass` - 6 edges
3. `project_list()` - 5 edges
4. `main()` - 5 edges
5. `isPeakAt()` - 4 edges
6. `parseGoUsage()` - 4 edges
7. `stack_for()` - 4 edges
8. `installed_skills()` - 4 edges
9. `AI Cost Compass — design system` - 4 edges
10. `dateKey()` - 3 edges

## Surprising Connections (you probably didn't know these)
- `project_list()` --calls--> `stack_for()`  [EXTRACTED]
  project_scan.py → project_scan.py  _Bridges community 6 → community 1_

## Import Cycles
- None detected.

## Communities (10 total, 3 thin omitted)

### Community 0 - "manifest.json"
Cohesion: 0.18
Nodes (10): author, description, entryPoints, barWidget, id, kinds, license, name (+2 more)

### Community 1 - "project_scan.py"
Cohesion: 0.38
Nodes (3): installed_skills(), main(), project_list()

### Community 2 - "Model.js"
Cohesion: 0.31
Nodes (6): dateKey(), estimate(), isPeakAt(), nextOffPeak(), pad2(), promptEnd()

### Community 3 - "barWidget"
Cohesion: 0.29
Nodes (7): barWidget, aliases, allowMultiple, category, defaultSection, description, displayName

### Community 4 - "AI Cost Compass"
Cohesion: 0.29
Nodes (6): AI Cost Compass, Ce que fait le plugin, Développement, Installation manuelle (à lancer quand tu le décideras), Sources, Tarifs et heures

### Community 5 - "model.test.js"
Cohesion: 0.33
Nodes (3): promptStart(), assert, test

### Community 7 - "AI Cost Compass — design system"
Cohesion: 0.40
Nodes (4): AI Cost Compass — design system, Direction, Evidence and choices, Tokens

## Knowledge Gaps
- **3 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `barWidget` connect `barWidget` to `manifest.json`?**
  _High betweenness centrality (0.039) - this node is a cross-community bridge._
- **Why does `parseGoUsage()` connect `parseGoUsage` to `Model.js`, `model.test.js`?**
  _High betweenness centrality (0.015) - this node is a cross-community bridge._
- **Why does `stack_for()` connect `stack_for` to `project_scan.py`?**
  _High betweenness centrality (0.010) - this node is a cross-community bridge._