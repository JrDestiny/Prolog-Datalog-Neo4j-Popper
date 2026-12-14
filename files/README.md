# Integer classification by prime factorisation — four technologies, one dataset

| Folder | Technology | Question |
|---|---|---|
| `prolog/` | SWI-Prolog | Q1 |
| `datalog/` | Datalog (Soufflé) | Q2 |
| `neo4j/` | Neo4j 5 / Cypher | Q3 |
| `popper/` | Popper (ILP) | Q4 |
| `data/` | the common dataset (15 integers, factorisations, expected classes) | all |
| `scripts/` | Python used to generate files and to check expected results with sympy | — |

Common test integers: 7, 12, 15, 16, 27, 30, 36, 42, 49, 60, 66, 70, 77, 105, 121 (`data/test_integers.txt`).
Class definitions are identical everywhere (prime powers include primes; semiprimes include p²).

## How to run

**Prolog (Q1)**
```
cd prolog && swipl -q -g run_tests -t halt classify_simple.pl
swipl classify_simple.pl      ?- classify(30, C).
```

**Datalog (Q2)** – install [Soufflé](https://souffle-lang.github.io/)
```
cd datalog && souffle -D- classify.dl
```
Compare with `expected_output.txt`.

**Neo4j (Q3)** – Neo4j Desktop/AuraDB or `docker run -p7474:7474 -p7687:7687 -e NEO4J_AUTH=neo4j/password neo4j:5`
1. In Neo4j Browser (http://localhost:7474) run the statements of `neo4j/01_create_graph.cypher` (one at a time or paste all).
2. Run `02_classify.cypher` statement by statement; the "All classes in ONE table" statement gives the tabular result (compare `expected_results.csv`).
3. Run the MERGE statement that creates `BELONGS_TO`, then `03_visualise.cypher` and switch to Graph view for the screenshot.
`neo4j/graph_visualisation.png` is a *diagram* of that result produced with matplotlib, not a Neo4j screenshot.

**Popper (Q4)** – install [Popper](https://github.com/logic-and-learning-lab/Popper) (needs SWI-Prolog, clingo)
```
cd popper
for c in prime_power semiprime sphenic square_free; do python /path/to/Popper/popper.py $c; done
# copy the clauses Popper prints into learned_rules.pl, then
swipl -q -g run_tests -t halt test_learned.pl
python3 brute_force_check.py      # independent check of the hypothesis space
```

## Evidence still to be collected by you
Screenshots of: Soufflé output; Neo4j result table + graph view; Popper output for each class; `run_tests` output.
Put them in `evidence/`. See `REPORT.md` §6 for what has and has not been verified.
