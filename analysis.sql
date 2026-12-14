-- SQLite examples. Import the three CSVs as players, sessions, mission_attempts.

-- D1 / D7 retention by experiment group (exact calendar day).
WITH activity AS (
  SELECT DISTINCT player_id, date(started_at) AS activity_date FROM sessions
)
SELECT p.experiment_group, COUNT(*) AS installs,
       AVG(CASE WHEN a1.player_id IS NOT NULL THEN 1.0 ELSE 0.0 END) AS d1_retention,
       AVG(CASE WHEN a7.player_id IS NOT NULL THEN 1.0 ELSE 0.0 END) AS d7_retention
FROM players p
LEFT JOIN activity a1 ON a1.player_id=p.player_id
 AND a1.activity_date=date(p.install_date,'+1 day')
LEFT JOIN activity a7 ON a7.player_id=p.player_id
 AND a7.activity_date=date(p.install_date,'+7 day')
GROUP BY p.experiment_group;

-- Mission win rate and mean attempt duration.
SELECT mission_id, COUNT(*) AS attempts,
       AVG(CASE WHEN result='win' THEN 1.0 ELSE 0.0 END) AS win_rate,
       AVG(duration_sec) AS avg_duration_sec
FROM mission_attempts GROUP BY mission_id ORDER BY mission_id;

-- Share of players with more than three attempts per mission.
WITH counts AS (
  SELECT mission_id, player_id, COUNT(*) AS attempts
  FROM mission_attempts GROUP BY mission_id, player_id
)
SELECT mission_id, COUNT(*) AS players,
       AVG(CASE WHEN attempts>3 THEN 1.0 ELSE 0.0 END) AS share_over_3_attempts
FROM counts GROUP BY mission_id ORDER BY mission_id;

-- Treatment/control comparison.
SELECT p.experiment_group, COUNT(DISTINCT m.player_id) AS players,
       AVG(CASE WHEN m.result='win' THEN 1.0 ELSE 0.0 END) AS win_rate,
       AVG(m.duration_sec) AS avg_mission_duration_sec,
       COUNT(*) * 1.0 / COUNT(DISTINCT m.player_id) AS attempts_per_player
FROM mission_attempts m JOIN players p USING(player_id)
GROUP BY p.experiment_group;


-- Mission performance split by experiment group
SELECT
    p.experiment_group,
    m.mission_id,
    COUNT(*) AS attempts,
    COUNT(DISTINCT m.player_id) AS players,
    AVG(CASE WHEN m.result = 'win' THEN 1.0 ELSE 0.0 END) AS win_rate,
    AVG(m.duration_sec) AS avg_duration_sec
FROM mission_attempts AS m
JOIN players AS p USING (player_id)
GROUP BY p.experiment_group, m.mission_id
ORDER BY m.mission_id, p.experiment_group;

-- Player-level win rate: avoids treating repeated attempts as independent players
WITH player_win_rate AS (
    SELECT p.experiment_group, m.player_id,
           AVG(CASE WHEN m.result = 'win' THEN 1.0 ELSE 0.0 END) AS player_win_rate
    FROM mission_attempts AS m
    JOIN players AS p USING (player_id)
    GROUP BY p.experiment_group, m.player_id
)
SELECT experiment_group, COUNT(*) AS players, AVG(player_win_rate) AS avg_player_win_rate
FROM player_win_rate
GROUP BY experiment_group;
