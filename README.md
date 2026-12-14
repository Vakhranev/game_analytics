# Mobile Game Analytics: Retention, Mission Balance & A/B Test Readout

**Portfolio case study | Python · pandas · SQL · statistical testing · data visualisation**

A reproducible analysis of a hypothetical mobile game experiment. The project investigates whether a progression-pacing change is associated with differences in player retention, session behaviour and mission outcomes.

> **Data disclosure:** all datasets are synthetic and were generated for this portfolio project. They do not describe a real game, company, experiment or player population. The results are illustrative, not evidence of commercial impact.

## Business problem

A mobile game team is considering a change to progression pacing. Players are split into two groups:

- **Control** — the existing progression experience.
- **Treatment** — a hypothetical progression-pacing change.

The analysis compares the groups to understand whether the treatment is associated with changes in:

1. D1 and D7 player retention;
2. session frequency and duration;
3. mission win rates and completion time;
4. repeated attempts, as a possible indicator of progression friction.

## Dataset

The project contains three synthetic event tables:

| File | Rows | Contents |
|---|---:|---|
| `players.csv` | 1,200 | Player ID, install date, experiment group, platform and country |
| `sessions.csv` | 7,452 | Session ID, player ID, start timestamp and duration |
| `mission_attempts.csv` | 6,403 | Attempt ID, player ID, mission, result, duration and timestamp |

The generated cohort contains 609 control players and 591 treatment players. The analysis includes basic data-quality checks for missing values, duplicate identifiers and referential integrity.

## Questions and metrics

| Area | Metric | Definition used in this project |
|---|---|---|
| Retention | D1 / D7 | Share of installed players with at least one session exactly 1 / 7 calendar days after installation |
| Engagement | Sessions per player | Number of recorded sessions divided by distinct players in the group |
| Engagement | Session duration | Mean and median duration of recorded sessions |
| Mission balance | Win rate | Share of mission attempts with a `win` result; player-level rates are also calculated for group inference |
| Mission balance | Mission duration | Mean duration of recorded attempts |
| Progression friction | Repeat attempts | Share of players with more than three attempts at a given mission |

## Key findings

### Descriptive comparison

| Metric | Control | Treatment | Difference |
|---|---:|---:|---:|
| D1 retention | 35.3% | 40.4% | +5.1 pp |
| D7 retention | 21.0% | 23.7% | +2.7 pp |
| Sessions per player | 5.79 | 6.64 | +11.5% |
| Mean session duration | 565 sec | 554 sec | −2.0% |
| Player-level mean win rate | 66.9% | 65.9% | −0.9 pp |
| Mean mission duration | 329 sec | 331 sec | +0.6% |

Across missions, the overall attempt-level win rate decreases from 83.3% on mission 1 to 40.9% on mission 5. This indicates a clear increase in challenge through the progression sequence. Repeat-attempt patterns are also calculated separately by mission and experiment group in the notebook.

### Statistical assessment

The notebook uses player-level observations for retention and mission win-rate inference. It calculates percentile-bootstrap 95% confidence intervals and two-sided permutation-test p-values. Multiple attempts by the same player are aggregated before comparing win rates, avoiding the assumption that every attempt is an independent player.

| Metric | Treatment − control | Permutation-test p-value |
|---|---:|---:|
| D1 retention | +5.14 pp | 0.0757 |
| D7 retention | +2.67 pp | 0.2725 |
| Player-level mean win rate | −0.90 pp | 0.5122 |

At the conventional 0.05 threshold, none of these differences is statistically significant. The retention estimates are directionally higher in the treatment group, but this dataset does not provide sufficient evidence to conclude that the change improved retention. Statistical and practical significance should not be conflated.

## SQL example: player-level win rate by experiment group

The SQL analysis aggregates mission outcomes at the player level before comparing experiment groups. This avoids treating multiple attempts from the same player as independent observations. The query returns the number of players in each group and the average player-level win rate.

![SQLite query and result: player-level win rate by experiment group](screenshots/sql-player-level-win-rate.png)

The example output shows 606 control players with an average player-level win rate of 67.4%, and 588 treatment players with 66.5%. These are descriptive results; the notebook contains the statistical comparison.

## Methods and tools

- **Python:** pandas, NumPy, Matplotlib, SciPy.
- **Data preparation:** date parsing, joins, grouping, aggregation and data-quality assertions.
- **Product analytics:** exact-day retention, session metrics, mission-level metrics and repeat-attempt analysis.
- **Experiment analysis:** player-level aggregation, percentile bootstrap confidence intervals and permutation tests.
- **SQL:** SQLite queries for retention, mission performance and control/treatment comparisons.
- **Communication:** tables, charts and a concise analyst readout in Jupyter Notebook.

## Repository contents

- `game_analytics_case_study.ipynb` — end-to-end analysis, visualisations, statistical tests and interpretation.
- `analysis.sql` — example SQLite queries for core metrics.
- `players.csv` — synthetic player-level cohort data.
- `sessions.csv` — synthetic session events.
- `mission_attempts.csv` — synthetic mission-attempt events.
- `screenshots/sql-player-level-win-rate.png` — screenshot of a SQL query and its result in DB Browser for SQLite.

## How to run

1. Download or clone this repository.
2. Install the dependencies:

   ```bash
   pip install pandas numpy matplotlib scipy jupyter
   ```

3. Start Jupyter and open `game_analytics_case_study.ipynb`:

   ```bash
   jupyter notebook
   ```

4. Run the notebook from top to bottom. Keep the three CSV files in the same directory as the notebook.

The SQL examples are written for SQLite and can be run in any SQLite client after loading the CSV files as tables.

## Limitations and next steps

- The data are synthetic; the findings cannot be generalised to a real game.
- Retention is measured as exact-day retention, not rolling or unbounded retention.
- The experiment is illustrative. A real A/B test would require validation of randomisation, sample-ratio balance, exposure and event logging, and a pre-defined primary metric and analysis window.
- Mission-level tests are exploratory and are not adjusted for multiple comparisons.
- The dataset has no revenue, payer, crash, abandonment or complaint metrics, so monetisation and guardrail effects cannot be assessed.
- Further work could include power analysis, segmentation by platform and acquisition source, and a fuller progression-funnel analysis.

---

**Project type:** independent portfolio exercise using synthetic data. It demonstrates an analytical workflow; it is not presented as professional experience on a live game or production A/B test.
