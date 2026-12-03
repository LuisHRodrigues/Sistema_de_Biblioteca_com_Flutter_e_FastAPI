# syntax=docker/dockerfile:1
# Etapa 1: compila o app para a web com a mesma versão de Flutter do projeto.
FROM debian:bookworm-slim AS build

RUN apt-get update \
 && apt-get install -y --no-install-recommends git curl unzip xz-utils ca-certificates \
 && rm -rf /var/lib/apt/lists/*

ARG FLUTTER_VERSION=3.50.1
RUN git clone --depth 1 --branch ${FLUTTER_VERSION} https://github.com/flutter/flutter.git /opt/flutter
ENV PATH="/opt/flutter/bin:${PATH}"
RUN flutter config --no-analytics --enable-web && flutter precache --web

WORKDIR /app
# Cache em duas camadas:
# 1. Camadas do Docker: o SDK e o `pub get` só rodam de novo quando o pubspec muda.
# 2. Cache do BuildKit no ~/.pub-cache: mesmo quando o pubspec muda, só baixa os pacotes novos.
#    O cache não vai para a imagem, então o build também precisa montá-lo.
COPY pubspec.yaml pubspec.lock ./
RUN --mount=type=cache,target=/root/.pub-cache flutter pub get --enforce-lockfile

COPY . .
# Endereço da API visto pelo navegador (não pelo container).
ARG API_URL=http://localhost:8000
RUN --mount=type=cache,target=/root/.pub-cache \
    flutter build web --release --dart-define=API_URL=${API_URL}

# Etapa 2: só os arquivos estáticos, servidos pelo nginx.
FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html
