# Football Accessories Database

A University of Sunderland Advanced Data Technologies project that models users, suppliers, products, inventory and orders for a football accessories retailer. It implements the domain in Oracle and MongoDB to compare object-relational and document database approaches.

| File | Contents |
| --- | --- |
| [FootballDB.sql](FootballDB.sql) | Oracle object types, inheritance, VARRAYs, object references between orders and order items, constraints, sequences, PL/SQL triggers and routines, and synthetic fixtures |
| [FootballDB.js](FootballDB.js) | MongoDB collections, indexes, embedded order items and indexes |

## Setup

Use a new disposable Oracle schema with privileges to create types, tables, sequences and PL/SQL routines. Run `@FootballDB.sql` from SQLcl or SQL*Plus. For MongoDB, connect to an empty disposable local database and use `mongosh <database> --file FootballDB.js`. The scripts are designed for a first run on empty databases. The portfolio copy removes the original startup drop statements and uses synthetic user and supplier identities.

## Verification

MongoDB Community 8.0.17 and mongosh 2.5.9 loaded the script into an empty loopback-only database. It produced 12 users, 5 suppliers, 10 products, 6 orders and 10 inventory records. Nine indexes were present across the five collections, including MongoDB's automatic primary indexes. JavaScript syntax also passed `node --check`.

Oracle verification is pending. The official ARM64 Oracle Free image was still unavailable after the bounded download retry. Schema creation, triggers, functions and procedures were reviewed statically.

Both versions use fictional fixture identities. Email addresses use the reserved `example.invalid` domain and phone numbers use the fictional 555-01xx range. The initial historical Oracle seed file used two city-level labels attached only to synthetic users. The current script uses a generic location and order IDs in its fixture comments.

## Technical walkthrough

![Architecture and verification diagram](docs/architecture.png)

[Read the implementation and verification notes](docs/technical-notes.md).

## Coursework and portfolio edition

The original coursework compares the same retail domain across Oracle and MongoDB. I defined the entities, wrote the schema and fixture scripts, and investigated which data to reference or embed. The public technical walkthrough includes example MongoDB verification output and the Oracle object-model rationale. Historical screenshots and fixture displays from the archived report remain private.

The [selected original coursework pages](docs/academic-report-excerpts.pdf) explain the retail scenario and the migration from Oracle object relations to MongoDB documents. They are design evidence. The runtime verification scope is recorded above.
