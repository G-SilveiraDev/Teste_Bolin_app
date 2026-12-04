#!/usr/bin/env sh
# Gera o app web apontando para a API da mesma origem e copia para server/public.
set -e
cd "$(dirname "$0")/flutter_bolin"
flutter pub get
flutter build web --release --dart-define=BACKEND=http
rm -rf ../server/public
cp -r build/web ../server/public
echo "Pronto. Agora: cd server && dart pub get && dart run bin/server.dart"
