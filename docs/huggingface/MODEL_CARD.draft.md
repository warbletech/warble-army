---
language:
  - en
license: other                       # TODO(counsel): final licence id
license_name: TODO-pending-counsel   # TODO(counsel)
license_link: LICENSE                # TODO: add LICENSE + NOTICE files to the HF repo
base_model: google/gemma-4-E4B-it
base_model_relation: adapter         # TODO: "adapter" for LoRA-only, "finetune" for merged weights
library_name: peft                   # TODO: "peft" for LoRA adapters, "transformers" for merged weights
pipeline_tag: text-generation
tags:
  - kubernetes
  - security
  - mcp
  - lora
  - sre
  - avirka
# model-index: TODO. Add only after a promoted eval run, for example:
# model-index:
#   - name: TODO-org/TODO-repo
#     results:
#       - task:
#           type: text-generation
#           name: Kubernetes remediation (guarded)
#         dataset:
#           type: TODO-dataset-id
#           name: TODO
#         metrics:
#           - type: TODO-metric-id
#             name: TODO
#             value: TODO   # real number from the promoted run only
---

<!--
DRAFT model card for the Hugging Face repo README.md. NOT PUBLISHED.
Fill every TODO and remove this comment before upload. Do not upload until:
  - the namespace is decided (STATUS.md task 1),
  - counsel has approved the licence (LICENSE-NOTICE.draft.md),
  - a promoted adapter and its real eval run exist.
Never put a score in model-index that does not come from a promoted eval run.
-->

# Avirka-EN (TODO: final repo name)

> **Status: TODO.** Replace with the release version and date.

Avirka-EN is a small language model tuned to draft **Kubernetes remediations and agent actions** for SRE
incident loops. It is a LoRA adapter on top of
[`google/gemma-4-E4B-it`](https://huggingface.co/google/gemma-4-E4B-it). It is **not** a general
chatbot.

## Intended use

- Drafting a fix for a failing or insecure Kubernetes workload, for example a strategic-merge patch
  that adds a `securityContext`, from a manifest and a scanner finding.
- Proposing the next agent action (which read-only tool to call) in an MCP-based agent loop.
- Running inside your own boundary behind an OpenAI-compatible server (for example vLLM), called by
  tools such as Starling Lite with `LLM_PROVIDER=avirka`.

**Always behind guardrails.** Treat the output as untrusted. The reference caller, Starling Lite's
`propose_remediation_llm`, accepts a patch only after strict JSON parsing, a field denylist, a scanner
re-scan with no score regression, and (when a cluster is available) a server-side dry-run. Nothing is
applied automatically.

## Out of scope

- Applying changes to a cluster without review or without a dry-run.
- Security decisions with no human in the loop.
- General chat, code generation outside Kubernetes manifests, or legal, medical or financial advice.

## Limitations

- Small model: it can produce plausible but wrong patches, miss context from other resources, or
  propose fixes that break the workload's behaviour.
- Trained mostly on English and on common Kubernetes resource kinds. Custom resources and unusual
  controllers are weak spots.
- Knowledge stops at the training data cutoff (TODO). Newer API versions may be missing.
- TODO: add limitations found by the eval run.

## Training data

TODO: summarise the fine-tune data and its licences before release. The base model's pretraining data
is described on the base model's own card.

| Dataset | Licence | Use |
|---------|---------|-----|
| [RCAEval](https://github.com/phamquiluan/RCAEval) | MIT | Selected; TODO confirm whether it is in the released adapter |
| Synthetic remediation examples | TODO | TODO: source and licence |

## Bias, risks and safety

- Remediations can weaken security if used without checks. Keep the denylist and re-scan gates on.
- The model may repeat insecure patterns that are common in public manifests.
- Prompts may contain cluster data. Run the model inside your boundary, and do not send secrets.
- TODO: red-team and prompt-injection results from the eval run.

## Evaluation

TODO: no public scores yet. Results go here (and in `model-index` above) only from a promoted eval run,
compared against the base model on the same dataset version.

## How to use

TODO: fill in once weights exist. Sketch for serving with vLLM and calling from Starling Lite:

```bash
# serve (TODO: real repo id)
vllm serve google/gemma-4-E4B-it --enable-lora \
  --lora-modules avirka-en=TODO-org/TODO-repo --served-model-name avirka-en:latest

# call from Starling Lite
export LLM_PROVIDER=avirka AVIRKA_BASE_URL=http://127.0.0.1:8000/v1 AVIRKA_API_KEY=...
```

## Contributing

See CONTRIBUTING.md in this repo (draft:
[`CONTRIBUTING-model.draft.md`](https://github.com/warbletech/warble-army/blob/main/docs/huggingface/CONTRIBUTING-model.draft.md)).

## Licence

TODO(counsel). The base model stays under its own upstream terms.

## Trademark

**Avirka** is a trademark of Frakma, Inc.
