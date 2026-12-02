# Database model and verification notes

## Models

The Oracle edition uses object types, references, a separate order-item table, inventory rows, triggers and routines that calculate totals. The MongoDB edition stores order lines inside order documents and builds indexes on the fixture collections.

## Verified MongoDB fixture load

| Collection | Records |
| --- | ---: |
| users | 12 |
| suppliers | 5 |
| products | 10 |
| orders | 6 |
| inventory | 10 |

The empty database load on MongoDB 8.0.17 produced nine indexes. To check an isolated local instance after importing, use `db.orders.countDocuments()` and `db.orders.getIndexes()` in mongosh. The repository contains synthetic fixture inputs. Oracle objects and PL/SQL were reviewed statically, and Oracle runtime verification remains pending.
