# graphcore-internal-monorepo

One checkout for every graphcore-org repo. Each repo is cloned into this
directory as its own independent git repository, on whatever branch you like.

```sh
gh repo clone graphcore-org/graphcore-internal-monorepo
cd graphcore-internal-monorepo
./bootstrap.sh   # clone missing repos, fetch and fast-forward existing ones
./status.sh      # branch, ahead/behind, dirty count for each repo
```

`bootstrap.sh` fast-forwards a repo only when its branch tracks an upstream,
has no uncommitted changes, and has no local commits the upstream lacks.
Otherwise it prints `skip` with the reason and leaves the repo untouched; it
never merges, rebases, or stashes.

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

Requires the [GitHub CLI](https://cli.github.com/) authenticated with access to
graphcore-org.

## Repos

| Directory | Role |
|---|---|
| `graphcore/` | Kernel, distro, built-in apps, packaging. Publishes `graphcore-distro` (PyPI) and `@graphcore/*` (npm). |
| `toast/` | Wedding app built on GraphCore. Publishes images to `ghcr.io/graphcore-org/toast/*`. |
| `graphcore-services/` | Shared infrastructure images (Caddy, Keycloak). |
| `graphcore-deploy/` | Provider-agnostic deployment config. Pins app and service images by digest. |
| `graphcore-plugins/` | Claude Code and Codex plugins for GraphCore apps (public). |
| `passero-realty/` | Passero Realty built on GraphCore (`credemo` app). |
| `graphcore_v1/` | Original Django + React GraphCore. Lives at `apassero01/graphcore_v1`, not graphcore-org. |

Repos depend on each other through published package versions and image
digests, not source paths. To add a repo, append it to `repos.txt` (`owner/name` for a
repo outside graphcore-org) and run `./bootstrap.sh`.
