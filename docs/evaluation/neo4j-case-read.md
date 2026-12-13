# Neo4j case read: profile before and after

Open work plan step 8. Produced by `make neo4j-profile` on 2026-12-13
(dev laptop, Neo4j in Docker; one run, so treat the times as indicative).
Synthetic case from E2 (generator v2, seed 7): N = 2000 items,
5704 graph nodes, 16128 edges. Wall time is the full read into
the API's graph shape, median of 9 after 2 warm-ups. Both reads were checked
to return exactly the same nodes (with their properties) and edges.

|        | Query                                                  |  Rows | DB hits | Median read |
| ------ | ------------------------------------------------------ | ----: | ------: | ----------: |
| Before | one undirected `(e)-[r]-(n)` from every item           | 23914 |  592918 |     3902 ms |
| After  | items, then their edges outward, then edges into items | 18128 |  300855 |     1457 ms |

Speed-up: 2.68x.

Why: every relationship the graph writer creates starts at an Evidence node. The undirected pattern
returned each item-to-item edge twice (once from each end) and shipped the far node in full every
time. The directed read returns each edge once and names the far item by id. The indexes were
already in place (`Evidence.caseId`, unique `Evidence.id`) and both plans use them, so no index was
added.
