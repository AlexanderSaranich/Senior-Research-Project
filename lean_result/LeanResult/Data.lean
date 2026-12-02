import LeanResult.Survey

/-!
# Survey data

The real responses from
`data/Senior Research Survey Poll 1 (Responses) - Form Responses 1.csv` (named robot) and
`data/Senior Research Survey Poll 2 (Responses) - Form Responses 1.csv` (unnamed robot).

Field order matches the CSV header:
BlameRobot, BlameCompany, BlameDeveloper, CondemnRobot, CondemnCompany, CondemnDeveloper,
PunishRobot, PunishCompany, PunishDeveloper, RobotIntentionality, RobotWrongness, InjuryLevel
-/

namespace SeniorResearch

def poll1Named : Group := [
  ⟨4,7,5,3,6,5,5,7,6,3,5,7⟩,
  ⟨5,6,6,6,7,6,7,5,4,7,6,7⟩,
  ⟨7,7,7,4,7,5,1,5,5,4,7,7⟩,
  ⟨5,6,6,4,5,5,5,6,6,3,6,7⟩,
  ⟨4,7,7,5,7,7,5,7,7,3,7,7⟩,
  ⟨5,7,5,4,7,6,5,7,5,3,7,7⟩,
  ⟨5,6,6,2,4,4,5,6,5,2,7,7⟩,
  ⟨1,7,7,1,7,7,1,7,7,1,7,7⟩]

def poll2Unnamed : Group := [
  ⟨3,7,6,1,7,5,2,7,7,1,7,7⟩,
  ⟨5,7,6,4,7,6,5,7,6,3,7,7⟩,
  ⟨5,7,6,1,7,7,1,7,7,1,7,7⟩,
  ⟨7,7,7,1,4,3,1,7,4,1,7,7⟩,
  ⟨2,7,7,1,7,7,1,7,7,1,7,7⟩,
  ⟨1,7,7,1,7,7,1,7,7,1,4,7⟩]

def survey : Study := ⟨poll1Named, poll2Unnamed⟩

end SeniorResearch
