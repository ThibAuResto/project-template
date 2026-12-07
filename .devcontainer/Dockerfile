# Project dev container (docs/adr/0002-devcontainer.md): the shared tooling and Chrome for documents
# and slides. Each language of the project adds its toolchain here (skill add-language).
# Versions are pinned here. CI reads bun and uv from this file (tools/ci/pinned-version.sh); other tools
# repeated in .github/workflows/ are kept equal, checked by tools/ci/check-versions.sh.
# Debian, not Ubuntu: its `chromium` package is a real one (Ubuntu's is a snap), for arm64.
# Images pinned by tag and digest, bumped by Dependabot (docker ecosystem). Dependabot only
# rewrites FROM lines, so tools come from named stages, not `COPY --from=<image>`.
FROM oven/bun:1.4.5@sha256:3aa040e5445efa09d75bb428a64ba50db13e2b3ac9b6b0c7f145615f62b2ee18 AS bun
FROM node:24.22.3-bookworm-slim@sha256:873f586f3794f52281bd039bf02c048a0be08fde619338f9941bad1eb6b34530 AS node
FROM ghcr.io/astral-sh/uv:0.13.13@sha256:b22461f453ec935bce4a4c3f81f6a0b108868936a28d19ba268187a561bb27af AS uv

FROM mcr.microsoft.com/devcontainers/base:bookworm@sha256:06701e75787b0b948709e803f95b42cabf37607b1c308c57471d6f0252149d87

COPY --from=bun /usr/local/bin/bun /usr/local/bin/bun
# node: some CLIs (commitlint) start with `#!/usr/bin/env node`; packages still go through bun.
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=uv /uv /uvx /usr/local/bin/

# python3 and perl: used by the support build scripts. uv: runs zizmor and semgrep (uvx), like CI.
# Browser for headless PDF and screenshots (packages/design/kits/*/build-*.sh): Google Chrome
# on amd64, like CI (it has no arm64 build); Debian's Chromium elsewhere (Apple Silicon).
RUN apt-get update \
 && apt-get install -y --no-install-recommends python3 perl ca-certificates wget fonts-liberation xz-utils \
 && if [ "$(dpkg --print-architecture)" = amd64 ]; then \
      wget -qO /tmp/chrome.deb https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb \
      && apt-get install -y --no-install-recommends /tmp/chrome.deb && rm /tmp/chrome.deb; \
    else \
      apt-get install -y --no-install-recommends chromium; \
    fi \
 && rm -rf /var/lib/apt/lists/* \
 && ln -s /usr/local/bin/bun /usr/local/bin/bunx

# shellcheck: the official binary, same version and checksums as CI (SHELLCHECK_VERSION in ci.yml).
ARG SHELLCHECK_VERSION=0.12.0
RUN case "$(dpkg --print-architecture)" in \
      amd64) arch=x86_64 sum=28827970d4166f58329182a0593f506ea54b40e34f18414ff43392baff9dc754 ;; \
      arm64) arch=aarch64 sum=ce1d8583a588c1065afc6808ee2d80746d463228323281e625300b3c5df35491 ;; \
      *) echo "shellcheck: unsupported architecture" >&2; exit 1 ;; \
    esac \
 && wget -qO /tmp/sc.tar.xz "https://github.com/koalaman/shellcheck/releases/download/v${SHELLCHECK_VERSION}/shellcheck-v${SHELLCHECK_VERSION}.linux.${arch}.tar.xz" \
 && echo "${sum}  /tmp/sc.tar.xz" | sha256sum -c - \
 && tar -xJf /tmp/sc.tar.xz -C /tmp \
 && install "/tmp/shellcheck-v${SHELLCHECK_VERSION}/shellcheck" /usr/local/bin/shellcheck \
 && rm -rf /tmp/sc.tar.xz "/tmp/shellcheck-v${SHELLCHECK_VERSION}"

# actionlint (workflow syntax) and Trivy (vulnerabilities, misconfigurations): official binaries,
# same versions and checksums as CI (ACTIONLINT_VERSION in ci.yml, TRIVY_VERSION in security.yml).
# zizmor needs no install: `uvx zizmor@<version>`, like semgrep.
ARG ACTIONLINT_VERSION=1.7.12
ARG TRIVY_VERSION=0.77.0
RUN case "$(dpkg --print-architecture)" in \
      amd64) al=amd64 alsum=8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8 \
             tv=64bit tvsum=c9504e6ff8184b91e8e7266c84ad8538f76347f1e5488e07cb083855883cd9a6 ;; \
      arm64) al=arm64 alsum=325e971b6ba9bfa504672e29be93c24981eeb1c07576d730e9f7c8805afff0c6 \
             tv=ARM64 tvsum=fd74c0251b136a68532f1cdbe38c3a52c2da1b4f11b0b81f643babfbc36ca595 ;; \
      *) echo "actionlint, trivy: unsupported architecture" >&2; exit 1 ;; \
    esac \
 && wget -qO /tmp/al.tar.gz "https://github.com/rhysd/actionlint/releases/download/v${ACTIONLINT_VERSION}/actionlint_${ACTIONLINT_VERSION}_linux_${al}.tar.gz" \
 && echo "${alsum}  /tmp/al.tar.gz" | sha256sum -c - \
 && tar -xzf /tmp/al.tar.gz -C /usr/local/bin actionlint \
 && wget -qO /tmp/tv.tar.gz "https://github.com/aquasecurity/trivy/releases/download/v${TRIVY_VERSION}/trivy_${TRIVY_VERSION}_Linux-${tv}.tar.gz" \
 && echo "${tvsum}  /tmp/tv.tar.gz" | sha256sum -c - \
 && tar -xzf /tmp/tv.tar.gz -C /usr/local/bin trivy \
 && rm /tmp/al.tar.gz /tmp/tv.tar.gz

# Chrome's sandbox needs user namespaces that Docker blocks by default: the build scripts
# read $CHROME_BIN (not $BROWSER, which VS Code terminals override), pointing to this wrapper.
RUN b="$(command -v google-chrome || command -v chromium)" \
 && printf '#!/bin/sh\nexec %s --no-sandbox "$@"\n' "$b" > /usr/local/bin/chrome-headless \
 && chmod +x /usr/local/bin/chrome-headless

ENV CHROME_BIN=/usr/local/bin/chrome-headless \
    UV_LINK_MODE=copy

# Not root at run time (Trivy DS-0002); devcontainer.json already uses vscode as remoteUser.
USER vscode
