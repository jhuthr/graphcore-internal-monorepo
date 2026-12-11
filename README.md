# graphcore-internal-monorepo

One checkout for every graphcore-org repo. Each repo is cloned into this
directory as its own independent git repository, on whatever branch you like.

Requires the [GitHub CLI](https://cli.github.com/) (`gh`), logged in with
access to graphcore-org:

```sh
gh auth login
gh repo clone graphcore-org/graphcore-internal-monorepo
cd graphcore-internal-monorepo
./sync.sh        # clone missing repos, fetch and fast-forward existing ones
./status.sh      # branch, ahead/behind, dirty count for each repo
```

All GitHub access goes through `gh`: clones use `gh repo clone`, fetches use
`gh auth git-credential` as a per-command git credential helper (no global git
config changes), and access checks use `gh repo view`. No tokens or credentials
are stored in the scripts. `./sync.sh` checks first that `gh` is installed and
logged in, and exits with status 2 and a clear message if not.

Run `./sync.sh` whenever you want everything current; it is safe to run at any
time. It first updates this workspace repo and reruns itself, so a changed
`repos.txt` takes effect in the same run. Then, in parallel for each repo, it:

- clones the repo if it is missing (or skips it if you have no access);
- fetches with `--prune`;
- fast-forwards the default branch even when another branch is checked out;
- fast-forwards the checked-out branch when it tracks an upstream, has no
  uncommitted changes, and has no local commits the upstream lacks;
- reports branches whose upstream was deleted, usually because the PR merged.

Each line starts with what happened:

| Tag | Meaning |
|---|---|
| `clone` | Cloned a missing repo. |
| `pull` | Fast-forwarded a branch. |
| `ok` | Checked-out branch is up to date; shows commits waiting to push. |
| `skip` | Left a branch untouched, with the reason. |
| `gone` | Branch's upstream was deleted; switch off it or delete it yourself. |
| `skip` (`no access`) | A repo in `repos.txt` that your `gh` login cannot see; not an error. |
| `fail` | Fetch or clone failed; the script exits nonzero. |

`sync.sh` never merges, rebases, stashes, switches branches, or deletes
branches.

## GraphCore venv

`requirements.txt` pins the latest GraphCore release, for running the
`graphcore` CLI outside any one repo:

```sh
python3.13 -m venv .venv && .venv/bin/pip install -r requirements.txt
.venv/bin/graphcore --help
```

## VS Code

Open `graphcore.code-workspace` (File > Open Workspace from File). Each repo
appears as its own folder in the Explorer and its own repository in Source
Control. `git.autofetch` is on, so incoming commits show as `↓N` next to each
repo's branch in the status bar.

## Repos

| Directory | Role |
|---|---|
| `graphcore/` | Kernel, distro, built-in apps, packaging. Publishes `graphcore-distro` (PyPI) and `@graphcore/*` (npm). |
| `toast/` | Wedding app built on GraphCore. Publishes images to `ghcr.io/graphcore-org/toast/*`. |
| `graphcore-services/` | Shared infrastructure images (Caddy, Keycloak). |
| `graphcore-deploy/` | Provider-agnostic deployment config. Pins app and service images by digest. |
| `graphcore-plugins/` | Claude Code and Codex plugins for GraphCore apps (public). |
| `passero-realty/` | Passero Realty built on GraphCore (`credemo` app). |
| `terminus-estimator-gc/` | Terminus Painting's estimator built on GraphCore (`estimator` app). |
| `gc-product/` | gc, the workspace product built on GraphCore (`workspace` app). |
| `graphcore_v1/` | Original Django + React GraphCore. Lives at `apassero01/graphcore_v1`, not graphcore-org. |

Repos depend on each other through published package versions and image
digests, not source paths. To add a repo, append it to `repos.txt` (`owner/name` for a
repo outside graphcore-org) and run `./sync.sh`.
