#!/usr/bin/env bash
# Looks into a finished APK: is it the version that was asked for, and who signed it?
#   scripts/check-apk.sh <apk> <build number>
# With ANDROID_KEYSTORE set, a build that carries Android's public debug key is refused.
set -euo pipefail
APK=$1
BUILD=$2
# The newest build tools that are installed
TOOLS=$(find "${ANDROID_HOME:?}/build-tools" -mindepth 1 -maxdepth 1 | sort -V | tail -1)

NAME=$(sed -n 's/^version: *\([0-9.]*\).*/\1/p' pubspec.yaml)
FOUND=$("$TOOLS/aapt2" dump badging "$APK" | sed -n "s/^package:.*versionCode='\([^']*\)' versionName='\([^']*\)'.*/\2 (\1)/p")
[[ $FOUND == "$NAME ($BUILD)" ]] || { echo "Version $FOUND, expected $NAME ($BUILD)" >&2; exit 1; }

SIGNER=$("$TOOLS/apksigner" verify --print-certs "$APK" | sed -n 's/^.*certificate DN: //p' | head -1)
[[ -n $SIGNER ]] || { echo "Not signed" >&2; exit 1; }
if [[ -n ${ANDROID_KEYSTORE:-} && $SIGNER == *"Android Debug"* ]]; then
  echo "Signed with the debug key, although a release key was given" >&2
  exit 1
fi

SUMMARY="Version $FOUND, $(($(wc -c < "$APK") / 1048576)) MB, signed by: $SIGNER"
echo "$SUMMARY"
[[ -z ${GITHUB_STEP_SUMMARY:-} ]] || echo "$SUMMARY" >> "$GITHUB_STEP_SUMMARY"
