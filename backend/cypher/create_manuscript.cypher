// Parameters:
// $magid (String), $title (String), $publicationYear (Integer), $publicationType (String), $filePath (String)
// $authors (List of Maps: [{name: "Juan Dela Cruz", order: 1}, ...])
// $advisers (List of Strings: ["Maria Santos"])
// $keywords (List of Strings: ["Agent-Based Modeling", "Healthcare"])
// $sdgs (List of Maps: [{id: 1, name: "No Poverty"}, ...])

MERGE (m:Manuscript {magid: $magid})
SET m.title = $title,
    m.publicationYear = $publicationYear,
    m.publicationType = $publicationType,
    m.filePath = $filePath,
    m.abstract = $abstract,
    m.updatedAt = datetime()

// 1. Link Authors with authorOrder property
WITH DISTINCT m
CALL (m) {
    UNWIND $authors AS auth
    MERGE (p:Person {magid: auth.magid})
    ON CREATE SET   p.name = auth.name, 
                    p.role = auth.role,
                    p.orcid = auth.orcid
    ON MATCH SET    p.name = coalesce(auth.name, p.name), 
                    p.role = coalesce(auth.role, p.role),
                    p.orcid = coalesce(p.orcid, auth.orcid)
    MERGE (p)-[r:AUTHORED]->(m)
    SET r.authorOrder = auth.order
}


// 2. Link Advisers
WITH DISTINCT m
CALL (m) {
    UNWIND $advisers AS adv
    MERGE (p:Person {magid: adv.magid})
    ON CREATE SET   p.name = adv.name,
                    p.role = coalesce(adv.role, "faculty")
    ON MATCH SET    p.name = coalesce(adv.name, adv.name),
                    p.role = coalesce(adv.role, adv.role)
    MERGE (p)-[:ADVISED]->(m)
}



// 3. Link Keywords (canonical :Keyword nodes shared across manuscripts)
WITH DISTINCT m
CALL (m) {
    UNWIND $keywords AS rawKeyword
    WITH m, toLower(trim(rawKeyword)) AS cleanKeyword
    WHERE cleanKeyword <> ""
    MERGE (k:Keyword {name: cleanKeyword})
    MERGE (m)-[:HAS_KEYWORD]->(k)
}


// 4. Link Sustainable Development Goals (SDGs)
WITH DISTINCT m
CALL (m) {
    UNWIND coalesce($sdgs, []) AS sdg
    MATCH (s:SDG {id: sdg.id})
    MERGE (m)-[:CONTRIBUTES_TO]->(s)
} 


RETURN m.magid AS magid, m.title AS title, m.publicationYear AS publicationYear, m.filePath AS filePath;