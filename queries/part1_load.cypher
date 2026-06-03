// ==========================================
// PART 1 — LOAD DATA
// ==========================================

// 1. Очистити базу

MATCH (n)
DETACH DELETE n;


// 2. Створити індекси

CREATE INDEX movie_id_index
IF NOT EXISTS
FOR (m:Movie)
ON (m.movieId);

CREATE INDEX user_id_index
IF NOT EXISTS
FOR (u:User)
ON (u.userId);

CREATE INDEX genre_name_index
IF NOT EXISTS
FOR (g:Genre)
ON (g.name);


// 3. Завантажити фільми

LOAD CSV WITH HEADERS
FROM 'file:///movies.csv'
AS row

MERGE (m:Movie {movieId: toInteger(row.movieId)})
SET m.title = row.title;


// 4. Завантажити жанри та зв’язки Movie -> Genre

LOAD CSV WITH HEADERS
FROM 'file:///movies.csv'
AS row

MATCH (m:Movie {movieId: toInteger(row.movieId)})
WITH m, split(row.genres, "|") AS genres

UNWIND genres AS genreName

MERGE (g:Genre {name: genreName})
MERGE (m)-[:HAS_GENRE]->(g);


// 5. Завантажити користувачів з ratings.csv

LOAD CSV WITH HEADERS
FROM 'file:///ratings.csv'
AS row

MERGE (u:User {userId: toInteger(row.userId)});


// 6. Завантажити рейтинги User -> Movie

LOAD CSV WITH HEADERS
FROM 'file:///ratings.csv'
AS row

MATCH (u:User {userId: toInteger(row.userId)})
MATCH (m:Movie {movieId: toInteger(row.movieId)})

MERGE (u)-[r:RATED]->(m)
SET r.rating = toFloat(row.rating),
    r.timestamp = toInteger(row.timestamp);