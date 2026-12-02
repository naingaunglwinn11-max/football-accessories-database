# Football Accessories Database

A University of Sunderland Advanced Data Technologies project that models users, suppliers, products, inventory and orders for a football accessories retailer. It implements the domain in Oracle and MongoDB to compare object-relational and document database approaches.

| File | Contents |
| --- | --- |
| [FootballDB.sql](FootballDB.sql) | Oracle object types, inheritance, VARRAYs, object references between orders and order items, constraints, sequences, PL/SQL triggers and routines, synthetic fixtures and reporting queries |
| [FootballDB.js](FootballDB.js) | MongoDB collections, indexes, embedded order data and aggregation examples |

## Setup

Use a new disposable Oracle schema with privileges to create types, tables, sequences and PL/SQL routines. Run `@FootballDB.sql` from SQLcl or SQL*Plus. For MongoDB, connect to an empty disposable local database and use `mongosh <database> --file FootballDB.js`. The scripts are designed for a first run on empty databases. The portfolio copy removes the original startup drop statements and uses synthetic user and supplier identities.

## Verification

Three local source copies contained identical Oracle and MongoDB scripts. The MongoDB script passed `node --check FootballDB.js`. JavaScript syntax checking does not establish MongoDB operator behavior or query results. Oracle and MongoDB server execution was unavailable during this review. Schema creation, trigger enforcement and query outputs remain runtime checks.
