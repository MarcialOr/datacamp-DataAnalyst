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

-- ============================================
-- Concatenate first and last name using padding
-- ============================================

SELECT
    -- RPAD(text, length, fill_char)
    -- This function pads the string on the right side
    -- LENGTH(first_name) + 1 ensures we add exactly one extra space
    -- ' ' is the padding character (a single space)
    RPAD(first_name, LENGTH(first_name) + 1, ' ')
    
    -- Concatenate the padded first name with the last name
    || last_name AS full_name

FROM customer;

-- ============================================
-- Concatenate first and last name using left padding
-- ============================================

SELECT
    -- Concatenate first_name with padded last_name
    first_name ||

    -- LPAD(text, length, fill_char)
    -- This function pads the string on the LEFT side
    -- LENGTH(last_name) + 1 ensures we add exactly one space before the last name
    -- ' ' is the padding character (a single space)
    LPAD(last_name, LENGTH(last_name) + 1, ' ') AS full_name

FROM customer;

-- ============================================
-- Build a formatted email string using padding
-- Format: FirstName LastName <email>
-- ============================================

SELECT 
    -- RPAD pads the string on the right side
    -- LENGTH(first_name) + 1 ensures exactly one space is added after the first name
    RPAD(first_name, LENGTH(first_name) + 1) 
    
    -- RPAD pads the last_name on the right side
    -- LENGTH(last_name) + 2 ensures space and '<' are added after the last name
    -- ' <' is used as the padding string (space + '<')
    || RPAD(last_name, LENGTH(last_name) + 2, ' <') 
    
    -- RPAD pads the email on the right side
    -- LENGTH(email) + 1 ensures '>' is appended at the end
    -- '>' is the padding character
    || RPAD(email, LENGTH(email) + 1, '>') AS full_email

FROM customer;

-- ============================================
-- Format film category and clean description
-- ============================================

SELECT 
  -- Convert category name to uppercase and concatenate with film title
  -- Format: CATEGORY: Title
  CONCAT(UPPER(c.name), ': ', f.title) AS film_category,
  
  -- Step 1: LEFT() → Extract first 50 characters of the description
  -- Step 2: RTRIM() → Remove trailing whitespace
  -- Step 3: TRIM() → Remove any remaining leading/trailing whitespace
  TRIM(RTRIM(LEFT(f.description, 50))) AS film_desc

FROM
  film AS f
  INNER JOIN film_category AS fc
    ON f.film_id = fc.film_id
  INNER JOIN category AS c
    ON fc.category_id = c.category_id;

-- ============================================
-- Truncate description without cutting words
-- ============================================

SELECT
  -- Concatenate category and title
  UPPER(c.name) || ': ' || f.title AS film_category,

  -- Step 1: Take first 50 characters
  -- Step 2: Find last space using REVERSE + POSITION
  -- Step 3: Cut text at that position
  LEFT(
    f.description,
    50 - POSITION(' ' IN REVERSE(LEFT(f.description, 50)))
  ) AS film_desc

FROM
  film AS f
  INNER JOIN film_category AS fc
    ON f.film_id = fc.film_id
  INNER JOIN category AS c
    ON fc.category_id = c.category_id;

-- ============================================
-- Select films that contain the word 'GOLD'
-- ============================================

SELECT *
FROM film
WHERE title LIKE '%GOLD%';

-- The LIKE operator is used to search for patterns in text.

-- The % symbol is a wildcard that represents zero, one, or many characters.

-- Pattern: '%GOLD%'

-- - The first % → allows any characters BEFORE 'GOLD'
-- - The second % → allows any characters AFTER 'GOLD'

-- This means:
-- → The word 'GOLD' can appear anywhere in the title.

-- ============================================
-- Convert film descriptions into tsvector format
-- ============================================

SELECT 
    -- to_tsvector() converts plain text into a searchable vector format
    -- It processes the text by:
    -- 1. Removing common stop words (e.g., "the", "is", "a")
    -- 2. Applying stemming (reducing words to their root form)
    -- 3. Storing each term with its position in the text
    to_tsvector(description)

FROM film;

-- ============================================
-- Retrieve metadata for the "rating" column
-- in the "film" table
-- ============================================

SELECT column_name, data_type, udt_name
FROM INFORMATION_SCHEMA.COLUMNS 
WHERE column_name = 'rating' 
  AND table_name = 'film';


-- ============================================
-- Retrieve information about a custom ENUM type
-- ============================================

SELECT *
FROM pg_type
WHERE typname = 'mpaa_rating';

-- ============================================
-- Select the film title, inventory id, and whether
-- the inventory item is currently held by a customer
-- ============================================

SELECT
    f.title,
    i.inventory_id,
    
    -- Call the user-defined function with inventory_id
    -- This function returns whether the inventory item
    -- is currently held by a customer
    inventory_held_by_customer(i.inventory_id) AS held_by_cust

FROM film AS f

-- Join the film table to the inventory table
INNER JOIN inventory AS i
    ON f.film_id = i.film_id;


-- ============================================
-- Filter inventory items currently held by a customer
-- ============================================

SELECT 
    f.title, 
    i.inventory_id,
    
    -- Determine whether the inventory is held by a customer
    inventory_held_by_customer(i.inventory_id) AS held_by_cust

FROM film AS f 
INNER JOIN inventory AS i 
    ON f.film_id = i.film_id 

WHERE
    -- Only include rows where the function returns a value (not NULL)
    inventory_held_by_customer(i.inventory_id) IS NOT NULL;

-- ============================================
-- Enable pg_trgm extension for fuzzy text search
-- ============================================

CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- ============================================
-- Retrieve all installed PostgreSQL extensions
-- ============================================

SELECT *
FROM pg_extension;

-- ============================================
-- Calculate similarity between film titles
-- and a target string using Levenshtein distance
-- ============================================

SELECT  
  title, 
  description, 
  
  -- levenshtein() calculates the number of edits required
  -- to transform one string into another
  levenshtein(title, 'JET NEIGHBOR') AS distance

FROM film

-- Sort results by similarity (lower distance = more similar)
ORDER BY 3;



-- ============================================
-- Full-text search in film descriptions
-- Match records containing both "Astounding" and "Drama"
-- ============================================

SELECT
    title,
    description
FROM film
WHERE
    -- Convert the description into a tsvector
    -- @@ checks whether the tsvector matches the tsquery
    to_tsvector(description) @@ to_tsquery('Astounding & Drama');



    -- ============================================
-- Full-text search combined with similarity ranking
-- ============================================

SELECT 
  title, 
  description, 
  
  -- Calculate similarity between description and target phrase
  similarity(description, 'Astounding Drama')

FROM film 

WHERE 
  -- Filter rows that contain both "Astounding" and "Drama"
  to_tsvector(description) @@ to_tsquery('Astounding & Drama') 

-- Order results by similarity (higher = more relevant)
ORDER BY 
  similarity(description, 'Astounding Drama') DESC;