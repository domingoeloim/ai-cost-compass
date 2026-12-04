# AI Cost Compass

Plugin de barre Omarchy pour repérer les périodes moins chères de l’API DeepSeek, suivre les quotas OpenCode Go et copier des prompts adaptés aux projets de `~/Projects`.

## Ce que fait le plugin

- Affiche l’état de la tarification DeepSeek et la prochaine heure creuse en heure locale.
- Montre les tarifs publiés de DeepSeek V4.1 Flash et V4 Pro : entrée non cachée, cache hit et sortie. Les prix directs sont divisés par deux hors pointe.
- Distingue clairement le coût API direct de l’abonnement OpenCode Go : Go est un forfait fixe. Le panneau montre son quota restant depuis le relevé local d’Omarchy, sans lire ni stocker de clé API.
- Parcourt les dossiers de premier niveau de `~/Projects`, reconnaît quelques fichiers de manifeste et affiche les skills pertinents parmi Hermes, OpenCode, Claude Code et Codex.
- Génère deux extraits copiables en français : contexte à coller au début, puis consignes d’économie de tokens et de vérification à coller à la fin. Hermes et OpenCode sont sélectionnables.

L’analyse des projets est locale : elle lit les noms des dossiers et les marqueurs de stack jusqu’à deux niveaux, pas les fichiers source, les secrets, ni les prompts. Rien n’est envoyé sur le réseau. Le chemin peut être remplacé par `AI_COST_COMPASS_PROJECTS`.

## Tarifs et heures

La grille vérifiée le 4 décembre 2026 est tirée de la [page officielle DeepSeek Models & Pricing](https://api-docs.deepseek.com/quick_start/pricing/). Les pointes sont 01:00–04:00 et 06:00–10:00 UTC, du lundi au vendredi, sauf jours fériés chinois. Tous les autres créneaux sont hors pointe. Le panneau couvre les jours fériés chinois publiés pour 2026 et affiche les fenêtres d’origine en UTC ; le prochain créneau est converti avec le fuseau horaire local de la session.

Les tarifs peuvent changer. Le plugin n’appelle pas une API de facturation et marque donc la date de vérification plutôt que de prétendre fournir un tarif en direct. Le calendrier férié fourni s’arrête à 2026 ; il faudra l’actualiser pour les années suivantes.

OpenCode Go documente un forfait mensuel, des limites partagées 5 h / semaine / mois et un relevé d’usage. Les heures creuses DeepSeek sont donc présentées comme une économie API directe ; le panneau ne promet pas une économie monétaire sur le prix fixe Go. Voir [OpenCode Go](https://opencode.ai/docs/console/go).

## Développement

```bash
node tests/model.test.js
python3 -m unittest discover -s tests -p 'test_*.py'
python3 project_scan.py
```

Valider le plugin sans l’activer :

```bash
omarchy plugin validate .
```

## Installation manuelle (à lancer quand tu le décideras)

```bash
bash ./install.sh
```

Le script copie les fichiers dans `~/.config/omarchy/plugins/maeder.ai-cost-compass`, valide le manifeste, active le widget à droite et redémarre le shell. Cette étape reste volontairement séparée du développement.

## Sources

- [DeepSeek — Models & Pricing](https://api-docs.deepseek.com/quick_start/pricing/)
- [OpenCode — Go, limites et endpoint d’usage](https://opencode.ai/docs/console/go)
- [OpenCode Console — modèles Go](https://opencode.ai/console/go)
