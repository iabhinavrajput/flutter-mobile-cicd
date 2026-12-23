#!/usr/bin/env bash
# Makes the key that signs the releases, once, and helps to put it into GitHub (on a Mac).
# Nothing secret is printed: each value goes to the clipboard.
#
# KEEP A COPY of the folder below. Android accepts an update only from the same key: without it,
# users would have to delete the app and install it anew.
set -euo pipefail
DIR=~/.android-signing/todo
SECRETS=https://github.com/iabhinavrajput/flutter-mobile-cicd/settings/secrets/actions/new

KEYTOOL=$(command -v keytool || true)
if ! "${KEYTOOL:-false}" -help >/dev/null 2>&1; then # a Mac has a keytool that only asks for Java
  KEYTOOL="/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool"
fi

umask 077 # readable only for you
if [[ -e $DIR/release.jks ]]; then
  echo "The key exists already: $DIR"
else
  mkdir -p "$DIR"
  openssl rand -hex 24 | tr -d '\n' > "$DIR/password"
  "$KEYTOOL" -genkeypair -keystore "$DIR/release.jks" -storetype PKCS12 -storepass:file "$DIR/password" \
    -alias release -keyalg RSA -keysize 4096 -validity 10000 -dname "CN=Todo" 2>/dev/null
  echo "Key made: $DIR"
fi

give() { # name, file
  pbcopy < "$2"
  echo
  echo "$SECRETS"
  echo "  Name:    $1"
  echo "  Secret:  press Cmd+V (it is in the clipboard now), then \"Add secret\""
  read -rp "Press Enter when that is done "
}
base64 < "$DIR/release.jks" | tr -d '\n' > "$DIR/release.jks.base64"
give ANDROID_KEYSTORE_BASE64 "$DIR/release.jks.base64"
give ANDROID_KEYSTORE_PASSWORD "$DIR/password"
rm "$DIR/release.jks.base64"
pbcopy < /dev/null
echo "Done. The clipboard is empty again. Now copy $DIR to a safe place."
