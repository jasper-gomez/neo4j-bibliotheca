import { z } from "zod";

// Crockford Base32-friendly magid check (e.g., "magid/7k3m9p2q" or custom prefix/id)
const magidSchema = z
    .string()
    .trim()
    .min(3, "magid is required")
    .max(64, "magid is too long");

export const personInputSchema = z.object({
    magid: z.string().trim().min(1).optional(),
    name: z.string().trim().min(1, "Person name is required").max(160),
    role: z.string().trim().min(1).max(80).optional(),
    orcid: z.string().trim().max(32).nullable().optional(),
    authorOrder: z.number().int().min(1).optional(),
});

export const sdgInputSchema = z.object({
    id: z.coerce.number().int().min(1).max(17),
    name: z.string().trim().min(1).optional(),
});

export const createManuscriptSchema = z.object({
    magid: magidSchema.optional(), // Can be generated in service layer if omitted
    title: z.string().trim().min(1, "Title is required").max(300),
    abstract: z.string().trim().max(5000).nullable().optional().default(null),
    publicationYear: z.coerce
        .number()
        .int()
        .min(1900)
        .max(new Date().getFullYear() + 1),
    publicationType: z.string().trim().min(1, "Publication type is required").max(40),
    filePath: z.string().trim().min(1, "filePath is required").max(500),
    authors: z.array(personInputSchema).min(1, "At least one author is required"),
    advisers: z.array(personInputSchema).optional().default([]),
    keywords: z
        .array(z.string().trim().min(1).max(80))
        .optional()
        .default([])
        .transform((items) => [...new Set(items.map((k) => k.toLowerCase()))]),
    sdgs: z.array(sdgInputSchema).optional().default([]),
});

export const searchManuscriptSchema = z.object({
    query: z
        .string()
        .trim()
        .optional()
        .transform((val) => (val && val.length > 0 ? val : null)),
    publicationYear: z.preprocess(
        (val) => (val === "" || val === undefined || val === null ? null : val),
        z.coerce.number().int().min(1900).max(2100).nullable()
    ).default(null),
    keyword: z
        .string()
        .trim()
        .optional()
        .transform((val) => (val && val.length > 0 ? val.toLowerCase() : null)),
    authorName: z
        .string()
        .trim()
        .optional()
        .transform((val) => (val && val.length > 0 ? val : null)),
    adviserName: z
        .string()
        .trim()
        .optional()
        .transform((val) => (val && val.length > 0 ? val : null)),
    sdgCode: z.preprocess(
        (val) => {
            if (val === undefined || val === null || val === "") return null;
            if (Array.isArray(val)) return val.map((v) => Number(v));
            if (typeof val === "string") {
                return val
                .split(",")
                .map((s) => s.trim())
                .filter(Boolean)
                .map((s) => Number(s));
            }
            return [Number(val)];
        },
        z.array(z.number().int().min(1).max(17)).nullable()
    ).default(null),
});

export function validateCreateManuscript(payload) {
    return createManuscriptSchema.safeParse(payload);
}

export function validateSearchManuscript(filters) {
    return searchManuscriptSchema.safeParse(filters);
}