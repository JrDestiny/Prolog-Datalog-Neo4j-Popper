// (c) One query per class. Every class is a condition on three numbers computed from
//     the HAS_PRIME_FACTOR relationships of each integer:
//       distinctPrimes = number of relationships      totalExp = sum of exponents
//       maxExp         = largest exponent

// Prime: one prime, exponent 1
MATCH (n:Number)-[r:HAS_PRIME_FACTOR]->(:Prime)
WITH n, count(r) AS distinctPrimes, sum(r.exponent) AS totalExp, max(r.exponent) AS maxExp
WHERE distinctPrimes = 1 AND totalExp = 1
RETURN n.value AS `integer`
ORDER BY `integer`;

// Prime power: exactly one distinct prime (primes included)
MATCH (n:Number)-[r:HAS_PRIME_FACTOR]->(:Prime)
WITH n, count(r) AS distinctPrimes, sum(r.exponent) AS totalExp, max(r.exponent) AS maxExp
WHERE distinctPrimes = 1
RETURN n.value AS `integer`
ORDER BY `integer`;

// Semiprime: exponents add up to 2 (p*q or p^2)
MATCH (n:Number)-[r:HAS_PRIME_FACTOR]->(:Prime)
WITH n, count(r) AS distinctPrimes, sum(r.exponent) AS totalExp, max(r.exponent) AS maxExp
WHERE totalExp = 2
RETURN n.value AS `integer`
ORDER BY `integer`;

// Sphenic: three distinct primes, total exponent 3 (so each exponent is 1)
MATCH (n:Number)-[r:HAS_PRIME_FACTOR]->(:Prime)
WITH n, count(r) AS distinctPrimes, sum(r.exponent) AS totalExp, max(r.exponent) AS maxExp
WHERE distinctPrimes = 3 AND totalExp = 3
RETURN n.value AS `integer`
ORDER BY `integer`;

// Square-free: no exponent above 1
MATCH (n:Number)-[r:HAS_PRIME_FACTOR]->(:Prime)
WITH n, count(r) AS distinctPrimes, sum(r.exponent) AS totalExp, max(r.exponent) AS maxExp
WHERE maxExp = 1
RETURN n.value AS `integer`
ORDER BY `integer`;

// (d) All classes in ONE table: classification | integers | count
MATCH (n:Number)-[r:HAS_PRIME_FACTOR]->(:Prime)
WITH n, count(r) AS distinctPrimes, sum(r.exponent) AS totalExp, max(r.exponent) AS maxExp
WITH n, [cls IN [
    CASE WHEN distinctPrimes = 1 AND totalExp = 1 THEN 'Prime' END,
    CASE WHEN distinctPrimes = 1                  THEN 'Prime power' END,
    CASE WHEN totalExp = 2                        THEN 'Semiprime' END,
    CASE WHEN distinctPrimes = 3 AND totalExp = 3 THEN 'Sphenic' END,
    CASE WHEN maxExp = 1                          THEN 'Square-free' END
  ] WHERE cls IS NOT NULL] AS classes
UNWIND classes AS classification
WITH classification, n ORDER BY n.value
RETURN classification, collect(n.value) AS integers, count(n) AS howMany
ORDER BY classification;

// Materialise the result as BELONGS_TO relationships (needed for the visualisation)
MATCH (n:Number)-[r:HAS_PRIME_FACTOR]->(:Prime)
WITH n, count(r) AS distinctPrimes, sum(r.exponent) AS totalExp, max(r.exponent) AS maxExp
WITH n, [cls IN [
    CASE WHEN distinctPrimes = 1 AND totalExp = 1 THEN 'Prime' END,
    CASE WHEN distinctPrimes = 1                  THEN 'Prime power' END,
    CASE WHEN totalExp = 2                        THEN 'Semiprime' END,
    CASE WHEN distinctPrimes = 3 AND totalExp = 3 THEN 'Sphenic' END,
    CASE WHEN maxExp = 1                          THEN 'Square-free' END
  ] WHERE cls IS NOT NULL] AS classes
UNWIND classes AS classification
MATCH (c:Category {name: classification})
MERGE (n)-[:BELONGS_TO]->(c);

// Integers in more than one class (and those in none)
MATCH (n:Number)
OPTIONAL MATCH (n)-[:BELONGS_TO]->(c:Category)
WITH n, c ORDER BY c.name
WITH n, collect(c.name) AS classes
RETURN n.value AS `integer`, classes, size(classes) AS memberships
ORDER BY `integer`;
