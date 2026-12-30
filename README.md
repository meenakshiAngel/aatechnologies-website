# A.A Technologies website

The company website, in one self-contained file: `public/index.html`. Open it in a browser to view it. There is nothing to install or build.

## Before going live

- Add the email, phone and address in the `CONTACT` line near the end of `public/index.html`.
- Connect the contact form to an inbox. It currently prepares a message to copy and does not send it.
- Confirm that the AI services described on the page are ones the company offers.

## Publishing to Google Cloud

The site is hosted on Firebase Hosting in the project `aa-technologies-dc9c8`.

- Every change on `main` publishes a preview link, shown in the run's summary under **Actions**.
- To update the live website: **Actions** > **Deploy to Google Cloud** > **Run workflow** > choose **live**.
- To undo a live release: Firebase console > **Hosting** > release history > **Roll back**.

One-time setup, in Google Cloud Shell:

    git clone https://github.com/meenakshiAngel/aatechnologies-website
    bash aatechnologies-website/gcp/setup.sh

Then save the value it prints as the repository variable `GCP_WIF_PROVIDER`. It is not a secret.
