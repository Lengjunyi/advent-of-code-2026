.bail on
DROP TABLE IF EXISTS states;
DROP TABLE IF EXISTS buttons;

CREATE TABLE buttons AS
WITH RECURSIVE tokens(rest, button) AS (
    VALUES (CAST(readfile('input05.txt') AS TEXT), NULL)
    UNION ALL
    SELECT substr(rest, instr(rest, ']') + 1),
           substr(rest, instr(rest, '[') + 1, instr(rest, ']') - instr(rest, '[') - 1)
    FROM tokens WHERE instr(rest, ']') > 0
)
SELECT button FROM tokens WHERE button IS NOT NULL;

CREATE TABLE states AS
WITH RECURSIVE walk(part, value, step) AS (
    VALUES (1, 0, 0), (2, 0, 0)
    UNION
    SELECT part, CAST(CASE
    WHEN button = 'oct' THEN printf('%o', value)
    WHEN button = 'bksp' THEN value / 10
    WHEN button LIKE '*%' THEN value * CAST(substr(button, 2) AS INTEGER)
    WHEN button LIKE '/%' THEN value / CAST(substr(button, 2) AS INTEGER)
    WHEN instr(button, '->') > 0 THEN replace(CAST(value AS TEXT),
        substr(button, 1, instr(button, '->') - 1), substr(button, instr(button, '->') + 2))
    ELSE CAST(value AS TEXT) || button
    END AS INTEGER) AS next_value, step + (part = 1)
    FROM walk CROSS JOIN buttons
    WHERE (part = 2 OR step < 3) AND (part = 1 OR next_value BETWEEN 0 AND 9999)
)
SELECT DISTINCT part, value FROM walk;
SELECT SUM(value) FROM states GROUP BY part ORDER BY part;
