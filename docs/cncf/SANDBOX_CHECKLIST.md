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
| License Apache-2.0 on primary repos | ⚠️ verify each repo has LICENSE | heron-ops, shrikeops, warble-army |
| Dependency license scan | ✅ summary in [SANDBOX_APPLICATION.md](SANDBOX_APPLICATION.md); re-run before filing |
| Trademark legal review (name) | ⬜ | Counsel |
| Contribution Agreement signatory | ⬜ | Warblecloud, LLC (see [SANDBOX_APPLICATION.md](SANDBOX_APPLICATION.md)) |
| TAG presentation / Day 0 GTR | ⬜ | TAG Operational Resilience; Distributed Agentic Systems initiative (TAG Workloads Foundation) |
| File issue on cncf/sandbox | ⬜ | After checklist green |

## Pre-flight technical

| Item | Status |
|------|--------|
| Public repos | ✅ heron-ops, shrikeops, warble-army |
| Live demo MCP | ✅ https://mcp.warbleoss.org (read-only, 5 tools, no cluster attached yet) |
| Helm CE chart | ✅ charts/starling-ex-ce |
| Speaking rules (not “CNCF project” yet) | ✅ GOVERNANCE.md |
| Adopters with real orgs | ⬜ need ≥1–3 named if possible |

## Public visibility (blocker)

Repos must be **public** before filing or claiming open source. Wave order: see monorepo `OSS_PORTFOLIO_ALIGNMENT.md`.

| Repo | Public? |
|------|---------|
| warbleoss.org | ⬜ private (review freeze — re-open after approval) |
| shrikeops-demo | ⬜ private (review freeze) |
| shrikeops | ⬜ private (review freeze) |
| heron-ops | ⬜ private (review freeze) |
| warble-army | ⬜ private (review freeze) |
| community | ⬜ private (review freeze) |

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
