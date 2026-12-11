# Roadmap

**Status: draft, for review by [@warble-tech](https://github.com/warble-tech).**

This is the public 6–12 month roadmap for the open-source tools in the
[`warble-army`](https://github.com/warbletech/warble-army) repository:
[Heron Ops](https://github.com/warbletech/heron-ops),
[ShrikeOps](https://github.com/warbletech/shrikeops), and Starling Lite.
A public project name is not final, so this document uses the repository
name and those component names.

This file is not a promise. It does not invent work, dates, or
commitments. Every item below is already tracked as a GitHub issue or
milestone, or is already described in this repository's docs. The only
dates mentioned are due dates that already exist on GitHub milestones;
those are tracking dates, not launch or filing promises.

The horizon is the next 6–12 months from 30 November 2026. Items with no
milestone date have no date here.

## What these tools do

In plain language: they give an AI agent a safe way to look at a
Kubernetes cluster, scan manifests and Helm charts, and propose a fix.
The default is read-only, and a proposed change is a dry-run until
someone allows it to be applied.

Commercial hosted products, private `warble-core`, billing, and FRAKMA
are out of scope. The `starling` release-channel repository has no
licence and is also out of the donated open-source scope.

## Already in place

These are already in the repository or in a linked public repo:

- The umbrella repository, with submodules, hooks, and a shared MCP tool
  registry.
- Heron Ops, the cluster MCP server (formerly SteadyHelm).
- Starling Lite, the facade that exposes scan, cluster, and remediate
  tools.
- The ShrikeOps scanner.
- A community-edition Helm chart at `charts/starling-ex-ce`.
- A public site at [warbleoss.org](https://warbleoss.org).
- A hosted MCP demo at [mcp.warbleoss.org](https://mcp.warbleoss.org).
  Making that demo authenticated, scan-only, and attached to a
  read-only cluster is still open work, listed below.
- Community process in [`warbletech/community`](https://github.com/warbletech/community):
  Discord, Office Hours, an RFC template, and a showcase folder.
- Contributing guides, a code of conduct, a security policy, and a
  good-first-issues index.
- A Reflexion actor/critic loop, still a scaffold.
- Guardrailed, dry-run LLM-assisted remediation, AI-workload scan
  rules, and eval-gated apply checks, landed as closed issues
  [#16](https://github.com/warbletech/warble-army/issues/16),
  [#17](https://github.com/warbletech/warble-army/issues/17), and
  [#18](https://github.com/warbletech/warble-army/issues/18).
- Per-project sandbox isolation, landed as closed issue
  [#20](https://github.com/warbletech/warble-army/issues/20).

## Next, already on milestones

The three milestones below already exist in this repository. Their due
dates are copied from GitHub and are tracking dates only.

### Safer public demo and resilience foundations

GitHub milestone: [M1 – Resilience foundations](https://github.com/warbletech/warble-army/milestone/1),
due 31 December 2026.

The milestone description already covers a kill switch and shadow
fallback, OPA on the live request path, secrets hygiene, control-plane
identity, and an authenticated public MCP demo.

Open work filed under this milestone today:

- Story: the public MCP demo is authenticated and scan-only
  ([#56](https://github.com/warbletech/warble-army/issues/56)).
- Auth on the public ingress
  ([#36](https://github.com/warbletech/warble-army/issues/36);
  also tracked as
  [warble-marketing#81](https://github.com/warbletech/warble-marketing/issues/81)).
- Attach a read-only demo cluster
  ([warble-marketing#80](https://github.com/warbletech/warble-marketing/issues/80)).
- Smoke-test the scan-only demo
  ([#51](https://github.com/warbletech/warble-army/issues/51)).

### Foundation submission readiness

GitHub milestone: [M2 – Foundation submission readiness: AAIF / CNCF / LF AI & Data](https://github.com/warbletech/warble-army/milestone/2),
due 28 February 2027.

The milestone description already covers tamper-evident audit evidence,
pre-emptive GitOps compliance, a signed supply chain, and GitOps as the
source of truth.

Open work filed under this milestone today:

- Make the Helm chart GHCR packages public, so an anonymous `helm pull`
  works
  ([#26](https://github.com/warbletech/warble-army/issues/26)).

Related checks already filed, not under the milestone:

- Pull the Starling Lite image from GHCR on the ops VM
  ([#49](https://github.com/warbletech/warble-army/issues/49)).
- Install the community-edition chart from GHCR on the ops VM
  ([#50](https://github.com/warbletech/warble-army/issues/50)).

A sandbox application draft lives in
[`docs/cncf/SANDBOX_APPLICATION.md`](docs/cncf/SANDBOX_APPLICATION.md).
It has not been filed. This roadmap does not set a filing date.

### Hardening

GitHub milestone: [M3 – Hardened GA](https://github.com/warbletech/warble-army/milestone/3),
due 31 March 2027.

The milestone description already covers production hardening: HA
cutover with backup and restore, plus observability and change
correlation. As of 30 November 2026, no issues are filed under this
milestone. The title is the milestone's existing name; it is not a
general-availability announcement.

## Later in the 6–12 month window, no dates

These items already appear in the README roadmap, in
[`docs/STARLING_EX_CE.md`](docs/STARLING_EX_CE.md), or in the sandbox
application draft on `main`. They have no milestone and no due date
here:

- A stable plugin / tool registry, and SARIF / GitHub Checks for
  ShrikeOps (README phases 5–6, and the mid-term notes in the sandbox
  draft).
- Higher-quality dry-run remediations, and documentation for Agent
  Gateway federation (near-term notes in the sandbox draft).
- Multi-cluster, read-only Heron Ops (mid-term notes in the sandbox
  draft).
- A first tagged open-source release, tracked as
  [warble-marketing#77](https://github.com/warbletech/warble-marketing/issues/77).
- Named adopters beyond Warble. The current list is
  [`docs/cncf/ADOPTERS.md`](docs/cncf/ADOPTERS.md); outside evaluators
  are tracked as
  [warble-marketing#84](https://github.com/warbletech/warble-marketing/issues/84).
- Maintainer, stewardship, and trademark questions that are still
  open, including the public project name
  ([warble-marketing#70](https://github.com/warbletech/warble-marketing/issues/70),
  [warble-marketing#71](https://github.com/warbletech/warble-marketing/issues/71),
  [warble-marketing#72](https://github.com/warbletech/warble-marketing/issues/72)).
- Optional separate release tracks for the community edition and the
  commercial product (`docs/STARLING_EX_CE.md`, Phase C).

Also open in this repository, and not given a date here:

- Publish the Avirka model on Hugging Face
  ([#19](https://github.com/warbletech/warble-army/issues/19)).

If the project is accepted by a foundation, maintainership and this
roadmap would move under that foundation's governance, with Warble as
one contributor. That path is planned in the existing drafts; it is
not accepted today, and this document does not call the project a
foundation project.

## How this document is updated

- Suggest a change by opening an issue or a pull request.
- New public commitments need a tracked issue or milestone first, then
  a change to this file.
- This draft should be reviewed by @warble-tech before it is treated as
  the public roadmap.

