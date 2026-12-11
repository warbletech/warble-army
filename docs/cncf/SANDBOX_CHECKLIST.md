# CNCF Sandbox filing checklist — warble-flock (repo: warble-army)

Track readiness before opening https://github.com/cncf/sandbox/issues/new?template=application.yml

## Application package

| Item | Status | Location |
|------|--------|----------|
| Sandbox application draft | ✅ draft | [SANDBOX_APPLICATION.md](SANDBOX_APPLICATION.md) |
| CONTRIBUTING | ✅ | [CONTRIBUTING.md](CONTRIBUTING.md) |
| CODE_OF_CONDUCT | ✅ | [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) |
| SECURITY | ✅ | [SECURITY.md](SECURITY.md) |
| MAINTAINERS | ✅ seed | [MAINTAINERS.md](MAINTAINERS.md) |
| ADOPTERS | ✅ template | [ADOPTERS.md](ADOPTERS.md) |
| GOVERNANCE (project) | ✅ seed | [PROJECT_GOVERNANCE.md](PROJECT_GOVERNANCE.md) |
| License Apache-2.0 on primary repos | ✅ GitHub reports Apache-2.0 (11 December 2026) | fenward, thornward, thornward-demo, warble-army |
| Dependency license scan | ✅ summary in [SANDBOX_APPLICATION.md](SANDBOX_APPLICATION.md); re-run before filing |
| Trademark legal review (name) | ⬜ | Counsel |
| Contribution Agreement signatory | ⬜ | Warblecloud, LLC (see [SANDBOX_APPLICATION.md](SANDBOX_APPLICATION.md)) |
| TAG presentation / Day 0 GTR | ⬜ | TAG Operational Resilience; Distributed Agentic Systems initiative (TAG Workloads Foundation) |
| File issue on cncf/sandbox | ⬜ | After checklist green |

## Pre-flight technical

| Item | Status |
|------|--------|
| Public repos | ✅ fenward, thornward, thornward-demo, warble-army |
| Live demo MCP | ✅ https://mcp.warbleoss.org (read-only, 6 tools, `"cluster": false` on 11 December 2026) |
| 15-minute quickstart | ✅ [QUICKSTART.md](../../QUICKSTART.md) (PR #41 merged 7 December 2026) |
| GitHub release | ⚠️ [v0.1.0](https://github.com/warbletech/warble-army/releases/tag/v0.1.0) notes published 8 December 2026; no signed assets attached |
| Maintainers Company/Organization column | ✅ [MAINTAINERS.md](MAINTAINERS.md) |
| Helm CE chart | ✅ charts/starling-ex-ce |
| Speaking rules (not “CNCF project” yet) | ✅ GOVERNANCE.md |
| Adopters with real orgs | ⬜ need ≥1–3 named if possible |

## Public visibility

Verified with the GitHub API on 11 December 2026. Repos must stay **public** before filing.

| Repo | Public? |
|------|---------|
| warbletech/warble-army | ✅ public |
| warbletech/fenward | ✅ public |
| warbletech/thornward | ✅ public |
| warbletech/thornward-demo | ✅ public |
| warbletech/warbleoss.org | ✅ public |
| warbletech/community | ✅ public |
| warbletech/starling | ✅ public |

## After TOC acceptance (do not start early)

- [ ] Transfer trademarks / domains / GitHub orgs per CNCF  
- [ ] Landscape listing  
- [ ] LFX Insights  
- [ ] Onboarding template from cncf/sandbox  
- [ ] Community meetings + maintainers from multiple orgs  
- [ ] Consider [LFX Crowdfunding](https://docs.linuxfoundation.org/lfx/crowdfunding/apply-for-crowdfunding) (needs 100% OSS, multi-contributor, ~100+ stars)  

## Owners

| Role | Name | Contact |
|------|------|---------|
| Application lead | *TBD* | contact@warblecloud.com |
| Technical lead | *TBD* | |
| Legal / CA signatory | Avinash Patil | WarbleCloud, LLC (avinash@warblecloud.com) |
