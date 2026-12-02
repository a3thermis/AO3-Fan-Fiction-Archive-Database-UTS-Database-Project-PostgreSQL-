-- AO3 Fan Fiction Archive Database: example queries and tests
-- Run schema.sql first, then this file (PostgreSQL).

------------------------------------------------------------
-- Query 1: simple query on one table
-- Works with more than 400 kudos, or not in any series. Most kudos first.
------------------------------------------------------------
SELECT Title, KudosCount
FROM AO3_Work
WHERE KudosCount > 400 OR SeriesId IS NULL
ORDER BY KudosCount DESC;

------------------------------------------------------------
-- Query 2: NATURAL JOIN
-- Every work tagged Angst or Romance, with the tag name.
------------------------------------------------------------
SELECT Title, TagName
FROM AO3_Work NATURAL JOIN AO3_Work_AdditionalTags
WHERE TagName IN ('Angst', 'Romance')
ORDER BY Title, TagName;

------------------------------------------------------------
-- Query 3: equivalent cross product
-- Same question as Query 2, written with an explicit join condition.
------------------------------------------------------------
SELECT Title, TagName
FROM AO3_Work, AO3_Work_AdditionalTags
WHERE AO3_Work.WorkNo = AO3_Work_AdditionalTags.WorkNo
  AND TagName IN ('Angst', 'Romance')
ORDER BY Title, TagName;

------------------------------------------------------------
-- Query 4: GROUP BY and HAVING
-- Chapter count and total word count per work, for works with more than
-- two chapters. Most words first.
------------------------------------------------------------
SELECT Title, COUNT(*) AS NumberOfChapters, SUM(wordCount) AS TotalWords
FROM AO3_Work NATURAL JOIN AO3_Chapter
GROUP BY WorkNo, Title
HAVING COUNT(*) > 2
ORDER BY TotalWords DESC;

------------------------------------------------------------
-- Query 5: subquery
-- Works that do NOT have the tag Romance.
------------------------------------------------------------
SELECT Title
FROM AO3_Work
WHERE WorkNo NOT IN (SELECT WorkNo
                     FROM AO3_Work_AdditionalTags
                     WHERE TagName = 'Romance')
ORDER BY WorkNo;

------------------------------------------------------------
-- Query 6: self-join (a cross product NATURAL JOIN cannot express)
-- Every pair of different works that share the same relationship.
------------------------------------------------------------
SELECT r1.RelationshipName, w1.Title AS Work1, w2.Title AS Work2
FROM AO3_Work_Relationship r1, AO3_Work_Relationship r2,
     AO3_Work w1, AO3_Work w2
WHERE r1.RelationshipName = r2.RelationshipName
  AND r1.WorkNo < r2.WorkNo
  AND r1.WorkNo = w1.WorkNo
  AND r2.WorkNo = w2.WorkNo;

------------------------------------------------------------
-- Query 7: using the view
-- Works with more than 300 kudos, from the AO3_WorkSummary view.
------------------------------------------------------------
SELECT WorkNo, AuthorPseud, FandomName, FandomCategory, KudosCount
FROM AO3_WorkSummary
WHERE KudosCount > 300
ORDER BY KudosCount DESC;