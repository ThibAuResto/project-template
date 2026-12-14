# Front web (option du modèle : HAS_WEB_FRONT)

Ce fichier vient du modèle de projet et se met à jour avec lui : **ne le modifie pas dans le projet**. Il n'existe que si le projet a un front web ; `CLAUDE.md` l'importe.

## Règles
1. **Plateforme, puis lib, puis code maison** : pour toute UI ou logique côté navigateur, d'abord `modern-web-guidance` (API natives : `<dialog>`, popover, anchor positioning, container queries, view transitions, `:user-invalid`…). Sinon, une lib populaire (maintenue, bien téléchargée) qui vaut la dépendance. Dis ce que tu as trouvé dans le plan ; recode seulement si rien ne convient.
2. **Support navigateur** : **Baseline Widely available** sans fallback ; une fonctionnalité *Newly available* est permise avec détection et dégradation propre, sans polyfill lourd. La cible précise (desktop, mobile) est dans `docs/01-product.md`.
3. **Accessibilité et i18n** ne se retirent jamais pour faire court.

## Hook
`allow-web-guidance.sh` autorise sans demande les seules formes exactes de `modern-web-guidance` (`search "…"`, `retrieve "…"`, `list`, `legacy-scan <chemin>`, arguments sans caractère spécial), uniquement pour la version épinglée (`1.0.2`, celle du skill), et en direct seulement depuis le dossier du projet ; via WSL, seulement dans la distribution et le dossier du projet. Rien d'autre.

## Skills
| Situation | Skill |
|---|---|
| HTML, CSS ou JS côté client (composant, formulaire, accessibilité, perf, dates, sécurité) | `modern-web-guidance` **en premier**, avant d'écrire le code (`bunx modern-web-guidance@1.0.2 search "<2-5 mots>"` puis `retrieve`) |
| Ouvrir l'app dans un navigateur, cliquer, lire la console, capturer une page | `playwright-cli`, lancé avec `bunx @playwright/cli@0.1.25 <commande>` (le skill écrit `playwright-cli <commande>`), jamais d'installation globale ; pas de serveur MCP navigateur (« Buts » de `method.md`) |
| Moderniser du code existant (audit large, sans composant précis) | `modern-web-guidance` en mode `legacy-scan` |
| Finition UI, animations, interactions | `emil-design-eng` ; les autres skills d'Emil (`animate`, `choreograph`, `gestures`, `review-animations`…) ne sont pas installés par défaut : s'il en faut un et qu'il manque, propose de l'installer (`SOURCES.md`) plutôt que de faire sans |
