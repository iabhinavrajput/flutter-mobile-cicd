#!/usr/bin/env bash
# Gives a finished APK to the testers through Firebase App Distribution.
#   ACCESS_TOKEN=... scripts/distribute.sh <apk> <notes>
set -euo pipefail
APK=$1
NOTES=$2
API=${API:-https://firebaseappdistribution.googleapis.com}
# Both are public: they are also in google-services.json
APP=projects/856027467237/apps/1:856027467237:android:1c8e255a1c47df8140b30c
GROUP=testers

call() { # method, address, more for curl
  local answer
  answer=$(curl -sS --fail-with-body --max-time 300 -X "$1" "$API/$2" -H "Authorization: Bearer $ACCESS_TOKEN" "${@:3}") ||
    { printf 'Firebase refused %s %s\n%s\n' "$1" "$2" "$answer" >&2; return 1; }
  printf %s "$answer"
}

RESULT=$(call POST "upload/v1/$APP/releases:upload" -H "X-Goog-Upload-Protocol: raw" \
  -H "X-Goog-Upload-File-Name: app.apk" -H "Content-Type: application/octet-stream" --data-binary "@$APK")

# Firebase first looks into the app, which takes a while.
for ((try = 0; try < 60; try++)); do
  [[ $(jq -r '.done // false' <<< "$RESULT") != true ]] || break
  sleep "${WAIT:-5}"
  RESULT=$(call GET "v1/$(jq -r .name <<< "$RESULT")")
done
RELEASE=$(jq -r '.response.release.name // empty' <<< "$RESULT")
[[ -n $RELEASE ]] || { echo "No release came out of the upload: $(jq -c '.error // .' <<< "$RESULT")" >&2; exit 1; }

call PATCH "v1/$RELEASE?updateMask=release_notes.text" -H "Content-Type: application/json" \
  -d "$(jq -n --arg text "$NOTES" '{releaseNotes: {text: $text}}')" > /dev/null
call POST "v1/$RELEASE:distribute" -H "Content-Type: application/json" \
  -d "$(jq -n --arg group "$GROUP" '{groupAliases: [$group]}')" > /dev/null

SUMMARY="Sent to the testers: $(jq -r '.response.release | "\(.displayVersion) (\(.buildVersion))"' <<< "$RESULT")"
echo "$SUMMARY"
[[ -z ${GITHUB_STEP_SUMMARY:-} ]] || echo "$SUMMARY" >> "$GITHUB_STEP_SUMMARY"
