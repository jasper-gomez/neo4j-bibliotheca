// Script for updating a manuscript's information based on its magid
MATCH (m:Manuscript {magid: $magid})
SET m.title = $title,
    m.publicationYear = $publicationYear,
    m.abstract = $abstract,
    m.authors = $authors,
    m.advisers = $advisers,
    m.filePath = $filePath,
    m.sdgs = $sdgs

RETURN m;