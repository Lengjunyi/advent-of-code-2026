.bail on
DROP VIEW IF EXISTS next_states;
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

CREATE TABLE states (value INTEGER PRIMARY KEY);
INSERT INTO states VALUES (0);
CREATE VIEW next_states AS
SELECT CAST(CASE
    WHEN button = 'oct' THEN printf('%o', value)
    WHEN button = 'bksp' THEN value / 10
    WHEN button LIKE '*%' THEN value * CAST(substr(button, 2) AS INTEGER)
    WHEN button LIKE '/%' THEN value / CAST(substr(button, 2) AS INTEGER)
    WHEN instr(button, '->') > 0 THEN replace(CAST(value AS TEXT),
        substr(button, 1, instr(button, '->') - 1), substr(button, instr(button, '->') + 2))
    ELSE CAST(value AS TEXT) || button
END AS INTEGER) AS value
FROM states CROSS JOIN buttons;

INSERT OR IGNORE INTO states SELECT value FROM next_states;
INSERT OR IGNORE INTO states SELECT value FROM next_states;
INSERT OR IGNORE INTO states SELECT value FROM next_states;
SELECT SUM(value) FROM states;
