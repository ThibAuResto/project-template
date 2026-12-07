// Conventional Commits (CLAUDE.md, règles de travail §4) : feat, fix, chore, test, docs, ci…
// Vérifié par la CI sur les commits des PR et sur leur titre (le commit de squash).
export default {
  extends: ['@commitlint/config-conventional'],
  rules: {
    // Sujets en français : les noms propres et sigles (DA, PR, API) peuvent porter des capitales.
    'subject-case': [0],
    // Seul l'en-tête (type: sujet) est imposé. En squash, le corps du commit sur main
    // reprend les messages des commits de la PR : ses lignes peuvent être longues.
    'body-max-line-length': [0],
    'footer-max-line-length': [0],
    // Les titres Dependabot (paquet, versions, dossier, groupe) dépassent souvent 100 caractères ;
    // 150 leur laisse de la marge et borne encore les titres écrits à la main.
    'header-max-length': [2, 'always', 150],
  },
};
