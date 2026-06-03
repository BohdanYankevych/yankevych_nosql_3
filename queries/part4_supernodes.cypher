// ==========================================
// PART 4 — SUPERNODES
// ==========================================

// 1. Топ-10 найпопулярніших фільмів

MATCH (m:Movie)<-[r:RATED]-()
RETURN m.title,
       count(r) AS ratingsCount
ORDER BY ratingsCount DESC
LIMIT 10;


// ==========================================
// 2. Найбільший supernode
// ==========================================

MATCH (m:Movie)<-[r:RATED]-()
WITH m, count(r) AS ratingsCount
ORDER BY ratingsCount DESC
LIMIT 1
RETURN m.title,
       ratingsCount;


// ==========================================
// 3. Аналіз продуктивності через PROFILE
// ==========================================

PROFILE
MATCH (m:Movie)<-[r:RATED]-()
RETURN count(r);


// ==========================================
// 4. Фільми з найбільшою кількістю зв’язків
// ==========================================

MATCH (m:Movie)<-[r:RATED]-()
RETURN m.title,
       count(r) AS ratingsCount
ORDER BY ratingsCount DESC
LIMIT 20;


// ==========================================
// 5. Користувачі з найбільшою кількістю оцінок
// ==========================================

MATCH (u:User)-[r:RATED]->()
RETURN u.userId,
       count(r) AS ratingsCount
ORDER BY ratingsCount DESC
LIMIT 20;


// ==========================================
// 6. Загальна статистика графа
// ==========================================

MATCH (u:User)
WITH count(u) AS users

MATCH (m:Movie)
WITH users, count(m) AS movies

MATCH ()-[r:RATED]->()
RETURN users,
       movies,
       count(r) AS ratings;


// ==========================================
// 7. Жанри з найбільшою кількістю фільмів
// ==========================================

MATCH (g:Genre)<-[:HAS_GENRE]-(m:Movie)
RETURN g.name AS genre,
       count(m) AS moviesCount
ORDER BY moviesCount DESC;


// ==========================================
// 8. PROFILE: обхід від жанру до фільмів
// ==========================================

PROFILE
MATCH (:Genre {name:'Drama'})<-[:HAS_GENRE]-(m:Movie)
RETURN m.title
LIMIT 20;