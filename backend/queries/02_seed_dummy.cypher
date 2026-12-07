// Create People, Manuscript
MERGE (author:Person {magid: "magid/8tujf6st4n"})
SET author.name = "Jasper Gomez"
MERGE (adviser:Person {magid: "magid/9uvkg7tu5o"})
SET adviser.name = "Ian Peter Lastimosa"
MERGE (m:Manuscript {
    magid: "magid/yosf.261.ouar7ba",
    title: "A Simulation-Based Approach to Modeling the Spread of Infectious Diseases",
    publicationYear: 2025,
    publicationType: "Thesis",
    filePath: "/path/to/manuscript.pdf",
    abstract: "This thesis presents a simulation-based approach to modeling the spread of infectious diseases. The study utilizes agent-based modeling techniques to simulate the interactions between individuals and the transmission dynamics of diseases within a population. The model incorporates various factors such as social behavior, vaccination strategies, and public health interventions to assess their impact on disease spread. The findings provide insights into effective strategies for controlling outbreaks and inform public health policy decisions."
})



// Wire relationships
MERGE (author)-[:AUTHORED]->(m)
MERGE (adviser)-[:ADVISED]->(m)


// Link to SDGs
MERGE (s1:SDG {id: 1})
SET s1.name = "No Poverty"
MERGE (s3:SDG {id: 3})
SET s3.name = "Good Health and Well-Being"
MERGE (s17:SDG {id: 17})
SET s17.name = "Partnerships for the Goals"
MERGE (m)-[:CONTRIBUTES_TO]->(s1)
MERGE (m)-[:CONTRIBUTES_TO]->(s3)
MERGE (m)-[:CONTRIBUTES_TO]->(s17)