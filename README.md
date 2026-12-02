# AO3 Fan Fiction Archive Database

A PostgreSQL relational database modelled on [Archive of Our Own (AO3)](https://archiveofourown.org), a website where fans publish fan fiction based on books, films, TV shows, games and more.

Built for the UTS subject 32606 Database (Spring 2026).

## What it models

- An **author** publishes many **works**. Each work has exactly one author.
- Each work belongs to one **fandom** and is made of one or more **chapters**.
- A work can be part of a **series** of related works, or stand alone.
- A work can have many **additional tags** (e.g. Angst, Fluff) and many **relationships** (character pairings). Each tag or relationship can be used by many works.
- Each fandom has its own **characters**, and fandoms are grouped into categories (Anime & Manga, Movies, TV Shows, Video Games, etc.).

## Entity Relationship Diagram

![ERD](docs/erd.png)

## Tables

| Table | Purpose |
|---|---|
| `AO3_Author` | Authors, identified by email |
| `AO3_Fandom` | Fandoms and their category |
| `AO3_Series` | Series that group related works |
| `AO3_Work` | Works (stories), linked to author, fandom and series |
| `AO3_Chapter` | Chapters of each work, with word counts |
| `AO3_Character` | Characters belonging to each fandom |
| `AO3_AdditionalTags` | Tags such as Angst or Romance |
| `AO3_Relationship` | Character pairings |
| `AO3_Work_AdditionalTags` | Junction table: works ↔ tags (many-to-many) |
| `AO3_Work_Relationship` | Junction table: works ↔ relationships (many-to-many) |

## Key features

- **Primary and foreign keys** across 10 tables, including two many-to-many relationships resolved with junction tables
- **CHECK constraints** for data integrity, including regex validation of email addresses and fixed value sets for ratings and fandom categories
- **ON DELETE rules** chosen per relationship:
  - `CASCADE`: deleting an author removes their works and chapters
  - `RESTRICT`: a fandom cannot be deleted while works still use it
  - `SET NULL`: deleting a series keeps its works but clears the link
- **View** `AO3_WorkSummary`, joining works, authors and fandoms into one summary

## Example queries

`queries.sql` includes:

1. Filtering and sorting on a single table
2. `NATURAL JOIN` across a junction table
3. The same query written as a cross product with a join condition
4. Aggregation with `GROUP BY` and `HAVING` (chapters and total words per work)
5. A subquery with `NOT IN` (works without a given tag)
6. A self-join to find pairs of works that share the same relationship
7. Querying the view

It also includes **tests** that check the constraints work: invalid inserts that should be rejected by the `CHECK` constraints, and `ON DELETE` tests run inside transactions and rolled back.

## How to run

Requires PostgreSQL.

```bash
psql -d your_database -f schema.sql
psql -d your_database -f queries.sql
```

`schema.sql` drops existing tables first, so it can be run repeatedly.

## Possible improvements

- Add `UNIQUE (WorkNo, ChapterNo)` so a work cannot have two chapters with the same number, and require `ChapterNo >= 1`
- Replace `NATURAL JOIN` with explicit `JOIN ... ON` so queries don't break if column names change
- Use `NOT EXISTS` instead of `NOT IN` in subqueries to handle `NULL` values safely
- Link relationships to the characters they include

## Project files

```
ao3-database/
├── README.md
├── schema.sql          Tables, constraints, view and sample data
├── queries.sql         Example queries and constraint tests
└── docs/
    ├── erd.png         Entity relationship diagram
    └── presentation.pdf
```