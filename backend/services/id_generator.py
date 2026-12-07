import secrets
from neo4j.exceptions import ConstraintError

# Crockford Base32 alphabet (excludes i, l, o, u to avoid visual ambiguity)
CROCKFORD_BASE32 = "0123456789abcdefghjkmnpqrstvwxyz"

# ID Dictionaries for college codes and collaboration codes
COLLEGE_CODES = { # For manuscripts
    "JHS": "0",   
    "SHS": "1",   
    "CBA": "2",
    "CCS": "3",
    "CHSS": "4",
    "CON": "5",
    "CSEA": "6",
    "COE": "7",
    "COL": "8",
    "GS": "9",
}

DEPT_CODE = {
    "CCS": {
        "DACA": "A",
        "DCS": "B",
        "DOI": "C",
    },
}

COLLAB_CODES = {
    "cross": "X",
    "reserved": "Y",
    "central": "Z",
}





def generate_manus_magid(college_code: str, dept_code: str, collab_code: str, pub_year: int, sem_num: int, prefix: str = "magid/") -> str:
    length = 7  # Length of the random suffix

    college_code_val = COLLEGE_CODES.get(college_code, "3")
    dept_code_val = DEPT_CODE.get(dept_code, "A")
    collab_code_val = COLLAB_CODES.get(collab_code, "Z")
    pub_year_val = pub_year % 100
    suffix = "".join(secrets.choice(CROCKFORD_BASE32) for _ in range(length))

    # Follows the format: magid/[collab_combination].[pub_year+sem_num].[seq_string]
    return f"{prefix}{collab_code_val}.{pub_year_val}{sem_num}.{suffix}"





def generate_person_magid(prefix: str = "magid/") -> str:

    length = 10  # Length of the random suffix

    suffix = "".join(secrets.choice(CROCKFORD_BASE32) for _ in range(length))

    # Follows the format: magid/[10 random chars]
    return f"{prefix}{suffix}"






def create_manuscript_with_generated_id(driver, cypher_create_query: str, payload: dict, max_retries: int = 5):
    for attempt in range(max_retries):
        
        college_code = payload.get("college_code", "CCS")
        dept_code = payload.get("dept_code", "A")
        collab_code = payload.get("collab_code", "central")
        pub_year = payload.get("pub_year", 2024)
        sem_num = payload.get("sem_num", 1)

        candidate_id = generate_manus_magid(college_code, dept_code, collab_code, pub_year, sem_num)

        try:
            records, _, _ = driver.execute_query(
                cypher_create_query,
                parameters_={**payload, "magid": candidate_id},
                database_="neo4j",
            )
            return records[0]["magid"]
        except ConstraintError:
            # Collision occurred; retry with a new random ID
            if attempt == max_retries - 1:
                raise RuntimeError("Failed to generate a unique magid after multiple attempts.")