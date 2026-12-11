# Contributing to warble-flock

Thanks for contributing to **warble-flock** (the Warble Flock umbrella, Fenward, Thornward, and Starling Lite).

## Code of Conduct

All participation is governed by [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).

## Where to contribute

| Area | Repository |
|------|------------|
| Umbrella, MCP registry, Helm CE, docs | [warbletech/warble-army](https://github.com/warbletech/warble-army) |
| Fenward (cluster MCP) | [warbletech/fenward](https://github.com/warbletech/fenward) |
| Thornward scanner | [warbletech/thornward](https://github.com/warbletech/thornward) |
| Scanner demos | [warbletech/thornward-demo](https://github.com/warbletech/thornward-demo) |

In this umbrella checkout the submodule directories are still `heron-ops/`, `shrikeops/` and `shrikeops-demo/`. The GitHub repositories in the table are the current names. See [docs/FENWARD_THORNWARD_RENAME.md](../FENWARD_THORNWARD_RENAME.md).

## Development setup (Warble Flock umbrella)

```bash
git clone --recurse-submodules https://github.com/warbletech/warble-army.git
cd warble-army
./scripts/install-hooks.sh
make fenward
make starling-lite
make registry
```

## Pull requests

1. Open an issue for large changes (design first).  
2. Use [Conventional Commits](https://www.conventionalcommits.org/) (`feat:`, `fix:`, `docs:`).  
3. Keep PRs focused; include tests where applicable.  
4. Sign off every commit (DCO, below) — `git commit -s`.  
5. Fill in the [PR template](../../.github/PULL_REQUEST_TEMPLATE.md) (submodule-bump and safety checklists).  
6. Forks get green CI without org secrets: `check.yml` runs on GitHub-hosted runners for forks and fork PRs (see [docs/CI.md](../CI.md)).

## Good first issues

Issues labeled `good first issue` are small, self-contained tasks written for first-time
contributors. Filter this repository's issues by that label to find them. Issues also labeled
`help wanted` are ones where maintainers especially welcome outside help.

Ideas for first contributions: [docs/GOOD_FIRST_ISSUES.md](../GOOD_FIRST_ISSUES.md).

**Picking one up**

1. Comment on the issue to claim it. A maintainer will assign it to you. If there is no update in
   two weeks, we may offer it to someone else.
2. Fork the repository and create a focused branch from the default branch.
3. Make the change, and run the checks in the issue's "How to verify locally" section.
4. Open a pull request that links the issue (`Fixes #<number>`). Use a
   [Conventional Commits](https://www.conventionalcommits.org/) title (`docs:`, `fix:`, `feat:`).
5. Sign off every commit (`git commit -s`, see the DCO section below).

Stuck? Ask in the issue thread. Questions are welcome, and nobody will mind.

**Writing one (maintainers)**

A good first issue:

- takes a newcomer a few hours at most, and is a single, focused pull request;
- names the files to open first and, where possible, a similar change to copy from;
- says what "done" looks like as a checklist;
- gives the exact commands to verify the change locally;
- needs no private infrastructure, credentials or unresolved design decisions.

Use the **Good first issue** form (`.github/ISSUE_TEMPLATE/good_first_issue.yml`) so every
issue has the same shape. Remove the label if a task turns out to need more context than a
newcomer should have to find.

## Proposing an enhancement

Have an idea for a new capability or an improvement to an existing one?

1. Search existing issues first.
2. Open an issue with the **Enhancement** form. Start with the problem or use case, then the
   behavior you propose and the alternatives you considered.
3. Keep each issue to one capability. Large ideas are easier to land as a tracking issue plus
   small follow-up issues.
4. Wait for maintainer feedback on the design before writing a large pull request. Small
   changes can go straight to a pull request.

Maintainers triage enhancements against this repository's README and ROADMAP.md (where one
exists), and decide whether and when to accept them. Opening an issue does not guarantee it will
be accepted. Once the design is agreed, we may label it `help wanted`, or `good first issue` if it
is newcomer-sized.

Security problems are never filed as issues. Follow SECURITY.md to report them privately.

All contributions are licensed under Apache-2.0 (see LICENSE).

## Developer Certificate of Origin (DCO)

All contributions are made under the [Developer Certificate of Origin 1.1](https://developercertificate.org/).
By adding a `Signed-off-by` trailer you certify that you wrote the change or
otherwise have the right to submit it under the project's license
(Apache-2.0 unless noted).

```bash
git commit -s -m "fix(charts): drop privileged securityContext"
# trailer added: Signed-off-by: Your Name <you@example.com>
```

The name/email must match the commit author. The `dco` workflow checks every
commit in a PR. Forgot? Fix your branch with
`git rebase --signoff origin/main && git push --force-with-lease`.

## Labels & releases

- Label taxonomy: [docs/LABELS.md](../LABELS.md)
- Release process / changelog: [docs/RELEASING.md](../RELEASING.md), [CHANGELOG.md](../../CHANGELOG.md)

## Security

Report vulnerabilities privately via [SECURITY.md](SECURITY.md) — do not open public issues for exploitable bugs.

## Maintainers

See [MAINTAINERS.md](MAINTAINERS.md).

## CNCF

This project is preparing a CNCF Sandbox application. See [SANDBOX_APPLICATION.md](SANDBOX_APPLICATION.md). Until the TOC accepts it and the Contribution Agreement is signed, Warblecloud, LLC stewards the project. Do not describe it as a CNCF project, or as donated or contributed to the CNCF or the Linux Foundation.
