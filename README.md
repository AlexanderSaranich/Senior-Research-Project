# Should We Blame Bob? Analyzing the Effect of Assigning Names to Robots in Moral Judgment

**Alexander Saranich** · CSC 450 Senior Research · Department of Computer Science, Eastern Connecticut State University · Fall 2026

This repository holds the data analysis, figures, and formal verification for a study of
whether **giving a robot a name** changes how people morally judge it, and how they judge
the company and developer behind it.

## Background

As AI becomes more human-like, people attribute more intent to it, and that shapes their
moral judgments. Names are a common way of making robots seem more human, but earlier moral
judgment studies, including Sullivan & Wamba's *Moral Judgments in the Age of Artificial
Intelligence* (J. Business Ethics, 2022), have not controlled for them. This project is an A/B
replication of their first experiment, with the robot named in one condition and unnamed in
the other.

## Hypotheses

| | Hypothesis |
|---|---|
| **H1** | Naming the robot increases its blameworthiness, condemnation, desired punishment, intentionality, and wrongness. |
| **H2** | Moral judgment of the robot is negatively correlated with moral judgment of the company and developer in every measured aspect. |
| **H3** | For every field except injury and wrongness, the named and unnamed averages are within ±15% of each other: ∀f ∈ R ∖ {injury, wrongness}, E(f \| named) / E(f \| unnamed) ∈ (0.85, 1.15). |

## Method

- **Participants:** mainly Eastern Connecticut State University computer science students.
- **Design:** after consenting, each participant was assigned one of two Google Forms surveys
  by coin toss: Poll 1 (the robot has a name) or Poll 2 (the robot is unnamed).
- **Measures:** 12 items, each rated 1–7:

  | Measure | Robot | Company | Developer |
  |---|---|---|---|
  | Blame | `BlameRobot` | `BlameCompany` | `BlameDeveloper` |
  | Condemnation | `CondemnRobot` | `CondemnCompany` | `CondemnDeveloper` |
  | Punishment | `PunishRobot` | `PunishCompany` | `PunishDeveloper` |
  | Intentionality | `RobotIntentionality` | | |
  | Wrongness | `RobotWrongness` | | |
  | Injury level | `InjuryLevel` | | |

- **Analysis:**
  - H1: group means with a Welch t-test for each aspect.
  - H2: Pearson correlations within each group.
  - H3: named/unnamed ratio of means.
  - All three hypotheses are also stated formally in Lean 4 and checked against the data
    (see [Formal verification](#formal-verification-lean-4)).

## Results

Real survey data: named group n = 8, unnamed group n = 6.

**Four fields differ significantly (Welch t-test, p < 0.05).** Naming the robot raised its
condemnation, punishment, and perceived intentionality, and slightly lowered punishment of
the company.

| Field | Named mean | Unnamed mean | p |
|---|---|---|---|
| CondemnRobot | 3.63 | 1.50 | 0.016 |
| PunishRobot | 4.25 | 1.83 | 0.032 |
| RobotIntentionality | 3.25 | 1.33 | 0.021 |
| PunishCompany | 6.25 | 7.00 | 0.048 |

![Figure 1: statistically significant differences in mean ratings](outputgraphs/Figure1_SignificantMeans.png)

**All three hypotheses are false as stated on this sample**, according to the Lean verification:

- **H1 (4 of 5 checks pass):** blame, condemnation, punishment, and intentionality all
  increase when the robot is named, but wrongness is tied at 6.50.
- **H2 (6 of 12 checks pass):** some robot–company/developer correlations are negative, but
  condemnation correlates positively in both groups. Two correlations in the unnamed group
  are undefined, because every participant rated the company 7.
- **H3 (6 of 10 checks pass):** company and developer ratings stay within ±15%, but the robot
  ratings change by far more: +17% for blame, and about +130–145% for condemnation,
  punishment, and intentionality.

![Lean verification scorecard](outputgraphs/Lean_Scorecard.png)

The sample is small and mostly male undergraduate computer science students, so these results
are preliminary and not generalizable.

## Repository contents

| Path | Contents |
|---|---|
| [`StatsJupyterVisualization.ipynb`](StatsJupyterVisualization.ipynb) | The main analysis: descriptive statistics, correlations, Welch t-tests, poster figures and tables, and charts of the Lean results |
| [`lean_result/`](lean_result/) | Lean 4 formalization of H1–H3, tests, and a report program ([its README](lean_result/README.md)) |
| [`outputgraphs/`](outputgraphs/) | Every figure the notebook produces, as 300-dpi PNGs |
| [`data/`](data/) | Survey responses (see [Data](#data)) |
| [`StatsTests.py`](StatsTests.py) | Early prototype of the analysis, run on the synthetic datasets |

### Figures in `outputgraphs/`

| File | Shows |
|---|---|
| `Figure1_SignificantMeans.png` | Named vs. unnamed means for the significant fields |
| `Figure2_PercentDifference.png` | Percent difference between named and unnamed means for those fields |
| `Table1_WelchTTests.png` | Welch t-tests for each robot-directed aspect |
| `Table2_Correlations.png` | Robot vs. company/developer correlations in each group |
| `Lean_Scorecard.png` | Lean verdict and checks passed for each hypothesis |
| `Lean_H1.png`, `Lean_H2.png`, `Lean_H3.png` | Per-check results for each hypothesis |

## Data

| File | Contents |
|---|---|
| `Senior Research Survey Poll 1 (Responses) - Form Responses 1.csv` | Named-robot condition (n = 8) |
| `Senior Research Survey Poll 2 (Responses) - Form Responses 1.csv` | Unnamed-robot condition (n = 6) |
| `fake_survey_dataset_1.csv`, `fake_survey_dataset_2.csv` | Synthetic data (n = 100 each) used to build and test the pipeline before real responses arrived |

The survey data is **de-identified**: each row contains only the 12 numeric ratings, with no
names, emails, timestamps, or other identifying information.

## Running the analysis

### Python notebook

Requires Python 3 with `numpy`, `pandas`, `scipy`, `matplotlib`, and Jupyter
(`seaborn` is needed only for `StatsTests.py`).

```
pip install numpy pandas scipy matplotlib seaborn jupyter
jupyter notebook StatsJupyterVisualization.ipynb
```

Run all cells. The figures are shown inline and saved to `outputgraphs/`. Cells 10–14 call
Lean if it is installed. Otherwise they use the last saved `lean_result/results.json`.

### Formal verification (Lean 4)

Requires [elan](https://github.com/leanprover/elan). From the `lean_result` folder:

```
lake build             # type-checks everything and runs all tests
lake exe report        # prints H1–H3 results with the numbers behind each verdict
lake exe report --json # the same results as JSON (used by the notebook)
```

Each hypothesis is a decidable proposition, checked exactly by the Lean kernel. See
[`lean_result/README.md`](lean_result/README.md) for the formal statements and modelling choices.

## Limitations and future work

- **Sample:** small and mostly male undergraduate computer science students at one university.
  A larger, more geographically diverse sample would make the results generalizable.
- **Gender:** the robot's name and gender were not varied. A future study could test whether
  gendered names create gender bias in moral judgment, even for genderless robots.
- **Statistical vs. formal claims:** the Lean checks test the direction and size of
  differences in the observed data. Statistical significance comes from the t-tests in the
  notebook.
