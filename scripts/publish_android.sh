#!/bin/sh
set -eu

cd "$(dirname "$0")/.."

app_directory=apps/kokonotsu
apk_path="$app_directory/build/app/outputs/flutter-apk/app-release.apk"
key_properties="${KOKONOTSU_ANDROID_KEY_PROPERTIES:-$HOME/.config/kokonotsu/android-key.properties}"
created_status=201

if [ -z "${KOKONOTSU_SERVER_URL:-}" ] || [ -z "${KOKONOTSU_TOKEN:-}" ]; then
  echo "Définir KOKONOTSU_SERVER_URL et KOKONOTSU_TOKEN (un token d'API)." >&2
  exit 1
fi

if [ ! -f "$key_properties" ]; then
  echo "Clé de signature introuvable : $key_properties" >&2
  echo "Sans elle, le téléphone refuserait la mise à jour." >&2
  exit 1
fi

version=$(sed -n 's/^version: *//p' "$app_directory/pubspec.yaml")
version_name=${version%%+*}
build_number=${version##*+}
if [ "$version_name" = "$version" ]; then
  echo "La version de pubspec.yaml doit avoir la forme 1.2.3+4, trouvé : $version" >&2
  exit 1
fi

echo "Construction de Kokonotsu $version_name ($build_number)"
(cd "$app_directory" && flutter build apk --release --target-platform android-arm64)

echo "Envoi au serveur $KOKONOTSU_SERVER_URL"
response_file=$(mktemp)
trap 'rm -f "$response_file"' EXIT
status=$(curl --silent --show-error --output "$response_file" --write-out '%{http_code}' \
  --request PUT \
  --header "Authorization: Bearer $KOKONOTSU_TOKEN" \
  --header "Content-Type: application/vnd.android.package-archive" \
  --data-binary "@$apk_path" \
  "$KOKONOTSU_SERVER_URL/app/android?version=$version_name&build=$build_number")

if [ "$status" != "$created_status" ]; then
  echo "Le serveur a refusé l'APK ($status) : $(cat "$response_file")" >&2
  exit 1
fi
echo "Publié : les téléphones verront la version $version_name dans Réglages."
