# Vérifications du code, par langage

`tools/ci/local-checks.sh` lance chaque `*.sh` de ce dossier, dans l'ordre alphabétique (préfixe
`10-`, `20-`… pour l'imposer). Un script par langage, ajouté par le skill `add-language`, avec
les mêmes commandes que son workflow `.github/workflows/ci-<langage>.yml`. Un script sort en
erreur pour faire échouer la vérification ; un outil absent hors du dev container se saute avec
un `AVERTISSEMENT : … ; la CI vérifiera.`

En session cloud, le hook Stop (`tools/claude/hooks/stop-checks.sh`) lance aussi ces scripts
avant que Claude s'arrête, 3 minutes au plus en tout : garde-les rapides, le lent reste à la CI.
