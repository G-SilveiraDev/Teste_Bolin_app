# Bolin — imagem única: servidor Dart (API em memória) + app Flutter Web.
# Build:  docker build -t bolin .
# Rodar:  docker run -p 8080:8080 bolin   ->  http://localhost:8080

# 1) Build do app web
FROM ghcr.io/cirruslabs/flutter:stable AS web
WORKDIR /src
COPY packages ./packages
COPY flutter_bolin ./flutter_bolin
WORKDIR /src/flutter_bolin
RUN flutter pub get \
 && flutter build web --release --dart-define=BACKEND=http

# 2) Build do servidor (executável nativo)
FROM dart:stable AS server
WORKDIR /src
COPY packages ./packages
COPY server ./server
WORKDIR /src/server
RUN dart pub get \
 && mkdir -p build \
 && dart compile exe bin/server.dart -o build/server

# 3) Imagem final mínima
FROM scratch
COPY --from=server /runtime/ /
COPY --from=server /src/server/build/server /app/server
COPY --from=web /src/flutter_bolin/build/web /app/public
WORKDIR /app
ENV PUBLIC_DIR=/app/public
EXPOSE 8080
CMD ["/app/server"]
