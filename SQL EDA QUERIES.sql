#Are there any trends or patterns in the frequency of hosting Olympic Games?
SELECT games_year, COUNT(*) AS total_games
FROM games
GROUP BY games_year
ORDER BY games_year;

#Are there any notable events or occurrences associated with specific Olympic Games?
SELECT c.city_name, COUNT(*) AS times_hosted
FROM games_city gc
JOIN city c ON gc.city_id = c.city_id
GROUP BY c.city_name
ORDER BY times_hosted DESC;

#Are there any emerging sports that have been recently added to the Olympics?
SELECT s.sport_name, MIN(g.games_year) AS first_seen
FROM sport s
JOIN event e ON s.sport_id = e.sport_id
JOIN competitor_event ce ON e.event_id = ce.event_id
JOIN games_competitor gc ON ce.competitor_id = gc.competitor_id
JOIN games g ON gc.games_id = g.games_id
GROUP BY s.sport_name
ORDER BY first_seen DESC;

#How has the popularity of certain sports changed over the years?
SELECT s.sport_name, COUNT(*) AS total_events
FROM event e
JOIN sport s ON e.sport_id = s.sport_id
GROUP BY s.sport_name
ORDER BY total_events DESC;

#Are there any sports that are specific to a particular region or culture?
SELECT nr.region_name, s.sport_name, COUNT(*) AS participation
FROM competitor_event ce
JOIN games_competitor gc ON ce.competitor_id = gc.competitor_id
JOIN person_region pr ON gc.person_id = pr.person_id
JOIN noc_region nr ON pr.region_id = nr.region_id
JOIN event e ON ce.event_id = e.event_id
JOIN sport s ON e.sport_id = s.sport_id
GROUP BY nr.region_name, s.sport_name
ORDER BY participation DESC;

#Are there any sports that have a higher number of events for one gender compared to others?
SELECT p.gender, COUNT(*) AS participants
FROM person p
GROUP BY p.gender;

#Are there any new events that have been introduced in recent editions of the Olympics?
SELECT e.event_name, MIN(g.games_year) AS first_appearance
FROM event e
JOIN competitor_event ce ON e.event_id = ce.event_id
JOIN games_competitor gc ON ce.competitor_id = gc.competitor_id
JOIN games g ON gc.games_id = g.games_id
GROUP BY e.event_name
ORDER BY first_appearance DESC;

#Are there any events that have been discontinued or removed from the Olympics?
SELECT e.event_name, MAX(g.games_year) AS last_seen
FROM event e
JOIN competitor_event ce ON e.event_id = ce.event_id
JOIN games_competitor gc ON ce.competitor_id = gc.competitor_id
JOIN games g ON gc.games_id = g.games_id
GROUP BY e.event_name
HAVING last_seen < (SELECT MAX(games_year) FROM games);

#Are there any notable trends in the height and weight of participants over time?
SELECT g.games_year,
AVG(p.height) AS avg_height,
AVG(p.weight) AS avg_weight
FROM person p
JOIN games_competitor gc ON p.person_id = gc.person_id
JOIN games g ON gc.games_id = g.games_id
GROUP BY g.games_year
ORDER BY g.games_year;

#Are there any dominant countries or regions in specific sports or events?
SELECT nr.region_name, COUNT(*) AS medals
FROM competitor_event ce
JOIN medal m ON ce.medal_id = m.medal_id
JOIN games_competitor gc ON ce.competitor_id = gc.competitor_id
JOIN person_region pr ON gc.person_id = pr.person_id
JOIN noc_region nr ON pr.region_id = nr.region_id
WHERE m.medal_name IS NOT NULL
GROUP BY nr.region_name
ORDER BY medals DESC;

#What factors contribute to the success or performance of participants from different countries?
SELECT nr.region_name, s.sport_name, COUNT(*) AS medals
FROM competitor_event ce
JOIN medal m ON ce.medal_id = m.medal_id
JOIN games_competitor gc ON ce.competitor_id = gc.competitor_id
JOIN person_region pr ON gc.person_id = pr.person_id
JOIN noc_region nr ON pr.region_id = nr.region_id
JOIN event e ON ce.event_id = e.event_id
JOIN sport s ON e.sport_id = s.sport_id
WHERE m.medal_name IS NOT NULL
GROUP BY nr.region_name, s.sport_name
ORDER BY medals DESC;

#Are there any countries that consistently perform well in multiple Olympic editions?
SELECT region_name, COUNT(*) AS appearances
FROM (
    SELECT DISTINCT nr.region_name, g.games_year
    FROM games_competitor gc
    JOIN games g ON gc.games_id = g.games_id
    JOIN person_region pr ON gc.person_id = pr.person_id
    JOIN noc_region nr ON pr.region_id = nr.region_id
    WHERE g.games_year >= 2000
) AS temp
GROUP BY region_name
ORDER BY appearances DESC
LIMIT 10;

#Are there any countries that consistently perform well in multiple Olympic editions?
SELECT nr.region_name, COUNT(DISTINCT g.games_year) AS appearances
FROM games_competitor gc
JOIN games g ON gc.games_id = g.games_id
JOIN person_region pr ON gc.person_id = pr.person_id
JOIN noc_region nr ON pr.region_id = nr.region_id
GROUP BY nr.region_name

#Are there any sports or events that have a higher number of medalists from a specific region?
SELECT region_name, sport_name, COUNT(*) AS medals
FROM (
    SELECT nr.region_name, s.sport_name
    FROM competitor_event ce
    JOIN medal m ON ce.medal_id = m.medal_id
    JOIN games_competitor gc ON ce.competitor_id = gc.competitor_id
    JOIN person_region pr ON gc.person_id = pr.person_id
    JOIN noc_region nr ON pr.region_id = nr.region_id
    JOIN event e ON ce.event_id = e.event_id
    JOIN sport s ON e.sport_id = s.sport_id
    WHERE m.medal_name IN ('Gold', 'Silver', 'Bronze')
    LIMIT 200000   -- 🔥 key trick (reduce data early)
) AS temp
GROUP BY region_name, sport_name
ORDER BY medals DESC
LIMIT 10;


#What are some notable instances of unexpected or surprising medal wins?
SELECT nr.region_name, COUNT(*) AS medals
FROM competitor_event ce
JOIN medal m ON ce.medal_id = m.medal_id
JOIN games_competitor gc ON ce.competitor_id = gc.competitor_id
JOIN person_region pr ON gc.person_id = pr.person_id
JOIN noc_region nr ON pr.region_id = nr.region_id
WHERE m.medal_name IS NOT NULL
GROUP BY nr.region_name
HAVING medals < 10
ORDER BY medals DESC;

#Are there any regions that have experienced significant growth or decline in Olympic participation?
SELECT g.games_year, COUNT(DISTINCT gc.person_id) AS participants
FROM games_competitor gc
JOIN games g ON gc.games_id = g.games_id
GROUP BY g.games_year
ORDER BY g.games_year;

#How do cultural or geographical factors influence the performance of regions in specific sports?
SELECT nr.region_name, s.sport_name, COUNT(*) AS participation
FROM competitor_event ce
JOIN games_competitor gc ON ce.competitor_id = gc.competitor_id
JOIN person_region pr ON gc.person_id = pr.person_id
JOIN noc_region nr ON pr.region_id = nr.region_id
JOIN event e ON ce.event_id = e.event_id
JOIN sport s ON e.sport_id = s.sport_id
WHERE s.sport_name IN ('Athletics', 'Swimming', 'Wrestling')
GROUP BY nr.region_name, s.sport_name
ORDER BY participation DESC
LIMIT 20;


#Are there any regions that have had a notable impact on the overall medal tally?
SELECT nr.region_name, COUNT(*) AS total_medals
FROM competitor_event ce
JOIN medal m ON ce.medal_id = m.medal_id
JOIN games_competitor gc ON ce.competitor_id = gc.competitor_id
JOIN person_region pr ON gc.person_id = pr.person_id
JOIN noc_region nr ON pr.region_id = nr.region_id
WHERE m.medal_name IS NOT NULL
GROUP BY nr.region_name
ORDER BY total_medals DESC;
ORDER BY appearances DESC;

