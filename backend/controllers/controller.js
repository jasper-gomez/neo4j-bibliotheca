import { z } from "zod";
import { validateCreateManuscript } from "../models/models.js";
import { validateSearchManuscript } from "../models/models.js";


export async function createManuscriptController(req, res) {
    const parsed = validateCreateManuscript(req.body);

    if (!parsed.success) {
        return res.status(400).json({
            error: "Invalid manuscript data",
            details: z.flattenError(parsed.error),
        });
    }
    // TODO: Pass parsed data to the services layer to generate magID
    // TODO: Pass updated payload to repository later
}


export async function searchManuscriptsController(req, res) {
    const parsed = validateSearchManuscript(req.query);

    if (!parsed.success) {
        return res.status(400).json({
            error: "Invalid search parameters",
            details: z.flattenError(parsed.error),
        });
    }

    // parsed.data now has normalized types (integers, null defaults, number[] for sdgCode)
    // TODO: Pass parsed.data to your service / repository layer
}