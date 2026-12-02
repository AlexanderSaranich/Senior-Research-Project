import LeanResult.Hypotheses
import LeanResult.Data

/-!
# Tests

Every `example` is checked by the Lean kernel with `decide`, so `lake build` fails if any
expected outcome is wrong.

1. **Real survey**: H1, H2, and H3 evaluated on the actual poll responses.
2. **Synthetic studies**: small hand-built datasets where each hypothesis is designed to be
   true or false, including boundary cases (ties, exactly ±15 %, undefined correlation).
-/

namespace SeniorResearch.Tests

open SeniorResearch

/-! ## 1. Real survey (named n = 8, unnamed n = 6) -/

example : survey.WellFormed := by decide

/- H1: four of five robot aspects increase when the robot is named, but wrongness is
tied (6.50 vs 6.50), so the strict "increase in every aspect" claim fails. -/
example : MeanGt survey.named survey.unnamed .blameRobot := by decide          -- 4.50 > 3.83
example : MeanGt survey.named survey.unnamed .condemnRobot := by decide        -- 3.62 > 1.50
example : MeanGt survey.named survey.unnamed .punishRobot := by decide         -- 4.25 > 1.83
example : MeanGt survey.named survey.unnamed .robotIntentionality := by decide -- 3.25 > 1.33
example : ¬ MeanGt survey.named survey.unnamed .robotWrongness := by decide    -- 6.50 = 6.50
example : ¬ H1 survey := by decide

/- H2: some pairs are negatively correlated, but not all of them. -/
example : CorrNeg survey.named .blameRobot .blameCompany := by decide          -- r = −0.24
example : ¬ CorrNeg survey.named .condemnRobot .condemnCompany := by decide    -- r = +0.36
-- Every unnamed participant gave the company a 7 for blame, so r is undefined there.
example : varNum survey.unnamed .blameCompany = 0 := by decide
example : ¬ H2In survey.named := by decide
example : ¬ H2In survey.unnamed := by decide
example : ¬ H2 survey := by decide

/- H3: the four robot fields below change by far more than 15 %. The six company and
developer fields stay within the band. -/
example : RatioWithin 15 survey .blameCompany := by decide                     -- 0.946
example : ¬ RatioWithin 15 survey .condemnRobot := by decide                   -- 2.42
example : h3Fields.filter (fun f => !decide (RatioWithin 15 survey f)) =
    [.blameRobot, .condemnRobot, .punishRobot, .robotIntentionality] := by decide
example : ¬ H3 survey := by decide

/-! ## 2. Synthetic studies -/

/-- A participant who gives rating `v` to every item. -/
def uniform (v : Nat) : Response := ⟨v, v, v, v, v, v, v, v, v, v, v, v⟩

/-- Robot items rated `r`, company/developer items rated `o`, injury level 7. -/
def split (r o : Nat) : Response := ⟨r, o, o, r, o, o, r, o, o, r, r, 7⟩

/-- Named mean 6.5 vs unnamed mean 6 for every item: a +8.3 % increase. -/
def smallIncrease : Study := ⟨[uniform 7, uniform 6], [uniform 6, uniform 6]⟩

example : smallIncrease.WellFormed := by decide
example : H1 smallIncrease := by decide
example : H3 smallIncrease := by decide

/-- Named mean 4.6 vs unnamed mean 4: a ratio of exactly 1.15, outside the open interval. -/
def boundary : Study := ⟨[uniform 5, uniform 5, uniform 5, uniform 4, uniform 4], [uniform 4]⟩

example : H1 boundary := by decide
example : ¬ H3 boundary := by decide
-- Widening the tolerance to 16 % lets the same data pass.
example : H3With 16 boundary := by decide

/-- Named mean 4.4 vs unnamed mean 4: a ratio of 1.10, inside the band. -/
def inside : Study := ⟨[uniform 5, uniform 5, uniform 4, uniform 4, uniform 4], [uniform 4]⟩

example : H3 inside := by decide

/-- The named robot is rated 1 point lower on everything: H1 fails. -/
def decrease : Study := ⟨[uniform 3, uniform 3], [uniform 4, uniform 4]⟩

example : ¬ H1 decrease := by decide

/-- Robot and company/developer judgments move in opposite directions in both groups. -/
def tradeOff : Study :=
  ⟨[split 1 7, split 7 1, split 4 4], [split 2 6, split 6 2, split 3 5]⟩

example : tradeOff.WellFormed := by decide
example : H2 tradeOff := by decide

/-- Robot and company/developer judgments move together: correlation is positive. -/
def together : Study := ⟨[split 1 1, split 7 7, split 4 4], [split 2 2, split 6 6]⟩

example : ¬ H2In together.named := by decide
example : ¬ H2 together := by decide

/-- Everyone gives the same answers, so every correlation is undefined. -/
example : ¬ H2In [uniform 4, uniform 4, uniform 4] := by decide

/-- The proven theorems agree with `decide` on concrete data. -/
example : ¬ H1 ⟨survey.named, survey.named⟩ := not_H1_of_same _
example : H3 ⟨survey.named, survey.named⟩ := H3_of_same _ (by decide)

end SeniorResearch.Tests
