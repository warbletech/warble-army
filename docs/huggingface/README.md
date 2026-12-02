# Avirka on Hugging Face (drafts)

> **Draft. Nothing here is published.** Avirka weights are **not** on Hugging Face yet, there is no
> public model id to download, and no licence has been chosen. These files are in-repo drafts for
> [issue #19](https://github.com/warbletech/warble-army/issues/19). They become real only after the
> namespace decision, a promoted checkpoint, and legal review.

**Avirka** is a small model family for Kubernetes / SRE remediation loops: it drafts a fix, and the
caller's guardrails decide whether the fix is safe. Today's planned base is
[`google/gemma-4-E4B-it`](https://huggingface.co/google/gemma-4-E4B-it) (about 4.5B effective
parameters) plus LoRA specialists.

| File | What it is |
|------|------------|
| [`STATUS.md`](STATUS.md) | Checklist for issue #19: what is done in this repo, what is blocked, and who decides |
| [`MODEL_CARD.draft.md`](MODEL_CARD.draft.md) | Model card template (HF `README.md`) with YAML front matter placeholders |
| [`CONTRIBUTING-model.draft.md`](CONTRIBUTING-model.draft.md) | How people will contribute eval cases and adapters through HF community PRs and discussions |
| [`LICENSE-NOTICE.draft.md`](LICENSE-NOTICE.draft.md) | Licence and NOTICE questions for counsel. **Not a licence** |

## Using Avirka from Starling Lite today

Starling Lite can already call an Avirka endpoint you host yourself, for the guarded
`propose_remediation_llm` fallback. It speaks the OpenAI-compatible chat-completions API (for example
vLLM's OpenAI server):

```bash
export LLM_PROVIDER=avirka
export AVIRKA_BASE_URL=https://avirka.example.com/v1        # your endpoint, ends at /v1
export AVIRKA_API_KEY=...                                  # from your secret store, never commit it
# optional: served model name, default avirka-en:latest
export AVIRKA_MODEL=avirka-en:latest
./bin/starling-lite --mode=readonly --transport=stdio --registry=mcp/tools/registry.json
```

See [`mcp/starling-lite/README.md`](../../mcp/starling-lite/README.md#propose_remediation_llm-guarded-llm-fallback)
for every variable and for the guardrails that apply to all LLM output (Avirka included).
