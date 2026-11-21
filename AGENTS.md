# graphcore-internal-monorepo

Workspace of independent graphcore-org repositories. This repo tracks only the
workspace files; each subdirectory listed in `repos.txt` is its own git
repository with its own branches, history, and pull requests. Run git commands
inside the repo you are changing, and read that repo's `AGENTS.md` before
working in it.

| Directory | Role |
|---|---|
| [`graphcore/`](graphcore/) | Kernel, distro, built-in apps, packaging. |
| [`toast/`](toast/) | Wedding app built on GraphCore. |
| [`graphcore-services/`](graphcore-services/) | Shared infrastructure images (Caddy, Keycloak). |
| [`graphcore-deploy/`](graphcore-deploy/) | Deployment config; pins images by digest. |
| [`graphcore-plugins/`](graphcore-plugins/) | Claude Code and Codex plugins (public repo). |
| [`passero-realty/`](passero-realty/) | Passero Realty built on GraphCore (`credemo` app). |
| [`terminus-estimator-gc/`](terminus-estimator-gc/) | Terminus Painting's estimator built on GraphCore (`estimator` app). |
| [`gc-product/`](gc-product/) | gc, the workspace product built on GraphCore (`workspace` app). |
| [`graphcore_v1/`](graphcore_v1/) | Original Django + React GraphCore (`apassero01/graphcore_v1`). |

Cross-repo dependencies go through published artifacts: `toast` pins
`graphcore-distro` and `@graphcore/react` versions, and `graphcore-deploy` pins
`toast` and `graphcore-services` images by digest. A change spanning repos is
one pull request per repo, released in dependency order.
