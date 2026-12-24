# devops-ci-environment-gates

GitHub Actions deployment environment gates: a reference showing how to wire
protected environments, required reviewers, and promotion guards into a CI/CD
pipeline so code flows through dev → staging → prod only when it should.

## What it demonstrates

- **Environment protection rules** — required reviewers, deployment branch
  filters, and wait timers declared alongside the workflow that uses them.
- **Promotion workflow** — a single workflow file that builds once, then
  deploys sequentially to `dev`, `staging`, and `prod`; each deployment job
  targets a named GitHub environment so protection rules apply.
- **Concurrency groups per environment** — a new push cancels an in-flight
  `dev` deployment but never a `staging` or `prod` one already under review.
- **Least-privilege permissions** — a restrictive top-level `permissions` block
  with only `contents: read`; deployment jobs add `id-token: write` for
  OIDC-based cloud auth (no stored secrets).
- **SHA-pinned third-party actions** — all `uses:` lines reference a full
  commit SHA with the human-readable version in a comment.
- **Rollback workflow** — a manual `workflow_dispatch` that redeploys a
  previous SHA through the same environment gates, so a rollback cannot skip
  a reviewer that a forward deploy would require.

## Repository layout

```
.github/
  workflows/
    deploy.yml          # build + promote through dev/staging/prod
    pr-checks.yml       # lint and test on every pull request
    rollback.yml        # manual rollback to any SHA, same gates apply
  CODEOWNERS            # protect workflow files
  dependabot.yml        # weekly updates for pinned action SHAs
docs/
  environments.md       # how to configure GitHub environment settings
scripts/
  validate.sh           # run actionlint locally
Makefile                # validate target
```

## Validation

```bash
make validate           # requires actionlint (auto-downloaded)
```

`validate.sh` downloads a pinned `actionlint` binary into `~/.local/bin` on
first run and validates every workflow under `.github/workflows/`.

## Environment setup

See [`docs/environments.md`](docs/environments.md) for the GitHub UI steps to
create the `dev`, `staging`, and `prod` environments and configure:

- Required reviewers for `staging` and `prod`
- Deployment branch filter (`main` only for `staging`/`prod`)
- Wait timer (optional) on `prod`

These settings live in GitHub, not in the repository, so they cannot be
bypassed by a workflow change alone.
