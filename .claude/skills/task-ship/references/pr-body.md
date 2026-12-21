# Corps de la PR

En français, écrit par fichier (`method.md`, « GitHub »), puis relu avant l'envoi. Si l'écriture a échoué, arrête-toi : jamais le texte de l'issue à la place.

Les sections sont celles de `.github/pull_request_template.md`, dans le même ordre : le modèle fait foi pour la forme, ce fichier pour le contenu.

- `## Résumé`, que lit la synthèse hebdomadaire ;
- `## Preuves` : un tableau, une ligne par critère (critère, preuve), puis `local-checks.sh` et chaque relecture avec son résultat (constats corrigés, écartés avec leur raison, ou « aucun ») ; si « Tests d'acceptation » est rouge, les fichiers changés et l'accord de l'utilisateur ;
- `## Comment tester` ;
- `Closes #<n°>`, en dernière ligne du texte écrit (en session cloud, la plateforme ajoute son pied après).

Le sujet du titre de la PR est en français (`fix: …`) : il devient le commit de squash.
