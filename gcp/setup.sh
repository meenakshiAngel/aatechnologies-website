#!/usr/bin/env bash
# One-time setup. Run in Google Cloud Shell as an owner of the project.
# Lets this GitHub repository's main branch publish to Firebase Hosting, with no
# stored key. Safe to run again. It does not change the website.
set -euo pipefail

PROJECT_ID="${1:-aa-technologies-dc9c8}"
REPO="meenakshiAngel/aatechnologies-website"
POOL="github"
PROVIDER="aatechnologies-website"
SA="github-deployer@${PROJECT_ID}.iam.gserviceaccount.com"

echo "Setting up ${PROJECT_ID} for ${REPO}"
gcloud services enable iam.googleapis.com iamcredentials.googleapis.com \
  sts.googleapis.com cloudresourcemanager.googleapis.com \
  firebase.googleapis.com firebasehosting.googleapis.com --project "$PROJECT_ID"

gcloud iam service-accounts describe "$SA" --project "$PROJECT_ID" >/dev/null 2>&1 ||
  gcloud iam service-accounts create github-deployer --project "$PROJECT_ID" \
    --display-name "GitHub website deployer"

# A new service account can take a few seconds to become visible.
for try in 1 2 3 4 5 6; do
  gcloud iam service-accounts describe "$SA" --project "$PROJECT_ID" >/dev/null 2>&1 && break
  sleep 5
done

for role in roles/firebasehosting.admin roles/serviceusage.serviceUsageConsumer; do
  gcloud projects add-iam-policy-binding "$PROJECT_ID" \
    --member "serviceAccount:${SA}" --role "$role" --condition None >/dev/null
done

gcloud iam workload-identity-pools describe "$POOL" --project "$PROJECT_ID" --location global >/dev/null 2>&1 ||
  gcloud iam workload-identity-pools create "$POOL" --project "$PROJECT_ID" --location global \
    --display-name "GitHub"

gcloud iam workload-identity-pools providers describe "$PROVIDER" --project "$PROJECT_ID" \
  --location global --workload-identity-pool "$POOL" >/dev/null 2>&1 ||
  gcloud iam workload-identity-pools providers create-oidc "$PROVIDER" --project "$PROJECT_ID" \
    --location global --workload-identity-pool "$POOL" \
    --issuer-uri "https://token.actions.githubusercontent.com" \
    --attribute-mapping "google.subject=assertion.sub,attribute.repository=assertion.repository,attribute.ref=assertion.ref" \
    --attribute-condition "assertion.repository == '${REPO}' && assertion.ref == 'refs/heads/main'"

POOL_NAME="$(gcloud iam workload-identity-pools describe "$POOL" --project "$PROJECT_ID" --location global --format 'value(name)')"
gcloud iam service-accounts add-iam-policy-binding "$SA" --project "$PROJECT_ID" \
  --role roles/iam.workloadIdentityUser \
  --member "principalSet://iam.googleapis.com/${POOL_NAME}/attribute.repository/${REPO}" >/dev/null

echo
echo "Done. In GitHub, add this repository variable:"
echo "  Name:  GCP_WIF_PROVIDER"
echo "  Value: ${POOL_NAME}/providers/${PROVIDER}"
echo "Add it at https://github.com/${REPO}/settings/variables/actions/new"
