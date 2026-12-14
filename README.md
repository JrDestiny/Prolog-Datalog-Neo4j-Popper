# Prolog-Datalog-Neo4j-Popper
 Technical report — classifying integers by prime factorisation (Prolog, Datalog, Neo4j, Popper)

## 1. Problem and common dataset
Each integer N > 1 has a unique factorisation N = p₁^e₁ ⋯ p_k^e_k. Every class is a condition on three
numbers derived from it: **k** (distinct primes), **t = Σ eᵢ** (primes with repetition) and **m = max eᵢ**.

| Class | Condition |
|---|---|
| Prime | k = 1 and t = 1 |
| Prime power | k = 1 (p^e, e ≥ 1, so primes are included) |
| Semiprime | t = 2 (p·q or p²) |
| Sphenic | k = 3 and t = 3 (p·q·r, distinct) |
| Square-free | m = 1 |

All four systems use the same 15 integers. Expected classification (computed independently with sympy, `scripts/common.py`):

| N | Factorisation | Prime | Prime power | Semiprime | Sphenic | Square-free | # classes |
|---|---|:-:|:-:|:-:|:-:|:-:|:-:|
| 7 | 7 | ✓ | ✓ |  |  | ✓ | 3 |
| 12 | 2^2·3 |  |  |  |  |  | 0 |
| 15 | 3·5 |  |  | ✓ |  | ✓ | 2 |
| 16 | 2^4 |  | ✓ |  |  |  | 1 |
| 27 | 3^3 |  | ✓ |  |  |  | 1 |
| 30 | 2·3·5 |  |  |  | ✓ | ✓ | 2 |
| 36 | 2^2·3^2 |  |  |  |  |  | 0 |
| 42 | 2·3·7 |  |  |  | ✓ | ✓ | 2 |
| 49 | 7^2 |  | ✓ | ✓ |  |  | 2 |
| 60 | 2^2·3·5 |  |  |  |  |  | 0 |
| 66 | 2·3·11 |  |  |  | ✓ | ✓ | 2 |
| 70 | 2·5·7 |  |  |  | ✓ | ✓ | 2 |
| 77 | 7·11 |  |  | ✓ |  | ✓ | 2 |
| 105 | 3·5·7 |  |  |  | ✓ | ✓ | 2 |
| 121 | 11^2 |  | ✓ | ✓ |  |  | 2 |

Integers in more than one class: all except 12, 16, 27, 36, 60 (12, 36, 60 are in none; 16 and 27 are only prime powers). 7 is in three classes; 15, 30, 42, 49, 66, 70, 77, 105, 121 are in two.

## 2. Datalog design (Q2)
* **Stored relation:** `factor(n, p, e)`, one fact per (integer, prime) pair, e.g. `factor(12,2,2). factor(12,3,1).`
* **Derived helper relations:** `distinct_primes(n,k)`, `total_exp(n,t)`, `max_exp(n,m)` using Soufflé aggregates (`count`, `sum`, `max`).
* **Class rules:** one rule per class, e.g. `sphenic(n) :- distinct_primes(n,3), total_exp(n,3).`
* **Queries:** each class relation is an output relation; `classification`, `multiple_classes`, `no_class` give the combined view.
* **Facts vs. derived knowledge (Q2e).** Facts (the extensional database) are what we *assert*: they are input and never change unless we edit them. Rules (the intensional database) say what *follows* from facts; the engine computes the least fixed point, i.e. all tuples derivable by repeatedly applying the rules. `sphenic(30)` is never written down, yet it is true because three `factor` facts for 30 exist with exponent total 3. Consequences: (i) new classes cost one rule, not new data; (ii) if a fact is corrected, every derived result updates on re-evaluation; (iii) the derived tables are always consistent with the facts. Unlike Prolog, evaluation is bottom-up and set-oriented, always terminates (no function symbols), and the order of rules/facts is irrelevant.

## 3. Neo4j design (Q3)
* **Nodes:** `(:Number {value})`, `(:Prime {value})`, `(:Category {name})`.
* **Relationships:** `(:Number)-[:HAS_PRIME_FACTOR {exponent}]->(:Prime)`; `(:Number)-[:BELONGS_TO]->(:Category)`.
* **Queries:** one Cypher query per class aggregates the relationships of each Number (`count(r)`, `sum(r.exponent)`, `max(r.exponent)`) and filters with the conditions of §1; one combined query returns a table *classification | integers | count*; a MERGE query materialises `BELONGS_TO`.
* **How the graph supports classification (Q3e).** The factorisation *is* the graph: the number of outgoing `HAS_PRIME_FACTOR` edges is k, the sum of the edge property `exponent` is t, its maximum is m. In the diagram (`neo4j/graph_visualisation.png`) 12 has two edges (exp 2 and exp 1) → t=3, not in any class; 30 has three edges of exponent 1 → sphenic and square-free; 49 has one edge with exponent 2 → prime power and semiprime; 77 has two edges of exponent 1 → semiprime, square-free; 105 shares primes 3, 5, 7 with 30 and 49/77, showing that primes are shared nodes, so "which integers are divisible by 7" is a one-hop traversal.

## 4. Popper design (Q4)
* **Background knowledge** (`bk.pl`): `num_distinct/2`, `total_exp/2`, `max_exp/2` for integers 2–130, plus constants `one/1, two/1, three/1`.
* **Examples** (`exs.pl`): training integers 2–64, labelled `pos`/`neg` for four targets: prime_power, semiprime, sphenic, square_free. Held-out test set: 65–130 (includes 66, 70, 77, 105, 121 from the common dataset; 60 *is* in the training set because it is the key negative that separates sphenic from "any three distinct primes").
* **Bias** (`bias.pl`): one head predicate, six body predicates, types `int`/`count`, `max_vars(4)`, `max_body(4)`, `max_clauses(1)`.
* **Expected learned rules** (smallest consistent programs, from `brute_force_output.txt`):
```prolog
prime_power(A) :- num_distinct(A,B), one(B).       % or total_exp(A,B), max_exp(A,B)
semiprime(A)   :- total_exp(A,B), two(B).
sphenic(A)     :- num_distinct(A,B), total_exp(A,B), three(B).
square_free(A) :- max_exp(A,B), one(B).            % or num_distinct(A,B), total_exp(A,B)
```
Sphenic is interesting: `total_exp = num_distinct` says "every exponent is 1" and the constant 3 says "three primes".
* **Testing (Q4e):** `test_learned.pl` checks the rules on 65–130. My brute-force enumeration of the same hypothesis space shows every smallest consistent clause has 0 errors on the 66 held-out integers.
* **How Popper learns (Q4f).** Popper uses *learning from failures*. A generator (an answer-set program) proposes a candidate program inside the hypothesis space defined by the bias. A tester runs it with Prolog against the examples and the BK. If it fails (misses positives or covers negatives) Popper derives *constraints* from the failure: e.g. a clause that covers a negative example is "too general", so every clause that is a generalisation of it is pruned; one that misses positives is "too specific", so its specialisations are pruned. The generator is called again with these constraints until it returns the smallest program that covers all positives and no negatives. Inductive = rules are *hypotheses* generalised from examples; they are as good as the examples and bias (with too few negatives Popper would happily learn "three distinct primes" for sphenic, since 60 is the only training negative that breaks it). Deductive Prolog/Datalog take hand-written rules and derive consequences, which are guaranteed by the rules; Popper goes the other way, from observed consequences (labelled examples) to the rules, and the result needs validation on unseen data.

## 5. Findings and comparison
| | Prolog | Datalog | Neo4j | Popper |
|---|---|---|---|---|
| Representation | list of factors | relation `factor/3` | edges with exponent | derived properties as BK |
| Rule source | hand-written | hand-written | hand-written queries | learned from examples |
| Evaluation | top-down, backtracking | bottom-up, all-at-once | pattern matching + aggregation | generate-and-test |
| Strength | concise pattern matching | declarative, terminates | visual, relational queries | discovers rules |
| Weakness | order/termination issues | needs aggregates/arithmetic | not a logic engine | needs good BK & examples |

All four encodings express the same k / t / m conditions, which is why the results are identical.

## 6. Verification status (honest statement)
* **Verified here:** ground truth for all integers (sympy); the claim that the Popper-style smallest consistent rules are correct on the held-out set (`brute_force_check.py`).
* **Not executed here:** Soufflé, Neo4j, Popper and SWI-Prolog were unavailable in the environment where these files were written, so the Datalog output, Cypher results and the exact clauses Popper prints are *expected values*, not captured output. Run the commands in the README and insert screenshots under `evidence/`. If a tool reports a syntax error (Soufflé and Popper versions differ slightly in syntax), fix it and note it in the report.
