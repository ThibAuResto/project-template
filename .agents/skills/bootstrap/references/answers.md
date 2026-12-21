# `.template-answers.yml`

```yaml
template: <owner>/<repo du modèle>
params:
  PROJECT_SLUG: …
  # tous les paramètres, chaînes entre guillemets si elles contiennent « : » ou « # »
options:
  HAS_WEB_FRONT: true
  HAS_PERSONAL_DATA: false
  HAS_TEAM: true
exclude: []   # chemins du modèle que le projet refuse (un dossier finit par /)
```
