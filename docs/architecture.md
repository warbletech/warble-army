# Architecture — Warble Flock

## Flock

```text
┌─────────────────────────────────────────────────────────────────┐
│          Warble Flock umbrella (repo: warble-army)              │
│  docs · mcp/tools · scripts · .githooks · .gitmodules           │
└────────────┬──────────────┬──────────────┬──────────────────────┘
             │ submodule    │ submodule    │ submodule
             ▼              ▼              ▼
        shrikeops      steadyhelm/      starling
        ShrikeOps      heron-ops       (release / SaaS)
        (scanner)      (Heron Ops MCP)
             │              │              │
             └──────┬───────┘              │
                    ▼                      │
            mcp/starling-lite              │
         (stable tool registry)            │
                    │                      │
         agents / IDE MCP clients          │
                    │                      │
                    └────── optional ──────┘
                         SaaS Starling
                      (warble-core private)
```

## Data plane

1. **Static path:** YAML/Helm → ShrikeOps → score + findings + remediation hints.
2. **Live path:** kubeconfig / in-cluster → SteadyHelm MCP → structured cluster text for LLMs.
3. **Agent path:** LLM issues `tools/call` → Starling Lite registry routes to scan or cluster backends → optional dry-run patch.

## LLM provider (Avirka)

The agent path's remediation step has a guarded LLM fallback, `propose_remediation_llm` in Starling Lite.
Deterministic rules run first; only if they have no fix does Starling Lite call the provider set by
`LLM_PROVIDER`:

| `LLM_PROVIDER` | Backend | Notes |
|----------------|---------|-------|
| unset | none | Fallback disabled (fail closed) |
| `vertex` | Gemini on Vertex AI | Default model `gemini-2.5-flash` |
| `openai` | OpenAI or any compatible API | Default model `gpt-4o-mini` |
| `ollama` | Local Ollama | No key |
| `avirka` | Self-hosted Avirka behind an OpenAI-compatible server (for example vLLM) | `AVIRKA_BASE_URL` + `AVIRKA_API_KEY` required; served model default `avirka-en:latest` |

```text
finding + manifest ──▶ rules ──fix?──▶ Proposal (generator=rules)
                         │ no
                         ▼
                 LLM_PROVIDER (vertex | openai | ollama | avirka)
                         ▼
   strict JSON ▶ denylist ▶ typed SMP apply ▶ ShrikeOps re-scan ▶ server dry-run (if cluster)
                         ▼
                 Proposal (generator=llm, dry_run=true), never auto-applied
```

**Avirka** is a small model family for Kubernetes/SRE remediation (base `google/gemma-4-E4B-it` + LoRA
specialists). The weights are **not on Hugging Face yet**, so there is no public model link; publishing is
tracked in issue #19 and [`docs/huggingface/STATUS.md`](huggingface/STATUS.md).

## Control plane (future agents)

```text
Incident / PR / chat
        → Planner
        → Scout   (SteadyHelm read tools)
        → Auditor (ShrikeOps)
        → Healer  (propose_remediation)
        → Critic  (Reflexion-style guardrails)
        → Apply   (only readwrite + allowlist)
```

## OSS vs commercial

| Capability | OSS (this flock) | Commercial |
|------------|------------------|------------|
| MCP cluster read/write | SteadyHelm | Multi-cluster mesh, SSO |
| Manifest scan | ShrikeOps CLI/server | Hosted API, history, GitHub App |
| Tool schemas | `mcp/tools/*` | Same schemas + proprietary tools |
| Auth | kubeconfig / SA | `starling login`, org billing |
| Remediation apply | Local dry-run / opt-in write | Fleet policy marketplace |

## Module identity note

- SteadyHelm Go module path: `github.com/warblecloud/steadyhelm` (historical).
- Git remotes use `github.com/warbletech/*`.
- Prefer **warbletech** for new public repos; document renames in MAINTAINING when unified.
