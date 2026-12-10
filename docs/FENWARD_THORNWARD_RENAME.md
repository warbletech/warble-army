# Rename: Heron Ops → Fenward, ShrikeOps → Thornward

**Status:** decided on 4 December 2026. The GitHub repositories are already renamed:

| Before | After |
|---|---|
| `warbletech/heron-ops` (Heron Ops; SteadyHelm before that) | [`warbletech/fenward`](https://github.com/warbletech/fenward) |
| `warbletech/shrikeops` (ShrikeOps) | [`warbletech/thornward`](https://github.com/warbletech/thornward) |
| `warbletech/shrikeops-demo` | [`warbletech/thornward-demo`](https://github.com/warbletech/thornward-demo) |

GitHub redirects the old web and clone URLs. Go module paths and GHCR packages are **not** redirected.

Why: "Shrike Ops" is an existing company, and the CNCF pre-review flagged naming conflicts. The new names had no matching USPTO records and were free on npm, PyPI, crates.io, Homebrew, Docker Hub and the CNCF landscape at the time of screening.

## Rename PRs in the product repos

- Fenward: https://github.com/warbletech/fenward/pull/19. Changes the module `github.com/warbletech/fenward`, the binary `fenward` (with a `heron-ops` alias in the image) and the metrics namespace `fenward_*`.
- Thornward: https://github.com/warbletech/thornward/pull/24. Changes the module `github.com/warbletech/thornward/scanner`, the binaries `thornward` and `thornward-scanner`, the Rego package `thornward.security` and the env var `THORNWARD_NO_BANNER`.
- Thornward demo: https://github.com/warbletech/thornward-demo/pull/8

## Done in this repository (this PR)

- `.gitmodules` URLs point at the new repositories. The submodule **paths** are unchanged.
- `make fenward` builds `bin/fenward`. `make heron-ops` and `make steadyhelm` still work and create `bin/heron-ops` and `bin/steadyhelm` symlinks.
- New logos are in `brand/fenward/` and `brand/thornward/`. The legacy logos stay until all links move.
- README names and links.

After pulling, run `git submodule sync` so your local checkout picks up the new URLs.

## Left on purpose (do after the product PRs merge)

These steps depend on the new module paths, so they can only happen once the submodules are bumped past the rename commits:

1. Move the submodule paths: `git mv heron-ops fenward`, `git mv shrikeops thornward`, `git mv shrikeops-demo thornward-demo`.
2. `mcp/starling-lite/go.mod`: change the `require` and `replace` entries to `github.com/warbletech/fenward => ../../fenward` and `github.com/warbletech/thornward/scanner => ../../thornward/scanner`, then update the imports in `mcp/starling-lite/internal/**`.
3. Workflows: update `check.yml`, `publish-starling-lite.yml`, `deploy-starling-lite.yml` and `release.yml`, including their path filters, cache keys, `bin/heron-ops` and the `shrikeops-demo/...` manifest paths.
4. Scripts: update `scripts/submodules.sh`, `scripts/release/build-artifacts.sh`, `scripts/sync-warble-ci-pat-from-gcp.sh` and `scripts/ci/starling-lite-smoke.py`.
5. Deploy files: update `deploy/agentgateway/Dockerfile.starling-lite`, `deploy/optional/railway/Dockerfile` and `railway.toml`, then rename `mcp/config/heron-ops.example.json`.
6. Repo config: update `.github/CODEOWNERS`, `.github/labels.yml`, the bug report form and the PR template.
7. Docs: update `docs/BRAND.md`, `docs/architecture.md` and the other prose mentions. The Sandbox application draft in `docs/cncf/` is covered by its own PR.
8. Metrics: Prometheus queries and dashboards that use `heron_ops_*` must switch to `fenward_*`.
