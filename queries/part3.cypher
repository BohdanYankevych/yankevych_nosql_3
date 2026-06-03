// ==========================================
// PART 3 — CYPHER QUERIES
// ==========================================


// 1. Фільми жанру Thriller із середнім рейтингом вище 4.0

MATCH (m:Movie)-[:HAS_GENRE]->(:Genre {name: "Thriller"})
MATCH (m)<-[r:RATED]-()
WITH m, avg(r.rating) AS avgRating, count(r) AS ratingsCount
WHERE avgRating > 4.0 AND ratingsCount >= 10
RETURN m.title,
       round(avgRating, 2) AS avgRating,
       ratingsCount
ORDER BY avgRating DESC;


// 2. Користувачі, які поставили оцінку 5 більш ніж 50 фільмам

MATCH (u:User)-[r:RATED]->(m:Movie)
WHERE r.rating = 5
WITH u, count(m) AS fiveStarMovies
WHERE fiveStarMovies > 50
RETURN u.userId,
       fiveStarMovies
ORDER BY fiveStarMovies DESC;


// 3. Фільми, які користувачі 1 і 2 обидва оцінили високо

MATCH (u1:User {userId: 1})-[r1:RATED]->(m:Movie)<-[r2:RATED]-(u2:User {userId: 2})
WHERE r1.rating >= 4 AND r2.rating >= 4
RETURN m.title,
       r1.rating AS user1Rating,
       r2.rating AS user2Rating
ORDER BY m.title;


// 4. Жанри зі стабільно високими оцінками

MATCH (m:Movie)-[:HAS_GENRE]->(g:Genre)
MATCH (m)<-[r:RATED]-()
WITH g.name AS genre,
     avg(r.rating) AS avgRating,
     count(r) AS ratingsCount
WHERE ratingsCount >= 100
RETURN genre,
       round(avgRating, 2) AS avgRating,
       ratingsCount
ORDER BY avgRating DESC;


// 5. Рекомендація: користувачі зі схожими смаками також дивилися

MATCH (target:User {userId: 1})-[r1:RATED]->(liked:Movie)<-[r2:RATED]-(similar:User)
WHERE r1.rating >= 4 AND r2.rating >= 4 AND target <> similar

MATCH (similar)-[r3:RATED]->(rec:Movie)
WHERE r3.rating >= 4
  AND NOT (target)-[:RATED]->(rec)

RETURN rec.title,
       round(avg(r3.rating), 2) AS avgRating,
       count(DISTINCT similar) AS similarUsers
ORDER BY similarUsers DESC, avgRating DESC
LIMIT 10;


// 6. Найкоротший шлях між двома користувачами через спільні фільми

MATCH path = shortestPath(
  (u1:User {userId: 1})-[:RATED*..6]-(u2:User {userId: 2})
)
RETURN path,
       length(path) AS pathLength;