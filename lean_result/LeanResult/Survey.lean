/-!
# Survey model

Formal model of the moral-judgment survey from
"Should We Blame Bob? Analyzing the Effect of Assigning Names to Robots in Moral Judgment".

Each participant reads an incident involving a robot (named in one condition, unnamed
in the other) and rates 12 items on a 1–7 Likert scale. These are the 12 columns of the
survey CSVs, in the same order.

All arithmetic is exact over `Nat`/`Int`. Statements about means, ratios, and correlations
are written in an equivalent cross-multiplied form, so every hypothesis is decidable and can
be checked against real data with `decide`.
-/

namespace SeniorResearch

/-- The five moral aspects in the hypotheses. -/
inductive Aspect
  | blame | condemn | punish | intentionality | wrongness
  deriving DecidableEq, Repr

/-- Who is being judged. -/
inductive Target
  | robot | company | developer
  deriving DecidableEq, Repr

/-- The 12 survey columns (CSV header order). -/
inductive Field
  | blameRobot | blameCompany | blameDeveloper
  | condemnRobot | condemnCompany | condemnDeveloper
  | punishRobot | punishCompany | punishDeveloper
  | robotIntentionality | robotWrongness | injuryLevel
  deriving DecidableEq, Repr

def Aspect.all : List Aspect := [.blame, .condemn, .punish, .intentionality, .wrongness]

def Field.all : List Field :=
  [.blameRobot, .blameCompany, .blameDeveloper,
   .condemnRobot, .condemnCompany, .condemnDeveloper,
   .punishRobot, .punishCompany, .punishDeveloper,
   .robotIntentionality, .robotWrongness, .injuryLevel]

/-- The survey column measuring aspect `a` for target `t`, if the survey measured it.
Intentionality and wrongness were only asked about the robot. -/
def Field.of : Aspect → Target → Option Field
  | .blame,          .robot     => some .blameRobot
  | .blame,          .company   => some .blameCompany
  | .blame,          .developer => some .blameDeveloper
  | .condemn,        .robot     => some .condemnRobot
  | .condemn,        .company   => some .condemnCompany
  | .condemn,        .developer => some .condemnDeveloper
  | .punish,         .robot     => some .punishRobot
  | .punish,         .company   => some .punishCompany
  | .punish,         .developer => some .punishDeveloper
  | .intentionality, .robot     => some .robotIntentionality
  | .wrongness,      .robot     => some .robotWrongness
  | _,               _          => none

/-- Every aspect was measured for the robot. -/
def Aspect.robotField : Aspect → Field
  | .blame => .blameRobot
  | .condemn => .condemnRobot
  | .punish => .punishRobot
  | .intentionality => .robotIntentionality
  | .wrongness => .robotWrongness

theorem Aspect.robotField_spec (a : Aspect) : Field.of a .robot = some a.robotField := by
  cases a <;> rfl

/-- One participant's answers (one CSV row). -/
structure Response where
  blameRobot : Nat
  blameCompany : Nat
  blameDeveloper : Nat
  condemnRobot : Nat
  condemnCompany : Nat
  condemnDeveloper : Nat
  punishRobot : Nat
  punishCompany : Nat
  punishDeveloper : Nat
  robotIntentionality : Nat
  robotWrongness : Nat
  injuryLevel : Nat
  deriving Repr

def Response.get (r : Response) : Field → Nat
  | .blameRobot => r.blameRobot
  | .blameCompany => r.blameCompany
  | .blameDeveloper => r.blameDeveloper
  | .condemnRobot => r.condemnRobot
  | .condemnCompany => r.condemnCompany
  | .condemnDeveloper => r.condemnDeveloper
  | .punishRobot => r.punishRobot
  | .punishCompany => r.punishCompany
  | .punishDeveloper => r.punishDeveloper
  | .robotIntentionality => r.robotIntentionality
  | .robotWrongness => r.robotWrongness
  | .injuryLevel => r.injuryLevel

/-- Every answer is on the 1–7 Likert scale. -/
def Response.Valid (r : Response) : Prop := ∀ f ∈ Field.all, 1 ≤ r.get f ∧ r.get f ≤ 7

instance (r : Response) : Decidable r.Valid := by unfold Response.Valid; infer_instance

/-- The responses from one condition. -/
abbrev Group := List Response

/-- The two experimental conditions. -/
structure Study where
  named : Group
  unnamed : Group

/-- Both conditions have participants and every answer is a valid rating. -/
def Study.WellFormed (s : Study) : Prop :=
  s.named ≠ [] ∧ s.unnamed ≠ [] ∧ (∀ r ∈ s.named, r.Valid) ∧ (∀ r ∈ s.unnamed, r.Valid)

instance (s : Study) : Decidable s.WellFormed := by unfold Study.WellFormed; infer_instance

/-! ## Sums

For a group `g` of size `n`, the sample mean of field `f` is `E(f | g) = Σ f / n`.
The hypotheses compare means, ratios of means, and correlations. Each comparison is
stated below with the sums multiplied out (valid because `n > 0`), which keeps
everything in exact integer arithmetic.
-/

/-- `Σᵢ fᵢ` over a group. -/
def sum (g : Group) (f : Field) : Nat := g.foldl (fun acc r => acc + r.get f) 0

/-- `Σᵢ xᵢ yᵢ` over a group. -/
def sumProd (g : Group) (x y : Field) : Nat := g.foldl (fun acc r => acc + r.get x * r.get y) 0

end SeniorResearch
