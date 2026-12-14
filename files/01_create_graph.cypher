// Graph model
//   (:Number {value})-[:HAS_PRIME_FACTOR {exponent}]->(:Prime {value})
//   (:Number)-[:BELONGS_TO]->(:Category {name})        (created by 02_classify.cypher)
// Run in Neo4j Browser (or: cat 01_create_graph.cypher | cypher-shell). Neo4j 5.x syntax.

// (a) uniqueness constraints
CREATE CONSTRAINT number_value IF NOT EXISTS FOR (n:Number) REQUIRE n.value IS UNIQUE;
CREATE CONSTRAINT prime_value  IF NOT EXISTS FOR (p:Prime)  REQUIRE p.value IS UNIQUE;
CREATE CONSTRAINT category_name IF NOT EXISTS FOR (c:Category) REQUIRE c.name IS UNIQUE;

// (a)+(b) integers, primes and exponent-carrying relationships
UNWIND [
  {n: 7, p: 7, e: 1},
  {n: 12, p: 2, e: 2},
  {n: 12, p: 3, e: 1},
  {n: 15, p: 3, e: 1},
  {n: 15, p: 5, e: 1},
  {n: 16, p: 2, e: 4},
  {n: 27, p: 3, e: 3},
  {n: 30, p: 2, e: 1},
  {n: 30, p: 3, e: 1},
  {n: 30, p: 5, e: 1},
  {n: 36, p: 2, e: 2},
  {n: 36, p: 3, e: 2},
  {n: 42, p: 2, e: 1},
  {n: 42, p: 3, e: 1},
  {n: 42, p: 7, e: 1},
  {n: 49, p: 7, e: 2},
  {n: 60, p: 2, e: 2},
  {n: 60, p: 3, e: 1},
  {n: 60, p: 5, e: 1},
  {n: 66, p: 2, e: 1},
  {n: 66, p: 3, e: 1},
  {n: 66, p: 11, e: 1},
  {n: 70, p: 2, e: 1},
  {n: 70, p: 5, e: 1},
  {n: 70, p: 7, e: 1},
  {n: 77, p: 7, e: 1},
  {n: 77, p: 11, e: 1},
  {n: 105, p: 3, e: 1},
  {n: 105, p: 5, e: 1},
  {n: 105, p: 7, e: 1},
  {n: 121, p: 11, e: 2}
] AS row
MERGE (n:Number {value: row.n})
MERGE (p:Prime  {value: row.p})
MERGE (n)-[r:HAS_PRIME_FACTOR]->(p)
SET r.exponent = row.e;

// (a) classification categories
UNWIND ['Prime', 'Prime power', 'Semiprime', 'Sphenic', 'Square-free'] AS name
MERGE (:Category {name: name});
