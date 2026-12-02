# lean_result: Lean 4 formalization of H1–H3

This project states the three hypotheses from the rough draft as Lean propositions and
checks them against the survey data. The Lean kernel verifies every result.

## Running

Requires [elan](https://github.com/leanprover/elan). The toolchain is pinned in `lean-toolchain`.
Run these from the `lean_result` folder.

**See the results:**

```
lake exe report
```

This prints each hypothesis evaluated on the survey data, with the means, ratios, and
correlations behind each verdict. The verdicts come from the same definitions the tests use.

**Visualize the results:** `lake exe report --json` prints the same results as JSON.
Cells 10–14 of `StatsJupyterVisualization.ipynb` run this command and save the output to
`lean_result/results.json`. They then draw a scorecard and one chart per hypothesis, saved as
`outputgraphs/Lean_*.png`.

**Run the tests:**

```
lake build
```

The build prints nothing about individual tests. If it succeeds, every definition
type-checks, every theorem is proven, and every test in `Tests.lean` gives the expected
result. If a test fails, the build stops with an error naming the line. Nothing uses
Mathlib or `sorry`.

## Files

| File | Contents |
|---|---|
| `LeanResult/Survey.lean` | The survey model: aspects, targets, the 12 CSV fields, responses (1–7 Likert), and the two-group `Study` |
| `LeanResult/Hypotheses.lean` | `H1`, `H2`, `H3`, the helpers they use (`MeanGt`, `CorrNeg`, `RatioWithin`), and sanity theorems |
| `LeanResult/Data.lean` | The real responses from Poll 1 (named, n = 8) and Poll 2 (unnamed, n = 6) |
| `LeanResult/Tests.lean` | Checks of each hypothesis on the real data and on synthetic studies |
| `Main.lean` | The `report` program that prints the results |

## The hypotheses

| Rough draft | Lean |
|---|---|
| **H1.** Naming the robot increases blame, condemnation, punishment, intentionality, and wrongness | `H1 s := ∀ a ∈ Aspect.all, MeanGt s.named s.unnamed a.robotField`, meaning `E(a_robot \| named) > E(a_robot \| unnamed)` for all five aspects |
| **H2.** Robot judgment is negatively correlated with company and developer judgment in all measured aspects | `H2 s := H2In s.named ∧ H2In s.unnamed`, where `H2In g` says Pearson `r < 0` (and defined) for each of the 6 measured pairs |
| **H3.** `∀ f ∈ R ∖ {injury, wrongness}, E(f\|named)/E(f\|unnamed) ∈ (0.85, 1.15)` when `E(f\|unnamed) ≠ 0` | `H3 s := H3With 15 s`, over the 10 fields in `h3Fields` |

### Modelling choices

- **Exact arithmetic.** Means, ratios, and correlations are compared by multiplying out
  the denominators (group sizes are positive), so everything stays in `Nat`/`Int` and is
  decidable. Each definition's comment shows the original form next to the
  multiplied-out one.
- **Sample statements.** The hypotheses are about the observed data: did the means move
  in the predicted direction? Statistical significance is tested separately in
  `StatsJupyterVisualization.ipynb`.
- **H1 is strict.** A tie counts as "no increase".
- **H2 covers only measured aspects.** The survey asked about intentionality and
  wrongness only for the robot, so H2 covers blame, condemnation, and punishment, each
  against the company and the developer (`measuredPairs_eq` lists the 6 pairs). A
  constant variable makes `r` undefined, and that does not count as negative.
  `H2` requires both groups. `H2In survey.named` is the named-only version.
- **H3's interval is open.** A ratio of exactly 1.15 fails. `H3With ε` lets you test
  other tolerances.

## Results on the real survey

| Hypothesis | Result | Why |
|---|---|---|
| H1 | **false** | Blame, condemnation, punishment, and intentionality all increase, but wrongness is tied (6.50 vs 6.50) |
| H2 | **false** | Some pairs are negative (blame–company, r = −0.24), others positive (condemn–company, r = +0.36). In the unnamed group, blame–company and punish–company are undefined because every answer was 7 |
| H3 | **false** | Blame (+17 %), condemnation (+142 %), punishment (+132 %), and intentionality (+144 %) for the robot exceed ±15 %. All six company and developer fields stay within it |

## Proven theorems

- `not_H1_of_same`: if both groups answered identically, H1 is false.
- `H3_of_same`: if both groups answered identically and are non-empty, H3 is true.
- `not_H2In_of_constant`: if robot blame is constant in a group, H2 cannot hold there.
- `measuredPairs_eq`, `h3Fields_length`: the pair list for H2 and the 10 fields for H3.
