#!/usr/bin/env bash
# Lets GitHub send apps to the testers, without a stored key. Run it once in Google Cloud Shell.
#
# GitHub proves with a signed token which repository and branch a run belongs to. Google exchanges
# it for a pass of a few minutes, and only for the main branch of this one repository.
set -euo pipefail
PROJECT=learn-flutter-firebase-f262a
NUMBER=856027467237
REPOSITORY=1140472864 # GitHub's number of this repository: it stays when the name changes
ACCOUNT=github-release@$PROJECT.iam.gserviceaccount.com
gcloud config set project "$PROJECT" --quiet

gcloud services enable iam.googleapis.com iamcredentials.googleapis.com sts.googleapis.com \
  firebaseappdistribution.googleapis.com

gcloud iam service-accounts describe "$ACCOUNT" > /dev/null 2>&1 ||
  gcloud iam service-accounts create github-release --display-name "GitHub: send apps to testers"

pool=(--location global)
gcloud iam workload-identity-pools describe github "${pool[@]}" > /dev/null 2>&1 ||
  gcloud iam workload-identity-pools create github "${pool[@]}" --display-name GitHub
gcloud iam workload-identity-pools providers describe todo "${pool[@]}" --workload-identity-pool github > /dev/null 2>&1 ||
  gcloud iam workload-identity-pools providers create-oidc todo "${pool[@]}" --workload-identity-pool github \
    --issuer-uri https://token.actions.githubusercontent.com \
    --attribute-mapping "google.subject=assertion.sub,attribute.repository_id=assertion.repository_id" \
    --attribute-condition "assertion.repository_id == '$REPOSITORY' && assertion.ref == 'refs/heads/main'"

# A new account is not known everywhere at once, so try again for a minute.
retry() {
  for _ in 1 2 3 4 5 6; do "$@" > /dev/null && return; sleep 10; done
  return 1
}
# The account may send apps to testers, and nothing else ...
retry gcloud projects add-iam-policy-binding "$PROJECT" --condition None \
  --member "serviceAccount:$ACCOUNT" --role roles/firebaseappdistro.admin
# ... and only this repository may use it.
retry gcloud iam service-accounts add-iam-policy-binding "$ACCOUNT" --role roles/iam.workloadIdentityUser \
  --member "principalSet://iam.googleapis.com/projects/$NUMBER/locations/global/workloadIdentityPools/github/attribute.repository_id/$REPOSITORY"

echo "Done. GitHub can now send apps from main to the testers."
