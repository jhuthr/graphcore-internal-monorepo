# graphcore-internal-monorepo

One checkout for every graphcore-org repo. Each repo is cloned into this
directory as its own independent git repository, on whatever branch you like.

```sh
gh repo clone graphcore-org/graphcore-internal-monorepo
cd graphcore-internal-monorepo
./bootstrap.sh   # clone missing repos, fetch existing ones
./status.sh      # branch, ahead/behind, dirty count for each repo
```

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

Repos depend on each other through published package versions and image
digests, not source paths. To add a repo, append it to `repos.txt` and run
`./bootstrap.sh`.
