# GitHub operations

This guide covers the GitHub-side steps for publishing this repository as a public MIT-licensed project and accepting pull requests. GitHub UI labels can change; the repository files carry the contributor contract: [LICENSE](../LICENSE), [CONTRIBUTING.md](../CONTRIBUTING.md), [CODE_OF_CONDUCT.md](../CODE_OF_CONDUCT.md), [SECURITY.md](../SECURITY.md) and [.github/pull_request_template.md](../.github/pull_request_template.md).

## 1. Push local changes

Confirm the remote and branch, then push `main`:

```bash
git remote -v
git branch --show-current
git push origin main
```

The remote for this checkout is `git@github.com:LiuZhiDun/my-ai-pm.git`. If SSH authentication is not configured, use HTTPS or a personal access token in Git Credential Manager.

## 2. Make the repository public

1. Open the repository page on GitHub.
2. Go to **Settings -> General -> Danger Zone -> Change repository visibility**.
3. Choose **Make public**, type the repository name to confirm, and acknowledge the warnings.
4. Open the repository in a private browser window to confirm that it is readable without signing in.

The full git history becomes public. Run `bash scripts/preflight.sh` and check for secrets before switching visibility. See the [repository visibility documentation](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/managing-repository-settings/setting-repository-visibility).

## 3. Enable collaboration features

Under **Settings -> General -> Features**:

- Enable **Issues** for bug reports and proposals.
- Optionally enable **Discussions** and **Projects**.
- Pull requests are available on public repositories; contributors work from forks by default.

For an organization-owned repository, check **Settings -> General -> Features -> Forking** or the organization policy so members and outside collaborators can fork. For a personal repository, forking is allowed by default.

## 4. Configure Actions

Under **Settings -> Code and automation -> Actions -> General**:

- **Actions permissions**: allow GitHub Actions (the repository uses only `actions/checkout@v4`).
- **Workflow permissions**: keep the default read-only if you prefer least privilege; the release workflow explicitly requests `contents: write`. If the first release run fails at `gh release create` with HTTP 403, switch **Workflow permissions** to **Read and write permissions** and save.
- **Approval for running fork pull request workflows from contributors**: choose **Require approval for first-time contributors** or **Require approval for all external contributors** so workflows from forks wait for maintainer approval. This repository uses **Require approval for all external contributors**.
- Save the settings.

The release workflow uses the built-in `GITHUB_TOKEN`; no repository secrets need to be created. Workflow reference: [GitHub Actions documentation](https://docs.github.com/actions).

## 5. Protect `main`

Under **Settings -> Rules -> Rulesets -> New branch ruleset** (or **Settings -> Branches -> Add branch protection rule**):

1. Target the `main` branch.
2. Require a pull request before merging, with at least 1 approval.
3. Dismiss stale pull request approvals when new commits are pushed.
4. Require conversation resolution before merging.
5. Require status checks to pass before merging and add the `gates` status check after the CI workflow has run once on a pull request (the job name in `.github/workflows/ci.yml` is `gates`).
6. Block force pushes and deletions.

Keep the maintainer as the only bypass actor, or leave no bypass. See the [protected branches documentation](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches).

## 6. Contributor pull-request flow

1. Fork the repository on GitHub.
2. Clone the fork, create a feature branch, and make the change.
3. Run `bash scripts/preflight.sh` locally and commit with Conventional Commits.
4. Push the branch to the fork, then use **Compare & pull request** on GitHub.
5. Fill in `.github/pull_request_template.md` and open the pull request against `main`.
6. The `gates` job runs `bash gates/all.sh`; a maintainer reviews, requests changes if needed, and merges.

Fork pull requests receive a read-only `GITHUB_TOKEN` and no secrets. Do not switch the CI workflow to `pull_request_target` for untrusted code. See the [pull requests documentation](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/proposing-changes-to-your-work-with-pull-requests/about-pull-requests).

## 7. Tag-driven release flow

1. Follow the release stage: update `docs/releases/vX.Y.Z.md`, commit it on `main`, and push `main`.
2. Create and push an annotated tag on that commit:

```bash
git tag -a v0.5.0 -m "v0.5.0"
git push origin v0.5.0
```

3. `.github/workflows/release.yml` runs on the `v*` tag: checks out the commit, runs `bash scripts/preflight.sh`, then calls `scripts/publish-release.sh`.
4. The helper checks the tag format and `docs/releases/<tag>.md`, then creates the GitHub Release with `gh release create --verify-tag --notes-file ...` or updates an existing release with `gh release edit`.
5. Watch the **Actions** tab and the **Releases** page. Re-running the workflow on the same tag is safe because the helper updates the existing release.
6. To roll back, edit or delete the release in the GitHub UI; only delete or move a tag when necessary. See the [releases documentation](https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository).

## 8. Notes

- GitHub-hosted standard runners are free for public repositories.
- The release path uses only `actions/checkout@v4` and the preinstalled GitHub CLI (`gh`).
- `bash gates/all.sh` validates the workflow contract and runs the release helper offline with a stub `gh`; see `gates/check-workflows.sh`.
