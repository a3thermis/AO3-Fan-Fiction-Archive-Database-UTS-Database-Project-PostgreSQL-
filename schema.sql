-- -- AO3 Fan Fiction Archive Database (UTS 32606 Database, Spring 2026)
-- This database is a fan fiction archive. It is based on Archive of Our Own (AO3).
-- Authors write stories. Each story belongs to one fandom.
-- A fandom is the original work that a fan story is based on.
-- Fandoms are grouped into categories, such as Anime&Manga, Books&Literature,
-- Movies, Theater, TV shows, Video Games and Uncategorized Fandoms.
-- Each story has one or more chapters.
-- A story can also belong to a series. A series groups related stories.
-- A story can have tags, like "Angst" or "Fluff".
-- A story can also have character pairings, like "Ron Weasley/Hermione Granger".
-- Each fandom has its own characters.

-- Inspiration website: https://archiveofourown.org 

/*DROP TABLES (child tables first, so this script can be run repeatedly)*/
DROP VIEW IF EXISTS AO3_WorkSummary;
DROP TABLE IF EXISTS AO3_Work_Relationship;
DROP TABLE IF EXISTS AO3_Work_AdditionalTags;
DROP TABLE IF EXISTS AO3_Chapter;
DROP TABLE IF EXISTS AO3_Work;
DROP TABLE IF EXISTS AO3_Character;
DROP TABLE IF EXISTS AO3_Series;
DROP TABLE IF EXISTS AO3_Relationship;
DROP TABLE IF EXISTS AO3_AdditionalTags;
DROP TABLE IF EXISTS AO3_FANDOM;
DROP TABLE IF EXISTS AO3_AUTHOR;

/*CREATE TABLES (parent tables first, then the tables that reference them)*/
CREATE TABLE AO3_AUTHOR (
    /*作者*/
    AuthorEmail VARCHAR(255),   /*字段名 数据类型 约束*/
    AuthorPseud VARCHAR(255) NOT NULL,  /*column_name data_type constraint*/
    CONSTRAINT PK_AUTHOR PRIMARY KEY (AuthorEmail), /*primary key constraint*/
    CONSTRAINT check_email CHECK (AuthorEmail ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$') /*CHECK constraint for email validation*/
);/*VARCHAR = variable character string*/

CREATE TABLE AO3_FANDOM (
    FandomName VARCHAR(255),
    FandomCategory VARCHAR(255) NOT NULL,
    CONSTRAINT PK_FANDOM PRIMARY KEY (FandomName),
    CONSTRAINT check_fandom_category CHECK (FandomCategory IN ('Anime&Manga', 'Books&Literature', 'Cartoons&Comics&Graphic Novels', 'Celebrities&Real People', 'Movies', 'Music&Bands', 'Other Media', 'Theater', 'TV shows', 'Video Games', 'Uncategorized Fandoms'))
);/*restrict FandomCategory to a fixed set of categories*/

CREATE TABLE AO3_AdditionalTags (
    TagName VARCHAR(255),
    CONSTRAINT PK_AdditionalTags PRIMARY KEY (TagName)
);
CREATE TABLE AO3_Relationship (
    RelationshipName VARCHAR(255),
    CONSTRAINT PK_Relationship PRIMARY KEY (RelationshipName)
);
CREATE TABLE AO3_Series (
    SeriesId SERIAL, /*SERIAL = auto-incrementing integer自动递增整数*/
    SeriesTitle VARCHAR(255) NOT NULL,
    SeriesDescription TEXT, /*TEXT = variable character string with no length limit 无限制长度文字*/
    CONSTRAINT PK_Series PRIMARY KEY (SeriesId)
    
);
CREATE TABLE AO3_Work (
    WorkNo SERIAL,
    Title VARCHAR(255) NOT NULL,
    Summary TEXT,
    Rating VARCHAR(50) NOT NULL,
    Language VARCHAR(50) NOT NULL,
    KudosCount INT NOT NULL,
    category VARCHAR(50) NOT NULL,
    AuthorEmail VARCHAR(255) NOT NULL,
    FandomName VARCHAR(255) NOT NULL,
    SeriesId INT,
    CONSTRAINT PK_Work PRIMARY KEY (WorkNo),
    CONSTRAINT check_kudosCount CHECK (KudosCount >= 0),
    CONSTRAINT check_work_rating CHECK (Rating IN ('General Audiences', 'Teen And Up Audiences', 'Mature', 'Explicit', 'Not Rated')),
    CONSTRAINT check_work_category CHECK (category IN ('F/F', 'F/M', 'Gen', 'M/M', 'Multi', 'Other')),
    /*AO3_style pairing category*/
    CONSTRAINT fk_work_author FOREIGN KEY (AuthorEmail) REFERENCES AO3_AUTHOR(AuthorEmail) ON DELETE CASCADE,
    /*every work must have exactly one author*/
    CONSTRAINT fk_work_fandom FOREIGN KEY (FandomName) REFERENCES AO3_FANDOM(FandomName) ON DELETE RESTRICT,
    /*every work must belong to one fandom; original works use fandom = 'No Fandom - Original Work'*/
    CONSTRAINT fk_work_series FOREIGN KEY (SeriesId) REFERENCES AO3_Series(SeriesId) ON DELETE SET NULL /*nullable: a work may belong to no series (0 or 1)*/
);
/*ON DELETE: CASCADE--parent row删除 → 所有引用它的child row跟着一起被删除, RESTRICT--只要还有child row在引用这个parent row，就不允许删除父行, SET NULL--parent row删除 → 所有引用它的child row的外键字段被设为NULL*/

CREATE TABLE AO3_Chapter (
    ChapterId SERIAL,
    WorkNo INT NOT NULL,
    ChapterNo INT NOT NULL,
    ChapterTitle VARCHAR(255),
    wordCount INT NOT NULL, /*INT = integer*/
    CONSTRAINT PK_Chapter PRIMARY KEY (ChapterId),
    CONSTRAINT fk_chapter_work FOREIGN KEY (WorkNo) REFERENCES AO3_Work(WorkNo) ON DELETE CASCADE,
    CONSTRAINT check_wordCount CHECK (wordCount >= 0),
    CONSTRAINT check_chapterno CHECK (ChapterNo >= 0)
);/*CHECK constraints for validation*/

CREATE TABLE AO3_Character (
    CharacterId SERIAL,
    CharacterName VARCHAR(255) NOT NULL,
    FandomName VARCHAR(255) NOT NULL,
    CONSTRAINT fk_character_fandom FOREIGN KEY (FandomName) REFERENCES AO3_FANDOM(FandomName) ON DELETE RESTRICT,
    CONSTRAINT PK_Character PRIMARY KEY (CharacterId)
);

CREATE TABLE AO3_Work_AdditionalTags (
    WorkNo INT NOT NULL,
    TagName VARCHAR(255) NOT NULL,
    CONSTRAINT PK_Work_AdditionalTags PRIMARY KEY (WorkNo, TagName), 
    CONSTRAINT fk_work_additionaltags_work FOREIGN KEY (WorkNo) REFERENCES AO3_Work(WorkNo) ON DELETE CASCADE,
    CONSTRAINT fk_work_additionaltags_tag FOREIGN KEY (TagName) REFERENCES AO3_AdditionalTags(TagName) ON DELETE CASCADE
);/*many-to-many relationship between works and additional tags*/

CREATE TABLE AO3_Work_Relationship (
    WorkNo INT NOT NULL,
    RelationshipName VARCHAR(255) NOT NULL,
    CONSTRAINT PK_Work_Relationship PRIMARY KEY (WorkNo, RelationshipName),
    CONSTRAINT fk_work_relationship_work FOREIGN KEY (WorkNo) REFERENCES AO3_Work(WorkNo) ON DELETE CASCADE,
    CONSTRAINT fk_work_relationship_relationship FOREIGN KEY (RelationshipName) REFERENCES AO3_Relationship(RelationshipName) ON DELETE CASCADE
);/*many-to-many relationship between works and relationships*/

CREATE VIEW AO3_WorkSummary AS
SELECT WorkNo, Title, AuthorPseud, FandomName, FandomCategory, KudosCount
FROM AO3_Work NATURAL JOIN AO3_AUTHOR NATURAL JOIN AO3_FANDOM;

INSERT INTO AO3_AUTHOR (AuthorEmail, AuthorPseud) VALUES
('katyonapa@gmail.com', 'katyonapa'),
('Amiy@outlook.com', 'Amiy'),
('EliAttack@gmail.com', 'EliAttack'),
('Empanad_Cosmic@gmail.com', 'Empanad_Cosmic'),
('Aric@gmail.com', 'Aric'),
('anonymous@outlook.com', 'Anonymous');

INSERT INTO AO3_FANDOM (FandomName, FandomCategory) VALUES
('Haikyuu!!', 'Anime&Manga'),
('Harry Potter', 'Books&Literature'),
('The Avengers', 'Movies'),
('Chicago', 'Theater'),
('Hacks', 'TV shows'),
('Baldur''s Gate', 'Video Games'),
('No Fandom - Original Work', 'Uncategorized Fandoms');

INSERT INTO AO3_AdditionalTags (TagName) VALUES
('Age Difference'),
('Angst'),
('Adventure'),
('Crossover'),
('Drama'),
('Fluff'),
('Hurt/Comfort'),
('Humor'),
('Romance'),
('Mystery');

INSERT INTO AO3_Relationship (RelationshipName) VALUES
('Ushijima Wakatoshi/Original Female Character(s)'),
('Oikawa Tooru/Original Female Character(s)'),
('Natasha Romanoff/James "Bucky" Barnes'),
('Harry Potter/Original Female Character(s)'),
('Sirius Black/Original Female Character(s)'),
('Ron Weasley/Hermione Granger'),
('Roxie Hart/Velma Kelly'),
('Ava Daniels/Deborah Vance'),
('Astarion/Tav'),
('Astarion/Reader'),
('Original Characters');

INSERT INTO AO3_Series (SeriesTitle, SeriesDescription) VALUES
('Haikyuu!! Series', 'A series of fanfictions based on the anime Haikyuu!!'),
('Harry Potter Series', 'A series of fanfictions based on the Harry Potter books and movies'),
('The Avengers Series', 'A series of fanfictions based on The Avengers movies'),
('Chicago Series', 'A series of fanfictions based on the musical Chicago'),
('Hacks Series', 'A series of fanfictions based on the TV show Hacks'),
('Baldur''s Gate Series', 'A series of fanfictions based on the video game Baldur''s Gate');

INSERT INTO AO3_Character (CharacterName, FandomName) VALUES
('Ushijima Wakatoshi', 'Haikyuu!!'),
('Oikawa Tooru', 'Haikyuu!!'),
('Harry Potter', 'Harry Potter'),
('Ron Weasley', 'Harry Potter'),
('Hermione Granger', 'Harry Potter'),
('Sirius Black', 'Harry Potter'),
('Natasha Romanoff', 'The Avengers'),
('James "Bucky" Barnes', 'The Avengers'),
('Roxie Hart', 'Chicago'),
('Velma Kelly', 'Chicago'),
('Ava Daniels', 'Hacks'),
('Deborah Vance', 'Hacks'),
('Astarion', 'Baldur''s Gate'),
('Tav', 'Baldur''s Gate'),
('Original Female Character(s)', 'No Fandom - Original Work');

INSERT INTO AO3_Work (Title, Summary, Rating, Language, KudosCount, category, AuthorEmail, FandomName, SeriesId) VALUES
('Leverage', 'The present is a tiny point of leverage for moving the world', 'Teen And Up Audiences', 'English', 284, 'F/M', 'katyonapa@gmail.com', 'Haikyuu!!', 1),
('To play both sides', 'Both the new love and the old flame.', 'General Audiences', 'English', 185, 'F/M', 'katyonapa@gmail.com', 'Haikyuu!!', 1),
('Alone on Cold Mountain', 'Born human, born lonely.', 'Teen And Up Audiences', 'English', 124, 'F/M', 'Amiy@outlook.com', 'Harry Potter', 2),
('The Seventh Offering','The last enemy to be defeated is death.', 'Mature', 'English', 354, 'F/M', 'EliAttack@gmail.com', 'Harry Potter', 2),
('Find Natasha Romanoff','Find her, until she finds you.', 'Mature', 'English', 412, 'F/M', 'EliAttack@gmail.com', 'The Avengers', 3),
('The Devil Dance','The devil you know is better than the devil you don''t.', 'Explicit', 'English', 298, 'F/F', 'EliAttack@gmail.com', 'Chicago', 4),
('One last Kiss','The first time I went to the Louvre, I didn''t feel awestruck. Because I had already met my own Mona Lisa.', 'Mature', 'English', 566, 'F/F', 'EliAttack@gmail.com', 'Hacks', 5),
('The Last of the Sun','The last of the sun is the first of the moon.', 'Mature', 'English', 199, 'F/M', 'EliAttack@gmail.com', 'Baldur''s Gate', 6),
('I give you the loyalty of a person who has never been loyal to anyone.','I give you the loyalty of a person who has never been loyal to anyone.', 'Mature', 'English', 412, 'F/F', 'Empanad_Cosmic@gmail.com', 'Hacks', 5),
('Ghost', 'Born in the shadows, I will die in the shadows.', 'Not Rated', 'English', 67, 'F/M', 'Amiy@outlook.com', 'Baldur''s Gate', 6),
('The Ladder to Heaven', 'I will climb it, step by step.', 'General Audiences', 'English', 89, 'F/M', 'Empanad_Cosmic@gmail.com', 'No Fandom - Original Work', NULL),
('Flipped', 'I fell for you before I even realized it.', 'Mature', 'English', 123, 'F/M', 'Amiy@outlook.com', 'Harry Potter', NULL);

INSERT INTO AO3_Chapter (WorkNo, ChapterNo, ChapterTitle, wordCount) VALUES
(1, 1, 'Chapter 1', 6500),
(1, 2, 'Chapter 2', 6530),
(1, 3, 'Chapter 3', 7445),
(1, 4, 'Chapter 4', 7500),
(1, 5, 'Chapter 5', 6958),
(2, 1, 'Chapter 1', 5800),
(2, 2, 'Chapter 2', 4300),
(2, 3, 'Chapter 3', 4432),
(3, 1, 'Chapter 1', 8200),
(4, 1, 'Chapter 1', 4500),
(4, 2, 'Chapter 2', 3560),
(4, 3, 'Chapter 3', 3500),
(4, 4, 'Chapter 4', 4000),
(5, 1, 'Chapter 1', 3345),
(5, 2, 'Chapter 2', 3566),
(5, 3, 'Chapter 3', 4089),
(5, 4, 'Chapter 4', 3677),
(5, 5, 'Chapter 5', 5000),
(6, 1, 'Chapter 1', 7500),
(7, 1, 'Chapter 1', 6000),
(8, 1, 'Chapter 1', 5500),
(9, 1, 'Chapter 1', 5433),
(9, 2, 'Chapter 2', 4589),
(10, 1, 'Chapter 1', 5500),
(10, 2, 'Chapter 2', 5891),
(10, 3, 'Chapter 3', 5432),
(11, 1, NULL, 8000),
(12, 1, 'Chapter 1', 5000);

INSERT INTO AO3_Work_AdditionalTags (WorkNo, TagName) VALUES
(1, 'Angst'),
(1, 'Romance'),
(2, 'Fluff'),
(2, 'Romance'),
(2, 'Angst'),
(3, 'Hurt/Comfort'),
(4, 'Mystery'),
(5, 'Adventure'),
(7, 'Humor'),
(8, 'Crossover'),
(9, 'Age Difference'),
(10, 'Angst'),
(11, 'Romance'),
(12, 'Fluff');

INSERT INTO AO3_Work_Relationship (WorkNo, RelationshipName) VALUES
(1, 'Ushijima Wakatoshi/Original Female Character(s)'),
(2, 'Oikawa Tooru/Original Female Character(s)'),
(3, 'Harry Potter/Original Female Character(s)'),
(3, 'Ron Weasley/Hermione Granger'),
(4, 'Sirius Black/Original Female Character(s)'),
(5, 'Natasha Romanoff/James "Bucky" Barnes'),
(6, 'Roxie Hart/Velma Kelly'),
(7, 'Ava Daniels/Deborah Vance'),
(8, 'Astarion/Tav'),
(9, 'Ava Daniels/Deborah Vance'),
(10, 'Astarion/Tav'),
(11, 'Original Characters');
