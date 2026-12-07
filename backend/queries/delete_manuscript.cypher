// ==============================================================
// IMPORTANT: This is applicable for System Administrators only.
// ==============================================================

// Deleted relationships will preserve author and adviser nodes so that `magid` is preserved for future use
MATCH (m:Manuscript {magid: $magid})
OPTIONAL MATCH (m)<-[:AUTHORED]-(author:Person)
WHERE NOT (author)-[:AUTHORED]->(:Manuscript) OR NOT (author)-[:ADVISED]->(:Manuscript)
DETACH DELETE m 


RETURN "Manuscript and its relationships deleted successfully." AS message;