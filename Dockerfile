# syntax=docker/dockerfile:1

FROM docker.io/library/node:24-bookworm-slim AS build
WORKDIR /app

RUN npm install --no-save --no-package-lock \
    honkit@8.1.0 \
    gitbook-plugin-hints@1.0.2

COPY docs ./docs
RUN <<'EOF'
set -eu
cat > docs/book.json <<'JSON'
{
  "title": "Assembly for the SNES",
  "plugins": ["hints"],
  "pluginsConfig": {
    "hints": {
      "warning": "fa fa-exclamation-circle"
    }
  },
  "styles": {
    "website": "styles/website.css"
  }
}
JSON
mkdir -p docs/styles
cat > docs/styles/website.css <<'CSS'
/* gitbook-plugin-hints 1.0.2 does not define GitBook's warning style. */
.alert-undefined {
    color: #8a6d3b;
    background-color: #fcf8e3;
    border-color: #faebcc;
}
CSS
npx honkit build docs /app/public
EOF

FROM docker.io/library/nginx:alpine
COPY --from=build /app/public /usr/share/nginx/html

EXPOSE 80
