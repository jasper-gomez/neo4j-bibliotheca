from pathlib import Path
from neo4j import GraphDatabase

URI = "bolt://localhost:7687"
AUTH = ("neo4j", "devpassword123")

# Load your parameterized Cypher script from disk
query_path = Path(__file__).resolve().parent.parent / "queries" / "search_manuscript.cypher"
cypher_query = query_path.read_text(encoding="utf-8")

# Example 1: Fetch by exact magid (if your search query supports it or using a dedicated get query)
get_by_id_query = """
MATCH (m:Manuscript {magid: $magid})
OPTIONAL MATCH (a:Person)-[rel:AUTHORED]->(m)
WITH m, a, rel ORDER BY rel.authorOrder ASC
WITH m, collect(DISTINCT CASE
    WHEN a IS NOT NULL THEN {
        name: a.name
    }
END) AS authors
OPTIONAL MATCH (adv:Person)-[:ADVISED]->(m)
WITH m, authors, collect(DISTINCT CASE
    WHEN adv IS NOT NULL THEN {
        name: adv.name
    }
END) AS advisers
OPTIONAL MATCH (m)-[:HAS_KEYWORD]->(k:Keyword)
WITH m, authors, advisers, collect(DISTINCT k.name) AS keywords
OPTIONAL MATCH (m)-[:HAS_SDGS]->(s:SDG)
WITH m, authors, advisers, keywords, collect(DISTINCT s.id) AS sdgs
RETURN  m.title AS title,
        m.publicationYear AS publicationYear,
        m.abstract AS abstract,
        m.filePath AS filePath,
        authors,
        advisers,
        keywords,
        sdgs
"""

with GraphDatabase.driver(URI, auth=AUTH) as driver:
    driver.verify_connectivity()

    records, _, _ = driver.execute_query(
        get_by_id_query,
        parameters_={"magid": "MS-2026-TEST-01"},
        database_="neo4j",
    )
    print("By magid:", [dict(r) for r in records])

    # Example 2: Multi-filter search with unused filters set to None
    search_records, _, _ = driver.execute_query(
        cypher_query,
        parameters_={
            "query": None,
            "publicationYear": None,
            "authorName": None,
            "adviserName": None,
            "keyword": "energy",
            "sdgCode": None,
        },
        database_="neo4j",
    )
    print("By keyword:", [dict(r) for r in search_records])