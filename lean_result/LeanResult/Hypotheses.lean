import LeanResult.Survey

/-!
# Hypotheses H1–H3

Each hypothesis from the rough draft is a decidable `Prop` about a `Study`, the named and
unnamed groups' responses. The statements are about the sample, so they say whether the
observed data matches the predicted pattern. Whether a difference is statistically
significant (Welch t-test, p-values) is tested separately in Python; Lean checks the
direction and size claims exactly.
-/

namespace SeniorResearch

/-! ## Mean comparison -/

/-- `E(f | A) > E(f | B)`.
Since `E(f | A) = ΣA / |A|` and `|A|, |B| > 0`:
`ΣA / |A| > ΣB / |B|  ⟺  ΣB · |A| < ΣA · |B|`. -/
def MeanGt (A B : Group) (f : Field) : Prop :=
  sum B f * A.length < sum A f * B.length

instance (A B : Group) (f : Field) : Decidable (MeanGt A B f) := by
  unfold MeanGt; infer_instance

/-! ## Hypothesis 1

> Naming robot actors in incidents will increase their blameworthiness, condemnation,
> desired punishment, intentionality, and wrongness.

For every aspect `a`: `E(a_robot | named) > E(a_robot | unnamed)`.
-/

def H1 (s : Study) : Prop :=
  ∀ a ∈ Aspect.all, MeanGt s.named s.unnamed a.robotField

instance (s : Study) : Decidable (H1 s) := by unfold H1; infer_instance

/-! ## Pearson correlation

For a group of size `n`, with `Sx = Σx`, `Sy = Σy`, `Sxy = Σxy`:

`r(x, y) = (n·Sxy − Sx·Sy) / √((n·Sxx − Sx²)(n·Syy − Sy²))`

The denominator is positive exactly when neither variable is constant. When that holds,
`r < 0 ⟺ n·Sxy − Sx·Sy < 0`. If either variable is constant, `r` is undefined, which here
does *not* count as negative.
-/

/-- `n·Σxy − Σx·Σy`, which is `n²` times the population covariance. -/
def covNum (g : Group) (x y : Field) : Int :=
  (g.length : Int) * sumProd g x y - (sum g x : Int) * sum g y

/-- `n·Σx² − (Σx)²`, which is `n²` times the population variance. -/
def varNum (g : Group) (x : Field) : Int := covNum g x x

/-- `r(x, y)` is defined and negative. -/
def CorrNeg (g : Group) (x y : Field) : Prop :=
  0 < varNum g x ∧ 0 < varNum g y ∧ covNum g x y < 0

instance (g : Group) (x y : Field) : Decidable (CorrNeg g x y) := by
  unfold CorrNeg; infer_instance

/-! ## Hypothesis 2

> Moral judgment of robots will be negatively correlated with moral judgment of companies
> and developers in all measured moral aspects (blameworthiness, condemnation, desired
> punishment, intentionality and wrongness).

The survey measured intentionality and wrongness only for the robot, so "all measured
aspects" gives six (robot field, company/developer field) pairs: blame, condemn, and punish,
each against company and developer. `measuredPairs` derives them from `Field.of`.
-/

/-- `(a_robot, a_t)` for each aspect `a` and `t ∈ {company, developer}` the survey measured. -/
def measuredPairs : List (Field × Field) :=
  Aspect.all.flatMap fun a =>
    [Target.company, Target.developer].filterMap fun t =>
      (Field.of a t).map fun f => (a.robotField, f)

theorem measuredPairs_eq : measuredPairs =
    [(.blameRobot, .blameCompany), (.blameRobot, .blameDeveloper),
     (.condemnRobot, .condemnCompany), (.condemnRobot, .condemnDeveloper),
     (.punishRobot, .punishCompany), (.punishRobot, .punishDeveloper)] := rfl

/-- H2 within one group: every measured robot judgment is negatively correlated with the
matching company and developer judgment. -/
def H2In (g : Group) : Prop :=
  ∀ p ∈ measuredPairs, CorrNeg g p.1 p.2

instance (g : Group) : Decidable (H2In g) := by unfold H2In; infer_instance

/-- H2 holds in both conditions. Use `H2In s.named` for the named-only version. -/
def H2 (s : Study) : Prop := H2In s.named ∧ H2In s.unnamed

instance (s : Study) : Decidable (H2 s) := by unfold H2; infer_instance

/-! ## Hypothesis 3

> `∀ f ∈ R ∖ {injury, wrongness}, E(f | named) / E(f | unnamed) ∈ (0.85, 1.15)`,
> where `E(f | unnamed) ≠ 0`.

`R` is the set of the 12 survey fields, so the hypothesis covers the other 10.
For a tolerance of `ε` percent, write `ρ = E(f|named) / E(f|unnamed) = (Sₙ·|U|) / (Sᵤ·|N|)`.
Given `Sᵤ ≠ 0`:

`(100−ε)/100 < ρ < (100+ε)/100  ⟺  (100−ε)·Sᵤ·|N| < 100·Sₙ·|U| < (100+ε)·Sᵤ·|N|`.

`E(f | unnamed) ≠ 0 ⟺ Sᵤ ≠ 0` because the unnamed group is non-empty.
-/

/-- `R ∖ {injury, wrongness}`. -/
def h3Fields : List Field :=
  Field.all.filter fun f => f != .injuryLevel && f != .robotWrongness

theorem h3Fields_length : h3Fields.length = 10 := rfl

/-- `E(f|named) / E(f|unnamed) ∈ ((100−ε)/100, (100+ε)/100)`, cross-multiplied.
Only meaningful when `ε ≤ 100`. -/
def RatioWithin (ε : Nat) (s : Study) (f : Field) : Prop :=
  (100 - ε) * sum s.unnamed f * s.named.length < 100 * sum s.named f * s.unnamed.length ∧
  100 * sum s.named f * s.unnamed.length < (100 + ε) * sum s.unnamed f * s.named.length

instance (ε : Nat) (s : Study) (f : Field) : Decidable (RatioWithin ε s f) := by
  unfold RatioWithin; infer_instance

/-- H3 with tolerance `ε` percent. -/
def H3With (ε : Nat) (s : Study) : Prop :=
  ∀ f ∈ h3Fields, sum s.unnamed f ≠ 0 → RatioWithin ε s f

instance (ε : Nat) (s : Study) : Decidable (H3With ε s) := by unfold H3With; infer_instance

/-- H3 as written in the rough draft: ±15 %. -/
def H3 (s : Study) : Prop := H3With 15 s

instance (s : Study) : Decidable (H3 s) := by unfold H3; infer_instance

/-! ## Sanity theorems about the definitions -/

/-- H1 needs a strict increase: if both groups gave identical answers, H1 fails. -/
theorem not_H1_of_same (g : Group) : ¬ H1 ⟨g, g⟩ := by
  intro h
  have := h .blame (by simp [Aspect.all])
  exact Nat.lt_irrefl _ this

/-- If both groups gave identical answers, every ratio is exactly 1, so H3 holds. -/
theorem H3_of_same (g : Group) (hg : g ≠ []) : H3 ⟨g, g⟩ := by
  intro f _ hs
  have hn : 0 < g.length := List.length_pos_iff.mpr hg
  have hk : 0 < sum g f * g.length := Nat.mul_pos (Nat.pos_of_ne_zero hs) hn
  simp only [RatioWithin]
  rw [Nat.mul_assoc, Nat.mul_assoc, Nat.mul_assoc]
  generalize sum g f * g.length = k at hk ⊢
  omega

/-- A constant robot judgment makes `r` undefined, so H2 cannot hold in that group. -/
theorem not_H2In_of_constant (g : Group) (h : varNum g .blameRobot = 0) : ¬ H2In g := by
  intro hH
  have := (hH (.blameRobot, .blameCompany) (by rw [measuredPairs_eq]; simp)).1
  simp only at this
  omega

end SeniorResearch
