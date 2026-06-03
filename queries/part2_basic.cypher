// ==========================================
// PART 2 — BASIC QUERIES
// ==========================================


// 1. Кількість фільмів

MATCH (m:Movie)
RETURN count(m) AS movies;


// 2. Кількість користувачів

MATCH (u:User)
RETURN count(u) AS users;


// 3. Кількість рейтингів

MATCH ()-[r:RATED]->()
RETURN count(r) AS ratings;


// 4. Перегляд прикладу графа

MATCH (u:User)-[r:RATED]->(m:Movie)
RETURN u, r, m
LIMIT 25;


// 5. Перші 10 фільмів

MATCH (m:Movie)-[:HAS_GENRE]->(g:Genre)
RETURN m.movieId,
       m.title,
       collect(g.name) AS genres
LIMIT 10;


// 6. Перші 10 рейтингів

MATCH (u:User)-[r:RATED]->(m:Movie)
RETURN u.userId,
       m.title,
       r.rating,
       r.timestamp
LIMIT 10;