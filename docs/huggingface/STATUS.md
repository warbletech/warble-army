# Issue #19 status: publish Avirka on Hugging Face

> Draft tracking page. Last checked: **2026-12-02**. Refs
> [#19](https://github.com/warbletech/warble-army/issues/19).

## Hugging Face today (public, unauthenticated read)

- `https://huggingface.co/api/models?search=avirka` returns **no models**.
- `warblecloud/avirka-api` and `warblecloud/avirka-llm` are **no longer publicly visible** (the
  model API returns 401, which Hugging Face uses for private or deleted repos). At the time the issue
  was opened (2026-10-27) they were public: a ~63 MB container tarball and an empty repo.
- `warblecloud` is a **user** account with 0 public models. It belongs to one org, `warblecloud-org`,
  which has 0 public models.
- No `avirka`, `warbleoss`, `frakma` or `warbletech` user or org exists on Hugging Face.

## Checklist

| # | Issue task | State | Done in this repo | Blocked on |
|---|------------|-------|-------------------|------------|
| 1 | Decide namespace and repo name | **Blocked** | Options written below | Maintainers: pick the org and repo id |
| 2 | Upload weights / LoRA as safetensors, pin `base_model` | **Blocked** | `base_model: google/gemma-4-E4B-it` pinned in the card draft | No adapter checkpoint has been promoted yet; upload needs HF write access and the eval gate |
| 3 | Model card | **Draft** | [`MODEL_CARD.draft.md`](MODEL_CARD.draft.md) | Training-data summary and final wording after task 2 |
| 4 | Licence + LICENSE/NOTICE | **Blocked** | Questions in [`LICENSE-NOTICE.draft.md`](LICENSE-NOTICE.draft.md); card says `license: other` / TBD | Counsel |
| 5 | Eval results as `model-index` | **Blocked** | Placeholder section in the card. No numbers: no promoted eval run exists yet | A real promoted eval run |
| 6 | Contributing guide | **Draft** | [`CONTRIBUTING-model.draft.md`](CONTRIBUTING-model.draft.md) | Goes live with the HF repo |
| 7 | Clean up `avirka-api` / `avirka-llm` | **Needs confirmation** | Nothing (no HF writes from this repo) | Account owner: confirm whether they were made private or deleted, and where the tarball now lives |
| 8 | Link from README, `docs/architecture.md`, avirka.ai | **Partly done** | README and architecture now have an Avirka / LLM provider section that says "not published yet" | Real HF link after task 2; avirka.ai is outside this repo |
| 9 | `LLM_PROVIDER=avirka` in Starling Lite | **Done** | Provider (from #28) now has a default served-model name, `AVIRKA_MODEL`, base-URL validation, and local-only tests | — |

## Namespace options (task 1)

| Option | Pros | Cons |
|--------|------|------|
| `warblecloud-org/<repo>` (existing org) | Already exists; an org, so several maintainers can be added | Name does not say Avirka; display name differs from the id |
| New `avirka` org | Matches the product and avirka.ai; free as of the check above | New org to create and staff |
| New `warbleoss` org | Matches the OSS community home | Mixes model and OSS tooling brands |
| `warblecloud/<repo>` (user account) | Was used before | A personal account; community PRs and maintainer access are harder |

Suggested repo id once an org is chosen: `<org>/avirka-en-1.0` for the Actor adapter, matching the
served-model alias `avirka-en`. The issue's earlier idea `avirka-act` also works. This is a proposal, not
a decision.

## Order of operations

1. Namespace decided (task 1) and counsel answers (task 4).
2. Eval gate promotes a real adapter, and its eval numbers are recorded (tasks 2 and 5).
3. Publish the card from `MODEL_CARD.draft.md` with real values, then the safetensors.
4. Replace the "not published" notes in README / architecture with the real link (task 8).
