---
paths:
  - "**/Dockerfile*"
  - "**/*.Dockerfile"
  - "**/.dockerignore"
  - "**/compose*.y*ml"
---
# Écrire un Dockerfile (dev container ou image de l'app)

Trois buts : **aucun secret dedans**, **reconstructions rapides**, **pas de root**.

1. **Aucun secret dans l'image** : un jeton de build passe par `RUN --mount=type=secret,id=…`
   (`docker build --secret id=…,src=…`), jamais par `ARG`, `ENV` ni `COPY` : il resterait dans une couche.
   Un `.dockerignore` à côté de chaque contexte de build : `.git/`, `.env*`, journaux, résultats de tests,
   réglages d'éditeur, `node_modules/`.
2. **Reconstructions rapides** : copier d'abord les fichiers de dépendances (lockfile compris) et les installer,
   puis le code ; un changement de code ne réinstalle alors rien. Go : `go.mod go.sum` puis `go mod download` ;
   JS : `package.json bun.lock` puis `bun install --frozen-lockfile` (jamais npm) ; Python : `pyproject.toml uv.lock`
   puis `uv sync --frozen`. Cache BuildKit sur les dépendances (`RUN --mount=type=cache,target=…`).
   apt : `--no-install-recommends`, seulement ce qui sert, et `rm -rf /var/lib/apt/lists/*` dans le même `RUN`.
3. **Image finale minimale** (image de l'app) : multi-stage ; l'étape finale ne garde que le runtime et l'app
   (`scratch` ou `distroless` pour un binaire statique, une variante `-slim` sinon). `CMD` et `ENTRYPOINT` en
   forme tableau (`["/server"]`) : sans shell (`scratch` n'en a pas), et les signaux arrivent à l'app.
4. **Pas de root** : un `USER` non root en fin de fichier (`65532:65532` sur `scratch`, `nonroot` sur distroless,
   ou l'utilisateur que l'image fournit : `node`, `vscode`…). Trivy le contrôle (DS-0002).
5. **Images épinglées** par tag et digest (`image:1.2.3@sha256:…`) et suivies par Dependabot
   (`package-ecosystem: docker` dans `.github/dependabot.yml`). Dependabot ne réécrit que les lignes `FROM` :
   un outil pris dans une autre image passe par une étape nommée (`FROM image:1.2.3@sha256:… AS outil`, puis
   `COPY --from=outil`), pas par `COPY --from=image:1.2.3`. Un workflow qui a besoin de la version la lit
   avec `tools/ci/pinned-version.sh <outil>`, sans la réécrire (c'est le cas de bun et uv). `NOM_VERSION`
   dans un workflow ne reste que pour un outil hors Dependabot (`ARG`) : il se monte des deux côtés, et
   `tools/ci/check-versions.sh` le vérifie.

## Exemple : un serveur HTTP en Go

```dockerfile
# Remplacer <digest> par le vrai (Dependabot le tient ensuite à jour).
FROM golang:1.23@sha256:<digest> AS build
WORKDIR /app
# dépendances d'abord : cette couche reste en cache tant que go.mod et go.sum ne changent pas
COPY go.mod go.sum ./
RUN --mount=type=cache,target=/go/pkg/mod go mod download
# module privé : RUN --mount=type=secret,id=netrc,target=/root/.netrc go mod download
COPY . .
RUN --mount=type=cache,target=/go/pkg/mod --mount=type=cache,target=/root/.cache/go-build \
    CGO_ENABLED=0 go build -o /server .

FROM scratch
COPY --from=build /etc/ssl/certs /etc/ssl/certs
COPY --from=build /server /server
USER 65532:65532
CMD ["/server"]
```

`.dockerignore` qui va avec :

```
.git/
.env*
logs/
test-results/
.vscode/
.idea/
*.log
```

Node ou Python suivent le même plan, avec pour étape finale le runtime seul (`node:<v>-slim` avec `USER node`,
`python:<v>-slim` avec un utilisateur créé) et l'app.
