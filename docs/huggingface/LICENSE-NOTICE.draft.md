# Licence and NOTICE notes (draft, for counsel)

> **This is not a licence, and nothing here is final.** No licence has been chosen for Avirka weights.
> These are the questions to answer before any upload. Until then the card says `license: other`
> with a TODO.

## Facts collected

- Planned base: [`google/gemma-4-E4B-it`](https://huggingface.co/google/gemma-4-E4B-it). Project notes
  record the Gemma 4 base as **Apache-2.0**; the issue text refers to the **Gemma terms of use**.
  Counsel should confirm which terms apply to this exact base model and revision.
- Release form: LoRA adapters (safetensors), possibly merged weights later.
- This GitHub repo's code is Apache-2.0 ([`LICENSE`](../../LICENSE)); that does not by itself cover
  model weights.
- "Avirka" is a trademark of Frakma, Inc.

## Questions for counsel

1. Which licence for the adapters (and any merged weights), and is it compatible with the base model's
   terms? Do downstream use restrictions from the base terms have to be passed on?
2. Training data: is every fine-tune dataset's licence compatible with publishing weights (including
   any synthetic data generated with a third-party model whose terms limit training use)?
3. Contents of the NOTICE file: base model attribution, dataset attributions, trademark line.
4. Contributor terms for HF community PRs (DCO sign-off as in this repo, or a CLA).
5. Is a gated repo (access request) needed, or can it be fully public?

## NOTICE skeleton (fill after counsel)

```text
Avirka-EN (TODO version)
Copyright TODO Frakma, Inc.

This model is a fine-tune / adapter of google/gemma-4-E4B-it, used under TODO(terms).
TODO: dataset attributions.
"Avirka" is a trademark of Frakma, Inc.
```
