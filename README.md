# Neo4j MovieLens Graph Database Project

## Overview

This project demonstrates graph modeling, graph querying, graph traversal, graph analytics, and performance analysis using Neo4j and the MovieLens dataset.

The goal of the project is to explore how graph databases can be used for recommendation systems, similarity analysis, community detection, shortest-path calculations, and comparison with relational SQL databases.

## Dataset

MovieLens Latest Small dataset was used.

Dataset statistics after import:

* Users: 610
* Movies: 9,742
* Ratings: 100,836

---

# Part 1 — Graph Schema Design

## Graph Model

```text
(User {userId})
        |
        | RATED {rating, timestamp}
        v
(Movie {movieId, title, genres})
```

A possible extended schema would be:

```text
(User {userId})
        |
        | RATED {rating, timestamp}
        v
(Movie {movieId, title})
        |
        | HAS_GENRE
        v
(Genre {name})
```

## Which Entities Became Nodes and Relationships

The main entities of the dataset are users and movies, so they were modeled as nodes. Users have their own identity through `userId`, and movies have their own identity through `movieId`, `title`, and genre information.

The rating was modeled as a relationship:

```text
(User)-[:RATED {rating, timestamp}]->(Movie)
```

This is a natural graph representation because a rating exists only as a connection between a user and a movie. It also allows direct traversal from a user to rated movies and from a movie to users who rated it.

## Why Rating is a Relationship Instead of a Separate Node

A rating could technically be modeled as a separate node, for example:

```text
(User)-[:GAVE]->(Rating)-[:FOR]->(Movie)
```

However, in this project, the rating does not need to exist independently. It only stores properties of the interaction between a user and a movie: `rating` and `timestamp`.

Modeling ratings as relationships makes queries shorter and more efficient. For example, recommendation queries and shortest-path queries can directly traverse from users to movies through `RATED` relationships. If ratings were separate nodes, most queries would require additional hops, making the graph more complex and traversal more expensive.

## Why Genres Could Be Separate Nodes

In this implementation, genres are stored as a property inside `Movie` nodes. This works for a small dataset, but for larger datasets it is often better to model genres as separate nodes:

```text
(Movie)-[:HAS_GENRE]->(Genre)
```

This would make genre-based queries more natural and efficient. For example, finding all Thriller movies could be done by traversing directly to the `Genre` node instead of checking whether `"Thriller"` exists inside a list property. It would also support better recommendations based on shared genres.

---

# Part 2 — Data Loading

The MovieLens dataset was imported into Neo4j using Cypher and `LOAD CSV`.

The import process included:

1. Creating `Movie` nodes.
2. Creating `User` nodes.
3. Creating `RATED` relationships between users and movies.
4. Creating indexes to improve lookup performance.
5. Verifying that data was loaded correctly.

Indexes were created before loading relationships so that Neo4j could find users and movies faster when creating `RATED` relationships.

Dataset statistics after loading:

```text
Users: 610
Movies: 9,742
Ratings: 100,836
```

## Screenshots

* `screenshots/part2_graph.png`
* `screenshots/part2_movies_count.png`

---

# Part 3 — Cypher Queries

Several analytical and recommendation-oriented Cypher queries were implemented.

## Implemented Queries

1. Thriller movies with average rating above 4.0.
2. Users who rated more than 50 movies with 5 stars.
3. Movies highly rated by both User 1 and User 2.
4. Genres with consistently high ratings.
5. Recommendation query based on similar users.
6. Shortest path between users.

## Query 1 — Thriller Movies with High Average Rating

This query finds movies connected to the Thriller genre and calculates their average rating. Movies are returned only if their average rating is above 4.0 and they have at least 10 ratings.

This prevents movies with only one or two high ratings from dominating the result.

## Query 2 — Users with Many 5-Star Ratings

This query finds users who gave a rating of 5 to more than 50 movies. It helps identify very active users with many highly positive ratings.

These users may strongly influence recommendation results because they are connected to many movies through high ratings.

## Query 3 — Movies Highly Rated by Both User 1 and User 2

This query finds movies that both User 1 and User 2 rated highly. It is a simple example of finding overlap between users through shared movie preferences.

In graph form, this is naturally expressed as:

```text
User 1 → Movie ← User 2
```

## Query 4 — Genres with Consistently High Ratings

This query groups movies by genre and calculates average ratings per genre. It helps identify genres that receive consistently good ratings across many ratings.

A minimum rating count threshold is used so that the result is more reliable.

## Query 5 — Recommendation Query

The recommendation query finds users who liked the same movies as the target user and then recommends other movies those similar users rated highly.

The logic is natural in a graph database because it follows relationships:

```text
Target User → Liked Movie ← Similar User → Recommended Movie
```

In SQL, the same logic would require several self-joins on the ratings table.

## Query 6 — Shortest Path Between Users

The shortest path query finds how User 1 and User 2 are connected through the graph of users and movies.

This demonstrates how graph databases can explore indirect connections between entities.

## Path Interpretation

### Length 2

```text
User → Movie → User
```

Both users rated the same movie. This means they are directly connected through one shared movie.

### Length 4

```text
User → Movie → User → Movie → User
```

Users are connected through another user and two movies. This means their preferences are not directly identical, but they belong to a chain of related rating behavior.

### Length 6

```text
User → Movie → User → Movie → User → Movie → User
```

Users are connected through a longer chain of ratings. This demonstrates the small-world structure of the graph: even users who did not rate the same movies directly can still be connected through a short sequence of users and movies.

## Screenshots

* `screenshots/part3_query1.png`
* `screenshots/part3_query5_recommendations.png`
* `screenshots/part3_shortest_path.png`

---

# Part 4 — Supernodes Analysis

## What is a Supernode?

A supernode is a node with significantly more relationships than the average node in the graph.

In this dataset, very popular movies become supernodes because many users rated them. These nodes have a high degree and can make traversal queries more expensive.

## Top Movies by Number of Ratings

The most connected movies in the dataset include:

* Forrest Gump (1994)
* The Shawshank Redemption (1994)
* Pulp Fiction (1994)
* The Silence of the Lambs (1991)
* The Matrix (1999)

## Largest Supernode

The largest supernode identified was:

```text
Forrest Gump (1994)
329 ratings
```

This movie has the highest number of incoming `RATED` relationships from users.

## Why Supernodes Matter

Supernodes can negatively impact query performance because graph traversal through these nodes requires Neo4j to inspect many relationships.

Indexes help Neo4j find starting nodes quickly, but once traversal begins, Neo4j still has to process connected relationships. Therefore, a query that touches a very popular movie may expand into hundreds of relationships.

## Optimization Strategies

Possible strategies for reducing the impact of supernodes include:

* Limiting traversal depth.
* Filtering relationships by rating.
* Using thresholds such as `rating >= 4`.
* Materializing similarity relationships.
* Using Graph Data Science projections for analytical workloads.
* Separating recommendation workloads from transactional graph queries.

## Screenshots

* `screenshots/part4_top_movies.png`
* `screenshots/part4_biggest_supernode.png`
* `screenshots/part4_graph_stats.png`

---

# Part 5 — Graph Data Science

Neo4j Graph Data Science was used to run graph algorithms on projected graphs.

The following algorithms were used:

1. PageRank
2. Louvain Community Detection
3. Dijkstra Shortest Path

---

## 5.1 Movie Similarity Graph

A movie-to-movie similarity graph was created using co-rated movies.

Two movies were connected with a `CO_RATED` relationship if users rated both movies highly. The relationship property `weight` represents how many users rated both movies with a rating of 4 or higher.

The graph was projected into GDS as:

```text
Movie -- CO_RATED {weight} -- Movie
```

Projection statistics:

```text
Nodes: 9,742 movies
Relationships: 100,000 CO_RATED relationships
```

## Screenshots

* `screenshots/part5_corated_created.png`
* `screenshots/part5_movie_graph_projection.png`
* `screenshots/part5_movie_graph_visualization.png`

---

## 5.2 PageRank

PageRank was executed on the movie similarity graph.

PageRank identifies movies that are not only connected to many other movies, but connected to other important movies in the graph.

A high PageRank score does not simply mean that a movie is popular. It means that the movie is structurally important in the similarity network.

## Interpretation

Movies with high PageRank are central in the preference graph. They are often co-rated highly with other important movies and can be useful as strong recommendation anchors.

This is different from simple rating count because PageRank considers the quality and importance of connections, not only their quantity.

## Screenshot

* `screenshots/part5_pagerank.png`

---

## 5.3 Louvain Community Detection

A user similarity graph was created based on shared highly rated movies.

Two users were connected with a `SIMILAR` relationship if they rated several of the same movies highly.

The graph was projected into GDS as:

```text
User -- SIMILAR {weight} -- User
```

Projection statistics:

```text
Users: 610
Similarity relationships: 100,000
```

Louvain Community Detection found groups of users with similar movie preferences.

## Largest Communities

Detected communities included:

| Community ID | Users |
| ------------ | ----- |
| 248          | 234   |
| 602          | 194   |
| 428          | 146   |

## Interpretation

The detected communities represent groups of users with similar movie preferences and rating behavior.

This is useful for recommendation systems because recommendations can be generated not only from individual similar users, but also from the larger community to which a user belongs.

## Screenshot

* `screenshots/part5_user_projection.png`
* `screenshots/part5_louvain.png`

---

## 5.4 Dijkstra Shortest Path

Dijkstra shortest path was used to find the shortest weighted path between User 1 and User 2 in the user similarity graph.

The `distance` property was calculated as:

```text
distance = 1.0 / weight
```

This means that stronger similarity produces a smaller distance.

## Result

```text
User 1 → User 414 → User 249 → User 2
```

Total distance:

```text
0.0883
```

## Interpretation

The relatively short path demonstrates a small-world structure within the recommendation graph.

Although User 1 and User 2 may not be directly connected by strong similarity, they are connected through a short chain of highly similar users. This supports the idea that users in the movie-rating graph are connected through relatively few intermediaries.

## Screenshot

* `screenshots/part5_dijkstra.png`

---

# Part 6 — Graph vs SQL Analysis

## Graph vs SQL

Graph databases are especially strong for relationship-heavy problems such as recommendations, similarity analysis, community detection, and shortest-path search.

The recommendation query from Part 3 is a good example. In Neo4j, it can be naturally written as a traversal:

```text
Target User → Liked Movie ← Similar User → Recommended Movie
```

This structure directly matches the logic of the problem. The graph query follows relationships between users and movies.

In SQL, the same logic would require several joins over the same ratings table. A simplified SQL equivalent could look like this:

```sql
SELECT rec.title,
       AVG(r3.rating) AS avgRating,
       COUNT(DISTINCT r2.userId) AS similarUsers
FROM ratings r1
JOIN ratings r2
     ON r1.movieId = r2.movieId
JOIN ratings r3
     ON r2.userId = r3.userId
JOIN movies rec
     ON r3.movieId = rec.movieId
WHERE r1.userId = 1
  AND r1.rating >= 4
  AND r2.rating >= 4
  AND r3.rating >= 4
  AND r3.movieId NOT IN (
      SELECT movieId
      FROM ratings
      WHERE userId = 1
  )
GROUP BY rec.title
ORDER BY similarUsers DESC, avgRating DESC
LIMIT 10;
```

This SQL query is possible, but it is more complex and harder to read. If the traversal depth increases, the SQL version becomes even more difficult because it requires more self-joins or recursive queries.

In Neo4j, the same idea remains readable because the query follows the actual graph structure.

## Where Graph Databases Are Less Effective

Graph databases are not always the best solution. Relational databases are usually better for reporting, business intelligence, large table exports, and simple aggregations over the entire dataset.

For example, calculating average ratings for all movies, producing rating distribution reports, exporting CSV files, or building dashboards can be simpler in SQL. SQL databases are highly optimized for tabular operations using `GROUP BY`, joins, indexes, and analytical query planners.

In this MovieLens dataset, tasks such as global rating statistics, monthly rating reports, or user activity summaries would be a better fit for a relational database.

## Schema Improvements

Several schema improvements could accelerate specific queries from Part 3.

First, genres could be modeled as separate nodes:

```text
(Movie)-[:HAS_GENRE]->(Genre)
```

This would improve Query 1 and Query 4 because genre-based filtering would become a graph traversal instead of checking a genre value stored inside a movie property.

Second, user similarity relationships could be materialized:

```text
(User)-[:SIMILAR {weight, distance}]->(User)
```

This would improve Query 5 because recommendations would not need to calculate similar users from scratch every time. The graph could directly traverse from a target user to similar users and then to recommended movies.

Third, indexes on frequently searched properties such as `Movie(movieId)`, `Movie(title)`, and `User(userId)` help reduce lookup costs for queries that start from a specific movie or user.

---

# Indexes & Performance

Indexes were created for frequently searched properties.

Created indexes:

```cypher
CREATE INDEX movie_title_index
IF NOT EXISTS
FOR (m:Movie)
ON (m.title);
```

```cypher
CREATE INDEX user_id_index
IF NOT EXISTS
FOR (u:User)
ON (u.userId);
```

Indexes were verified using:

```cypher
SHOW INDEXES;
```

The indexes were reported as `ONLINE`.

`PROFILE` was used to inspect query execution plans. Neo4j used `NodeIndexSeek` for movie lookup and user lookup, confirming that indexed access was used instead of full node scans.

---

# Project Structure

```text
queries/
├── part1_load.cypher
├── part2_basic.cypher
├── part3.cypher
├── part4_supernodes.cypher
├── part5_gds.cypher
└── part6.cypher

screenshots/
├── part2_graph.png
├── part2_movies_count.png
├── part3_query1.png
├── part3_query5_recommendations.png
├── part3_shortest_path.png
├── part4_biggest_supernode.png
├── part4_graph_stats.png
├── part4_top_movies.png
├── part5_corated_created.png
├── part5_dijkstra.png
├── part5_louvain.png
├── part5_movie_graph_projection.png
├── part5_movie_graph_visualization.png
├── part5_pagerank.png
└── part5_user_projection.png

docker-compose.yml
README.md
```

---

# Technologies Used

* Neo4j 5 Community Edition
* Cypher Query Language
* Neo4j Graph Data Science
* APOC Procedures
* Docker
* MovieLens Latest Small Dataset

---

# Author

**Bohdan Yankevych**

Course: **NoSQL & Vector Databases**

Neo4j MovieLens Graph Analytics Project
