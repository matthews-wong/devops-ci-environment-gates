# Configuring GitHub Environments

The deploy workflow targets three GitHub environments. The deployment gates
are configured in GitHub — not in the workflow file — so a workflow change
alone cannot bypass a reviewer requirement.

## Creating the environments

Go to **Settings → Environments** in the repository and create:

| Environment | Protection rules |
|-------------|-----------------|
| `dev`       | None (automated) |
| `staging`   | Required reviewers: 1+ |
| `prod`      | Required reviewers: 1+, wait timer: 10 min |

For `staging` and `prod`, also set **Deployment branches** to `Selected
branches` → `main` so only code merged to main can deploy there.

## Deployment branch filter

The filter prevents a workflow on a feature branch from promoting to staging
or prod even if it references the environment name. Combined with CODEOWNERS
protecting the workflow file, this closes the bypass path.

## Wait timer

The `prod` wait timer gives the team a window to cancel an accidental
promotion without needing a reviewer standing by continuously. Ten minutes
is a reasonable default; adjust to match your change-freeze policy.

## OIDC federation (no stored secrets)

Each deployment job requests `id-token: write` so it can exchange the GitHub
OIDC token for short-lived cloud credentials. Configure the cloud-side trust:

**AWS:**
```
aws iam create-open-id-connect-provider \
  --url https://token.actions.githubusercontent.com \
  --thumbprint-list 6938fd4d98bab03faadb97b34396831e3780aea1
```

**GCP / Azure:** equivalent trust policies; see the official docs for each
provider. The workflow needs no stored `AWS_SECRET_ACCESS_KEY` or similar.

## Concurrency design

| Environment | `cancel-in-progress` | Reason |
|-------------|---------------------|--------|
| `dev`       | `true`              | A new push obsoletes the previous dev run |
| `staging`   | `false`             | A reviewer already approved; don't cancel |
| `prod`      | `false`             | Same; cancelling a prod deploy mid-flight is dangerous |

The `staging` and `prod` groups are keyed on `github.run_id` so each run
gets its own group and is never cancelled by an unrelated run.
