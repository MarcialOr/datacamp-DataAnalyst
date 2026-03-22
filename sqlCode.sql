-- ============================================
-- Extract username and domain from email
-- ============================================

SELECT
    -- Extract the characters to the left of the '@'
    -- LEFT(text, n) returns the first n characters of the string
    -- POSITION('@' IN email) finds the position of '@'
    -- Subtract 1 to exclude the '@' symbol itself
    LEFT(email, POSITION('@' IN email) - 1) AS username,

    -- Extract the characters to the right of the '@'
    -- SUBSTRING(text FROM start FOR length) extracts part of the string
    -- Start at the position after '@' → POSITION(...) + 1
    -- LENGTH(email) ensures we capture the rest of the string
    SUBSTRING(email FROM POSITION('@' IN email) + 1 FOR LENGTH(email)) AS domain

FROM customer;

