# Labels

Issue forms apply only labels that exist on this repository. Confirmed with
`gh label list` on 11 December 2026:

| Label | Used by |
|-------|---------|
| `bug` | Bug report form |
| `enhancement` | Enhancement form |
| `good first issue` | Good first issue form, and newcomer tasks |
| `help wanted` | Good first issue form, and work that welcomes outside help |

Other labels already on the repository include `documentation`, `question`,
`oss`, `ai-ml`, `sandbox` and `resilience`. Re-check with `gh label list`
before adding a label to a form.

[`.github/labels.yml`](../.github/labels.yml) is the intended taxonomy. It is
**not** synced to GitHub, so forms must not set `kind/*`, `area/*`,
`priority/*` or `triage/needed`.

## Intended taxonomy (not on GitHub yet)

| Prefix | Meaning | Examples |
|--------|---------|----------|
| `area/*` | Which part of the repo | `area/mcp`, `area/charts`, `area/agents`, `area/submodules`, `area/ci` |
| `kind/*` | Type of work | `kind/bug`, `kind/feature`, `kind/docs`, `kind/dependencies` |
| `priority/*` | Urgency after triage | `priority/critical` … `priority/low` |
| `triage/needed` | For new issues, once this taxonomy is synced | |

`good first issue` and `help wanted` already exist. Ideas are in
[GOOD_FIRST_ISSUES.md](GOOD_FIRST_ISSUES.md).

## Syncing (maintainers)

Labels in `.github/labels.yml` are **not** created automatically. After review,
a maintainer can create them once, e.g.:

```bash
python3 - <<'PY' | sh
import yaml, shlex
for l in yaml.safe_load(open(".github/labels.yml")):
    print("gh label create {} --color {} --description {} --force".format(
        shlex.quote(l["name"]), l["color"], shlex.quote(l["description"])))
PY
```

## Seeding good first issues

[GOOD_FIRST_ISSUES.md](GOOD_FIRST_ISSUES.md) lists ideas. Turning them into
real issues (labelled `good first issue` and `help wanted`) is a maintainer
step — use the Good first issue form. Each issue should state the goal, the
files involved, and how to verify (`make …`).
