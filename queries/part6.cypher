// ==========================================
// PART 6 — INDEXES & PERFORMANCE
// ==========================================


// 1. Створення індексу для назв фільмів

CREATE INDEX movie_title_index
IF NOT EXISTS
FOR (m:Movie)
ON (m.title);


// 2. Створення індексу для userId

CREATE INDEX user_id_index
IF NOT EXISTS
FOR (u:User)
ON (u.userId);


// 3. Перевірка створених індексів

SHOW INDEXES;


// 4. PROFILE: пошук фільму за title

PROFILE
MATCH (m:Movie {title:'Forrest Gump (1994)'})
RETURN m;


// 5. PROFILE: пошук користувача за userId

PROFILE
MATCH (u:User {userId:414})
RETURN u;


// 6. PROFILE: пошук рейтингів конкретного користувача

PROFILE
MATCH (u:User {userId:414})-[r:RATED]->(m:Movie)
RETURN m.title,
       r.rating
LIMIT 20;

