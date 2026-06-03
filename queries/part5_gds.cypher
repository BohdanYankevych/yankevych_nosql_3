// ==========================================
// PART 5 — GRAPH DATA SCIENCE
// ==========================================


// ==========================================
// 5.1 PageRank на графі фільмів
// ==========================================

// Очистити старі CO_RATED, якщо були
MATCH ()-[co:CO_RATED]-()
DELETE co;


// Крок 1: матеріалізуємо ребра Movie-Movie
MATCH (m1:Movie)<-[r1:RATED]-(u:User)-[r2:RATED]->(m2:Movie)
WHERE r1.rating >= 4
  AND r2.rating >= 4
  AND id(m1) < id(m2)
WITH m1, m2, count(u) AS weight
WHERE weight >= 5
WITH m1, m2, weight
ORDER BY weight DESC
LIMIT 50000
MERGE (m1)-[co:CO_RATED]-(m2)
SET co.weight = weight;


// Перевірка кількості CO_RATED
MATCH ()-[co:CO_RATED]-()
RETURN count(co) AS coRatedRelationships;


// Крок 2: створюємо проєкцію movieGraph
CALL gds.graph.project(
  'movieGraph',
  'Movie',
  {
    CO_RATED: {
      orientation: 'UNDIRECTED',
      properties: 'weight'
    }
  }
)
YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;


// Крок 3: PageRank
CALL gds.pageRank.stream('movieGraph', {
  relationshipWeightProperty: 'weight'
})
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).title AS movie,
       score
ORDER BY score DESC
LIMIT 10;


// Крок 4: видаляємо проєкцію movieGraph та тимчасові ребра
CALL gds.graph.drop('movieGraph');

MATCH ()-[co:CO_RATED]-()
DELETE co;


// ==========================================
// 5.2 Louvain для користувачів
// ==========================================

// Очистити старі SIMILAR, якщо були
MATCH ()-[sim:SIMILAR]-()
DELETE sim;


// Крок 1: матеріалізуємо ребра User-User
MATCH (u1:User)-[r1:RATED]->(m:Movie)<-[r2:RATED]-(u2:User)
WHERE r1.rating >= 4
  AND r2.rating >= 4
  AND id(u1) < id(u2)
WITH u1, u2, count(m) AS weight
WHERE weight >= 3
WITH u1, u2, weight
ORDER BY weight DESC
LIMIT 50000
MERGE (u1)-[sim:SIMILAR]-(u2)
SET sim.weight = weight,
    sim.distance = 1.0 / weight;


// Перевірка кількості SIMILAR
MATCH ()-[sim:SIMILAR]-()
RETURN count(sim) AS similarRelationships;


// Крок 2: створюємо проєкцію userSimilarity
CALL gds.graph.project(
  'userSimilarity',
  'User',
  {
    SIMILAR: {
      orientation: 'UNDIRECTED',
      properties: 'weight'
    }
  }
)
YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;


// Крок 3: Louvain — найбільші спільноти
CALL gds.louvain.stream('userSimilarity', {
  relationshipWeightProperty: 'weight'
})
YIELD nodeId, communityId
WITH gds.util.asNode(nodeId) AS user, communityId
RETURN communityId,
       count(user) AS usersCount
ORDER BY usersCount DESC
LIMIT 10;


// Крок 4: жанри для найбільших спільнот
CALL gds.louvain.stream('userSimilarity', {
  relationshipWeightProperty: 'weight'
})
YIELD nodeId, communityId
WITH gds.util.asNode(nodeId) AS user, communityId

MATCH (user)-[r:RATED]->(m:Movie)-[:HAS_GENRE]->(g:Genre)
WHERE r.rating >= 4

WITH communityId, g.name AS genre, count(*) AS genreCount
ORDER BY communityId, genreCount DESC

RETURN communityId,
       collect({genre: genre, count: genreCount})[0..3] AS topGenres
ORDER BY communityId
LIMIT 10;


// Крок 5: видаляємо проєкцію userSimilarity
CALL gds.graph.drop('userSimilarity');


// ==========================================
// 5.3 Dijkstra / shortest path між користувачами
// ==========================================

// Створюємо проєкцію userGraph для shortest path
CALL gds.graph.project(
  'userGraph',
  'User',
  {
    SIMILAR: {
      orientation: 'UNDIRECTED',
      properties: 'distance'
    }
  }
)
YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;


// Dijkstra між userId 1 і userId 2
MATCH (source:User {userId: 1}),
      (target:User {userId: 2})

CALL gds.shortestPath.dijkstra.stream('userGraph', {
  sourceNode: source,
  targetNode: target,
  relationshipWeightProperty: 'distance'
})
YIELD totalCost, nodeIds

RETURN
  totalCost,
  [nodeId IN nodeIds | gds.util.asNode(nodeId).userId] AS userPath;


// Видаляємо проєкцію userGraph та тимчасові ребра
CALL gds.graph.drop('userGraph');

MATCH ()-[sim:SIMILAR]-()
DELETE sim;