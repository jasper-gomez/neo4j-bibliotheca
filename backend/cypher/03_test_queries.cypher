// Query B: Find all manuscripts advised by a specific faculty member
MATCH (adv:Person {name: $adviser})-[:ADVISED]->(m:Manuscript)
WHERE toLower(adv.name) CONTAINS toLower($adviser)
RETURN m.magid, m.title, m.publicationYear
ORDER BY m.publicationYear DESC;

// Works
MATCH (m:Manuscript)-[r]->(target)
RETURN m, type(r) AS rel, labels(target) AS targetLabels, target;

// Test 1: Does the parent concept exist? Works
MATCH (parent:Concept)
WHERE toLower(parent.name) CONTAINS toLower($concept)
RETURN parent;

// Clearing Test data
MATCH (m:Manuscript {magid: "magid/dcs.260oiw6vgj"})
DETACH DELETE m;

MATCH (p:Person)
WHERE p.name IN ["Carlos Reyes", "Maria Santos"]
DETACH DELETE p;


// Loop that creates SDG nodes from 1 to 17
WITH range(1, 17) as sdgIds
UNWIND sdgIds as sdgId
MERGE (s:SDG {id: sdgId})
SET s.name = CASE sdgId
    WHEN 1 THEN "No Poverty"
    WHEN 2 THEN "Zero Hunger"
    WHEN 3 THEN "Good Health and Well-being"
    WHEN 4 THEN "Quality Education"
    WHEN 5 THEN "Gender Equality"
    WHEN 6 THEN "Clean Water and Sanitation"
    WHEN 7 THEN "Affordable and Clean Energy"
    WHEN 8 THEN "Decent Work and Economic Growth"
    WHEN 9 THEN "Industry, Innovation and Infrastructure"
    WHEN 10 THEN "Reduced Inequalities"
    WHEN 11 THEN "Sustainable Cities and Communities"
    WHEN 12 THEN "Responsible Consumption and Production"
    WHEN 13 THEN "Climate Action"
    WHEN 14 THEN "Life Below Water"
    WHEN 15 THEN "Life on Land"
    WHEN 16 THEN "Peace, Justice and Strong Institutions"
    WHEN 17 THEN "Partnerships for the Goals"
END;