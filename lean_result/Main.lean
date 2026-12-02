import LeanResult

/-!
# Report

`lake exe report` prints each hypothesis evaluated on the survey data, with the means,
ratios, and correlations behind each verdict.

The true/false verdicts come from the same decidable definitions the tests use
(`decide (H1 survey)` etc.). The decimal numbers are only for display.
-/

namespace SeniorResearch

def Field.label : Field → String
  | .blameRobot => "BlameRobot"
  | .blameCompany => "BlameCompany"
  | .blameDeveloper => "BlameDeveloper"
  | .condemnRobot => "CondemnRobot"
  | .condemnCompany => "CondemnCompany"
  | .condemnDeveloper => "CondemnDeveloper"
  | .punishRobot => "PunishRobot"
  | .punishCompany => "PunishCompany"
  | .punishDeveloper => "PunishDeveloper"
  | .robotIntentionality => "RobotIntentionality"
  | .robotWrongness => "RobotWrongness"
  | .injuryLevel => "InjuryLevel"

namespace Report

/-- `x` rounded to 2 decimal places, e.g. `-0.24`. -/
def fmt (x : Float) : String :=
  let r := (x * 100).round
  let a := r.abs.toUInt64.toNat
  let s := s!"{a / 100}.{if a % 100 < 10 then "0" else ""}{a % 100}"
  if r < 0 then "-" ++ s else s

def padR (s : String) (n : Nat) : String := s.pushn ' ' (n - s.length)
def padL (s : String) (n : Nat) : String := "".pushn ' ' (n - s.length) ++ s

def yesNo (b : Bool) : String := if b then "yes" else "NO"

def mean (g : Group) (f : Field) : Float := (sum g f).toFloat / g.length.toFloat

/-- Pearson r, or `none` when a variable is constant (r undefined). -/
def corr (g : Group) (x y : Field) : Option Float :=
  let vx := varNum g x
  let vy := varNum g y
  if vx ≤ 0 ∨ vy ≤ 0 then none
  else some (Float.ofInt (covNum g x y) / Float.sqrt (Float.ofInt vx * Float.ofInt vy))

def verdict (name : String) (b : Bool) : String :=
  s!"  => {name} is {if b then "TRUE" else "FALSE"}"

def printH1 (s : Study) : IO Unit := do
  IO.println "H1: naming the robot increases every robot-directed aspect"
  IO.println "    E(a_robot | named) > E(a_robot | unnamed) for all five aspects\n"
  IO.println s!"  {padR "Field" 22}{padL "Named" 7}{padL "Unnamed" 9}   Increase?"
  for a in Aspect.all do
    let f := a.robotField
    IO.println s!"  {padR f.label 22}{padL (fmt (mean s.named f)) 7}{padL (fmt (mean s.unnamed f)) 9}   {yesNo (decide (MeanGt s.named s.unnamed f))}"
  IO.println (verdict "H1" (decide (H1 s)))

def printH2 (s : Study) : IO Unit := do
  IO.println "H2: robot judgment is negatively correlated with company/developer judgment"
  IO.println "    Pearson r < 0 for every measured pair, in each group\n"
  IO.println s!"  {padR "Group" 10}{padR "Pair" 36}{padL "r" 10}   Negative?"
  for (gname, g) in [("named", s.named), ("unnamed", s.unnamed)] do
    for (x, y) in measuredPairs do
      let r := match corr g x y with
        | some v => fmt v
        | none => "undefined"
      IO.println s!"  {padR gname 10}{padR (x.label ++ " ~ " ++ y.label) 36}{padL r 10}   {yesNo (decide (CorrNeg g x y))}"
  IO.println (verdict "H2 (named group)" (decide (H2In s.named)))
  IO.println (verdict "H2 (unnamed group)" (decide (H2In s.unnamed)))
  IO.println (verdict "H2 (both groups)" (decide (H2 s)))

def printH3 (s : Study) : IO Unit := do
  IO.println "H3: E(f | named) / E(f | unnamed) is in (0.85, 1.15) for every field"
  IO.println "    except InjuryLevel and RobotWrongness\n"
  IO.println s!"  {padR "Field" 22}{padL "Named" 7}{padL "Unnamed" 9}{padL "Ratio" 8}   Within +/-15%?"
  for f in h3Fields do
    let ratio := mean s.named f / mean s.unnamed f
    IO.println s!"  {padR f.label 22}{padL (fmt (mean s.named f)) 7}{padL (fmt (mean s.unnamed f)) 9}{padL (fmt ratio) 8}   {yesNo (decide (RatioWithin 15 s f))}"
  IO.println (verdict "H3" (decide (H3 s)))

def printAll (title : String) (s : Study) : IO Unit := do
  let line := "".pushn '=' 78
  IO.println line
  IO.println s!"{title}"
  IO.println s!"named n = {s.named.length}, unnamed n = {s.unnamed.length}, all ratings valid 1-7: {yesNo (decide s.WellFormed)}"
  IO.println line
  IO.println ""
  printH1 s
  IO.println ""
  printH2 s
  IO.println ""
  printH3 s
  IO.println ""

/-! ## JSON export

`lake exe report --json` prints the results as JSON for the notebook to visualize.
Only exact values are exported: sums, group sizes, covariance/variance numerators, and
the pass/fail verdicts Lean decided. Python derives means, ratios, and r from these. -/

def jBool (b : Bool) : String := if b then "true" else "false"
def jStr (s : String) : String := "\"" ++ s ++ "\""
def jObj (kvs : List (String × String)) : String :=
  "{" ++ ", ".intercalate (kvs.map fun (k, v) => jStr k ++ ": " ++ v) ++ "}"
def jArr (xs : List String) : String := "[\n    " ++ ",\n    ".intercalate xs ++ "\n  ]"

def toJson (s : Study) : String :=
  let h1 := Aspect.all.map fun a =>
    let f := a.robotField
    jObj [("field", jStr f.label), ("named_sum", toString (sum s.named f)),
          ("unnamed_sum", toString (sum s.unnamed f)),
          ("pass", jBool (decide (MeanGt s.named s.unnamed f)))]
  let h2 := [("named", s.named), ("unnamed", s.unnamed)].flatMap fun (gname, g) =>
    measuredPairs.map fun (x, y) =>
      jObj [("group", jStr gname), ("x", jStr x.label), ("y", jStr y.label),
            ("cov_num", toString (covNum g x y)), ("var_x", toString (varNum g x)),
            ("var_y", toString (varNum g y)), ("pass", jBool (decide (CorrNeg g x y)))]
  let h3 := h3Fields.map fun f =>
    jObj [("field", jStr f.label), ("named_sum", toString (sum s.named f)),
          ("unnamed_sum", toString (sum s.unnamed f)),
          ("pass", jBool (decide (RatioWithin 15 s f)))]
  "{\n" ++ ",\n".intercalate [
    s!"  \"named_n\": {s.named.length}",
    s!"  \"unnamed_n\": {s.unnamed.length}",
    s!"  \"well_formed\": {jBool (decide s.WellFormed)}",
    s!"  \"H1\": {jBool (decide (H1 s))}",
    s!"  \"H2_named\": {jBool (decide (H2In s.named))}",
    s!"  \"H2_unnamed\": {jBool (decide (H2In s.unnamed))}",
    s!"  \"H2\": {jBool (decide (H2 s))}",
    s!"  \"H3\": {jBool (decide (H3 s))}",
    "  \"H3_tolerance_pct\": 15",
    "  \"H1_checks\": " ++ jArr h1,
    "  \"H2_checks\": " ++ jArr h2,
    "  \"H3_checks\": " ++ jArr h3] ++ "\n}"

end Report
end SeniorResearch

/-- `lake exe report` prints the text report; `lake exe report --json` prints JSON. -/
def main (args : List String) : IO Unit :=
  if args.contains "--json" then
    IO.println (SeniorResearch.Report.toJson SeniorResearch.survey)
  else
    SeniorResearch.Report.printAll "Senior Research Survey: Poll 1 (named) vs Poll 2 (unnamed)"
      SeniorResearch.survey
