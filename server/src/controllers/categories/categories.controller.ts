
import { Request, Response } from "express";
import { eq } from "drizzle-orm";
import { db } from "../../config/db";
import { categoriesTable, productsTable } from "../../config/schema";

export class CategoriesController {
    // GET semua kategori
    getAll = async (_req: Request, res: Response) => {
        try {
            const data = await db.select().from(categoriesTable);

            return res.status(200).json({
                success: true,
                data,
            });
        } catch (error) {
            console.error("Gagal mengambil kategori:", error);

            return res.status(500).json({
                success: false,
                message: "Gagal mengambil data kategori",
            });
        }
    };

    // GET kategori berdasarkan ID
    getById = async (req: Request, res: Response) => {
        try {
            const id = Number(req.params.id);

            if (!Number.isInteger(id) || id < 1) {
                return res.status(400).json({
                    success: false,
                    message: "ID kategori tidak valid",
                });
            }

            const data = await db
                .select()
                .from(categoriesTable)
                .where(eq(categoriesTable.id, id));

            if (data.length === 0) {
                return res.status(404).json({
                    success: false,
                    message: "Kategori tidak ditemukan",
                });
            }

            return res.status(200).json({
                success: true,
                data: data[0],
            });
        } catch (error) {
            console.error("Gagal mengambil kategori:", error);

            return res.status(500).json({
                success: false,
                message: "Gagal mengambil data kategori",
            });
        }
    };

    // POST tambah kategori
    create = async (req: Request, res: Response) => {
        try {
            const { name, description } = req.body;

            if (
                typeof name !== "string" ||
                !name.trim() ||
                name.trim().length > 100
            ) {
                return res.status(400).json({
                    success: false,
                    message:
                        "Nama kategori wajib diisi, maksimal 100 karakter",
                });
            }

            const existing = await db
                .select()
                .from(categoriesTable)
                .where(eq(categoriesTable.name, name.trim()));

            if (existing.length > 0) {
                return res.status(409).json({
                    success: false,
                    message: "Nama kategori sudah digunakan",
                });
            }

            const result = await db.insert(categoriesTable).values({
                name: name.trim(),
                description:
                    typeof description === "string"
                        ? description.trim() || null
                        : null,
            });

            return res.status(201).json({
                success: true,
                message: "Kategori berhasil ditambahkan",
                id: Number(result[0].insertId),
            });
        } catch (error) {
            console.error("Gagal menambahkan kategori:", error);

            return res.status(500).json({
                success: false,
                message: "Gagal menambahkan kategori",
            });
        }
    };

    // PUT edit kategori
    update = async (req: Request, res: Response) => {
        try {
            const id = Number(req.params.id);
            const { name, description } = req.body;

            if (!Number.isInteger(id) || id < 1) {
                return res.status(400).json({
                    success: false,
                    message: "ID kategori tidak valid",
                });
            }

            if (
                typeof name !== "string" ||
                !name.trim() ||
                name.trim().length > 100
            ) {
                return res.status(400).json({
                    success: false,
                    message:
                        "Nama kategori wajib diisi, maksimal 100 karakter",
                });
            }

            const existing = await db
                .select()
                .from(categoriesTable)
                .where(eq(categoriesTable.id, id));

            if (existing.length === 0) {
                return res.status(404).json({
                    success: false,
                    message: "Kategori tidak ditemukan",
                });
            }

            const duplicate = await db
                .select()
                .from(categoriesTable)
                .where(eq(categoriesTable.name, name.trim()));

            if (duplicate.some((category) => category.id !== id)) {
                return res.status(409).json({
                    success: false,
                    message: "Nama kategori sudah digunakan",
                });
            }

            await db
                .update(categoriesTable)
                .set({
                    name: name.trim(),
                    description:
                        typeof description === "string"
                            ? description.trim() || null
                            : null,
                })
                .where(eq(categoriesTable.id, id));

            return res.status(200).json({
                success: true,
                message: "Kategori berhasil diperbarui",
            });
        } catch (error) {
            console.error("Gagal memperbarui kategori:", error);

            return res.status(500).json({
                success: false,
                message: "Gagal memperbarui kategori",
            });
        }
    };

    // DELETE hapus kategori
    delete = async (req: Request, res: Response) => {
        try {
            const id = Number(req.params.id);

            if (!Number.isInteger(id) || id < 1) {
                return res.status(400).json({
                    success: false,
                    message: "ID kategori tidak valid",
                });
            }

            const existing = await db
                .select()
                .from(categoriesTable)
                .where(eq(categoriesTable.id, id));

            if (existing.length === 0) {
                return res.status(404).json({
                    success: false,
                    message: "Kategori tidak ditemukan",
                });
            }

            const linkedProducts = await db
                .select()
                .from(productsTable)
                .where(eq(productsTable.categoryId, id));

            if (linkedProducts.length > 0) {
                return res.status(409).json({
                    success: false,
                    message: "Kategori masih digunakan oleh produk",
                });
            }

            await db
                .delete(categoriesTable)
                .where(eq(categoriesTable.id, id));

            return res.status(200).json({
                success: true,
                message: "Kategori berhasil dihapus",
            });
        } catch (error) {
            console.error("Gagal menghapus kategori:", error);

            return res.status(500).json({
                success: false,
                message: "Gagal menghapus kategori",
            });
        }
    };
}

export default new CategoriesController();
