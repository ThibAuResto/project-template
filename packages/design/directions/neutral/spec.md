# DA neutre (par défaut)

La direction artistique livrée avec le modèle de projet. Elle n'a **aucun parti pris** : elle sert à faire tourner les kits (documents, présentations, maquette) tant que le projet n'a pas choisi la sienne avec le skill `da`. Elle n'est pas faite pour un produit qui sort.

- **Typographie** : Inter (texte), Source Serif 4 (titres), IBM Plex Mono (données), via Google Fonts.
- **Couleurs** : gris neutres, un bleu d'accent, les couleurs d'état habituelles (`ok`, `ko`, `partial`) ; contrastes AA sur fond clair et sombre.
- **Tokens** : les noms que lisent les kits (`--bg`, `--text`, `--accent`, `--font-*`, `--fs-*`, `--sp-*`…). Toute DA du projet garde ces noms.
- **Classe racine** : `.neutral` (le nom du dossier), remplacée par `.doc` dans les documents.
