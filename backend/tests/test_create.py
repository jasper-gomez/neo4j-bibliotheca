from pathlib import Path
from neo4j import GraphDatabase

URI = "bolt://localhost:7687"
AUTH = ("neo4j", "devpassword123")

# Load your parameterized Cypher script from disk
query_path = Path(__file__).resolve().parent.parent / "queries" / "create_manuscript.cypher"
cypher_query = query_path.read_text(encoding="utf-8")

# Define the exact parameter dictionary matching your $parameters
payload = {
    "magid": "magid/dcs.260.oiw6vgj",
    "title": "System Dynamics Modeling of Campus Energy Consumption",
    "publicationYear": 2026,
    "publicationType": "Thesis",
    "filePath": "/uploads/MS-2026-TEST-01.pdf",
    "authors": [
        {
            "magid": "magid/st0081gbkt",
            "name": "Carlos Reyes",
            "role": "student",
            "orcid": "0000-0003-1122-3344",
            "order": 1,
        },
        {
            "magid": "magid/fa6ioms6g5",
            "name": "Maria Santos",
            "role": "faculty",
            "orcid": None,
            "order": 2,
        },
    ],
    "advisers": [
        {
            "magid": "magid/fa6ioms6g5",
            "name": "Maria Santos",
        }
    ],
    "keywords": ["energy modeling", "campus sustainability", "simulation", "system dynamics"],
    "sdgs": [
        {
            "id": 9,
            "name": "Industry, Innovation and Infrastructure",
        },
        {
            "id": 11,
            "name": "Sustainable Cities and Communities",
        },
        {
            "id": 17,
            "name": "Partnerships for the Goals",
        }
    ],
    "abstract": "This thesis explores the application of system dynamics modeling to analyze and optimize energy consumption patterns within a university campus setting. The study aims to identify key factors influencing energy usage and propose strategies for enhancing sustainability.",
}

with GraphDatabase.driver(URI, auth=AUTH) as driver:
    driver.verify_connectivity()
    records, summary, _ = driver.execute_query(
        cypher_query,
        parameters_=payload,
        database_="neo4j",
    )
    print("Created/Updated:", [dict(r) for r in records])
    print("Nodes created:", summary.counters.nodes_created)
    print("Relationships created:", summary.counters.relationships_created)