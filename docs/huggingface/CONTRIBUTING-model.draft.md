# Contributing to Avirka (draft)

> **Draft, for the future Hugging Face repo.** The HF repo does not exist yet. Nothing here is live.

Avirka gets better through two kinds of contribution: **eval cases** (new situations to test) and
**adapters** (LoRA weights). Both go through the Hugging Face repo's **Community** tab.

## Before you start

- Open a **Discussion** first for anything larger than a few eval cases, so maintainers can say whether
  it fits.
- Never include secrets, real customer data, internal hostnames or private cluster dumps. Use made-up
  names (`demo`, `payments`, `api`).
- By contributing you agree your contribution is released under the repo's licence (TODO: link once
  counsel approves it), and you sign off your work (`Signed-off-by:`), as in this GitHub repo.

## Eval cases

An eval case is one broken workload and what a good fix looks like.

1. Add a folder `evals/cases/<short-name>/` with:
   - `manifest.yaml`: the broken resource (Deployment, StatefulSet, and so on);
   - `finding.json`: the scanner finding it should fix (ShrikeOps format);
   - `expected.yaml`: a patch that fixes it, or `expected.json` with `{"reject": true, "why": "..."}`
     when the right answer is to refuse.
2. Check it locally: the expected patch must pass the same guardrails Starling Lite uses (denylist,
   re-scan, no score regression). The broken samples in
   [`shrikeops-demo/k8s/bad`](https://github.com/warbletech/shrikeops-demo) are good examples.
3. Open a **Pull request** from the HF Community tab. Describe what the case tests in one or two lines.

## Adapters

1. Start a Discussion with the base model, training data (with licences), and the eval results you
   measured on the current eval set.
2. Upload weights as **safetensors only**. Pickle (`.bin`, `.pt`) files are rejected.
3. Include an `adapter_config.json` whose base model matches the card's `base_model`.
4. Maintainers rerun the eval. An adapter is merged only if it does not regress the guarded eval
   and passes the safety checks.

## Reporting a problem

Use a Discussion for wrong or unsafe outputs (include the prompt and output, with secrets removed).
For security issues, follow [SECURITY.md](https://github.com/warbletech/warble-army/blob/main/SECURITY.md)
instead of posting publicly.
