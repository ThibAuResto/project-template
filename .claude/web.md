# Front web (option du modèle : HAS_WEB_FRONT)

Ce fichier vient du modèle de projet et se met à jour avec lui : **ne le modifie pas dans le projet**. Il n'existe que si le projet a un front web ; `CLAUDE.md` l'importe.

## Règles
1. **Plateforme, puis lib, puis code maison** : pour une UI ou une logique côté navigateur, une API native d'abord (`<dialog>`, popover, anchor positioning, container queries, view transitions, `:user-invalid`…), sinon une lib populaire et maintenue qui vaut la dépendance, et du code maison seulement si rien ne convient. Le plan dit ce que tu as trouvé. Les API du web changent plus vite que ta mémoire : vérifie avec `modern-web-guidance` avant d'écrire.
2. **Support navigateur** : **Baseline Widely available** sans fallback ; *Newly available* permis avec détection et dégradation propre, sans polyfill lourd. La cible (desktop, mobile) est dans `docs/01-product.md`.
3. **Accessibilité et i18n** ne se retirent jamais pour faire court.

## Outils
- `modern-web-guidance` : `bunx modern-web-guidance@1.0.2 search "<2-5 mots>"`, puis `retrieve "…"` ; `legacy-scan <chemin>` pour auditer du code existant. Le hook `allow-web-guidance.sh` n'autorise sans demande que ces formes exactes (`search`, `retrieve`, `list`, `legacy-scan`, arguments sans caractère spécial), à cette version, lancées depuis le dossier du projet (via WSL : sa distribution et son dossier).
- Navigateur (ouvrir l'app, cliquer, lire la console, capturer) : `playwright-cli`, lancé avec `bunx @playwright/cli@0.1.25 <commande>` (le skill écrit `playwright-cli <commande>`), jamais installé globalement ; pas de serveur MCP navigateur (« Buts » de `method.md`).
- Finition UI, animations, interactions : `emil-design-eng`. Ses autres skills (`animate`, `choreograph`, `gestures`, `review-animations`…) ne sont pas installés par défaut : s'il en faut un, propose de l'installer (`SOURCES.md`) plutôt que de faire sans.
