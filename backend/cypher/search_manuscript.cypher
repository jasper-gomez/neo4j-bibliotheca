// Script for searching/retreiving manuscripts based on various criteria

MATCH (m:Manuscript)
WHERE ($query IS NULL OR trim($query) = ""
        OR toLower(m.title) CONTAINS toLower(trim($query))
        OR toLower(coalesce(m.abstract, "")) CONTAINS toLower(trim($query)))
    AND ($publicationYear IS NULL OR m.publicationYear = $publicationYear)
    AND ($authorName IS NULL OR trim($authorName) = "" OR EXISTS {
            MATCH (p:Person)-[:AUTHORED]->(m)
            WHERE toLower(p.name) CONTAINS toLower(trim($authorName))
        })
    AND ($adviserName IS NULL OR trim($adviserName) = "" OR EXISTS {
            MATCH (adv:Person)-[:ADVISED]->(m)
            WHERE toLower(adv.name) CONTAINS toLower(trim($adviserName))
        })
    AND ($keyword IS NULL OR trim($keyword) = "" OR EXISTS {
            MATCH (m)-[:HAS_KEYWORD]->(k:Keyword)
            WHERE toLower(k.name) CONTAINS toLower(trim($keyword))
        })
    AND ($sdgCode IS NULL OR size($sdgCode) = 0 OR EXISTS {
            MATCH (m)-[:CONTRIBUTES_TO]->(s:SDG)
            WHERE s.id IN [X in $sdgCode | toInteger(X)]
        })




OPTIONAL MATCH (a:Person)-[rel:AUTHORED]->(m)
WITH m, a, rel ORDER BY rel.authorOrder ASC
WITH m, collect(DISTINCT CASE
    WHEN a IS NOT NULL THEN {
        magid: a.magid,
        name: a.name
    }
END) AS authors



OPTIONAL MATCH (adv:Person)-[:ADVISED]->(m)
WITH m, authors, collect(DISTINCT CASE
    WHEN adv IS NOT NULL THEN {
        magid: adv.magid,
        name: adv.name
    }
END) AS advisers



OPTIONAL MATCH (m)-[:HAS_KEYWORD]->(k:Keyword)
WITH m, authors, advisers, collect(DISTINCT k.name) AS keywords



RETURN  m.title AS title,
        m.publicationYear AS publicationYear,
        m.filePath AS filePath,
        m.abstract AS abstract,
        authors,
        advisers,
        keywords
ORDER BY m.publicationYear DESC, m.title ASC;