CREATE CONSTRAINT manuscript_id_unique IF NOT EXISTS
FOR (m:Manuscript) REQUIRE m.magid IS UNIQUE;

CREATE CONSTRAINT person_id_unique IF NOT EXISTS
FOR (p:Person) REQUIRE p.magid IS UNIQUE;

CREATE CONSTRAINT keyword_name_unique IF NOT EXISTS
FOR (k:Keyword) REQUIRE k.name IS UNIQUE;


CREATE TEXT INDEX concept_name_text_idx IF NOT EXISTS
FOR (c:Concept) ON (c.name);