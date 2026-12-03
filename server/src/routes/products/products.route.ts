import { Router, RequestHandler } from "express";
import { Readable } from "stream";
import { eq } from "drizzle-orm";
import { db } from "../../config/db";
import { productsTable, orderItemsTable, reviewsTable } from "../../config/schema";
import { authenticate, authorize, AuthRequest } from "../../middleware/auth.middleware";
import cloudinary from "../../config/cloudinary";
import { uploadSingleImage } from "../../middleware/upload.middleware";

const router = Router();

type CloudinaryImage = {
    secure_url: string;
    public_id: string;
};

const uploadToCloudinary = (
    file: Express.Multer.File
): Promise<CloudinaryImage> => {
    return new Promise((resolve, reject) => {
        const stream = cloudinary.uploader.upload_stream(
            {
                folder: "bloomy/products",
                resource_type: "image",
            },
            (error, result) => {
                if (error) {
                    reject(error);
                    return;
                }

                if (!result) {
                    reject(new Error("Upload gambar gagal"));
                    return;
                }

                resolve({
                    secure_url: result.secure_url,
                    public_id: result.public_id,
                });
            }
        );

        Readable.from(file.buffer).pipe(stream);
    });
};

const deleteCloudinaryImage = async (publicId: string | null) => {
    if (!publicId) return;

    await cloudinary.uploader.destroy(publicId);
};

// Menangani error upload Multer, termasuk batas ukuran file
const handleImageUpload: RequestHandler = (req, res, next) => {
    uploadSingleImage(req, res, (error) => {
        if (error) {
            return res.status(400).json({
                success: false,
                message:
                    error instanceof Error
                        ? error.message
                        : "Gagal mengunggah gambar",
            });
        }

        next();
    });
};

// GET semua produk (publik)
router.get("/", async (_req, res) => {
    try {
        const data = await db.select().from(productsTable);

        return res.status(200).json({
            success: true,
            data,
        });
    } catch (error) {
        console.error("Gagal mengambil produk:", error);

        return res.status(500).json({
            success: false,
            message: "Gagal mengambil data produk",
        });
    }
});

// GET produk berdasarkan ID (publik)
router.get("/:id", async (req, res) => {
    try {
        const id = Number(req.params.id);

        if (!Number.isInteger(id) || id <= 0) {
            return res.status(400).json({
                success: false,
                message: "ID produk tidak valid",
            });
        }

        const data = await db
            .select()
            .from(productsTable)
            .where(eq(productsTable.id, id));

        if (data.length === 0) {
            return res.status(404).json({
                success: false,
                message: "Produk tidak ditemukan",
            });
        }

        return res.status(200).json({
            success: true,
            data: data[0],
        });
    } catch (error) {
        console.error("Gagal mengambil detail produk:", error);

        return res.status(500).json({
            success: false,
            message: "Gagal mengambil detail produk",
        });
    }
});

// POST tambah produk (seller login, gambar opsional)
router.post(
    "/",
    authenticate,
    authorize("seller"),
    handleImageUpload,
    async (req: AuthRequest, res) => {
        let uploadedImage: CloudinaryImage | null = null;

        try {
            const {
                categoryId,
                name,
                description,
                price,
                stock,
            } = req.body;

            if (
                categoryId === undefined ||
                categoryId === null ||
                !Number.isInteger(Number(categoryId)) ||
                Number(categoryId) <= 0 ||
                typeof name !== "string" ||
                !name.trim() ||
                price === undefined ||
                price === null ||
                !Number.isFinite(Number(price)) ||
                Number(price) < 0 ||
                stock === undefined ||
                stock === null ||
                !Number.isInteger(Number(stock)) ||
                Number(stock) < 0 ||
                (description != null &&
                    typeof description !== "string")
            ) {
                return res.status(400).json({
                    success: false,
                    message: "Data produk tidak valid atau belum lengkap",
                });
            }

            if (req.file) {
                uploadedImage = await uploadToCloudinary(req.file);
            }

            const result = await db
                .insert(productsTable)
                .values({
                    sellerId: req.user!.id,
                    categoryId: Number(categoryId),
                    name: name.trim(),
                    description: description ?? null,
                    price: String(price),
                    stock: Number(stock),
                    imageUrl: uploadedImage?.secure_url ?? null,
                    imagePublicId: uploadedImage?.public_id ?? null,
                });

            return res.status(201).json({
                success: true,
                message: "Produk berhasil ditambahkan",
                id: Number(result[0].insertId),
                imageUrl: uploadedImage?.secure_url ?? null,
            });
        } catch (error) {
            if (uploadedImage) {
                try {
                    await deleteCloudinaryImage(uploadedImage.public_id);
                } catch (cleanupError) {
                    console.error(
                        "Gagal membersihkan gambar Cloudinary:",
                        cleanupError
                    );
                }
            }

            console.error("Gagal menambahkan produk:", error);

            return res.status(500).json({
                success: false,
                message: "Gagal menambahkan produk. Periksa categoryId dan konfigurasi Cloudinary.",
            });
        }
    }
);

// PUT edit produk (seller pemilik atau admin)
router.put(
    "/:id",
    authenticate,
    authorize("seller", "admin"),
    handleImageUpload,
    async (req: AuthRequest, res) => {
        let uploadedImage: CloudinaryImage | null = null;

        try {
            const id = Number(req.params.id);
            const {
                categoryId,
                name,
                description,
                price,
                stock,
            } = req.body;

            if (!Number.isInteger(id) || id <= 0) {
                return res.status(400).json({
                    success: false,
                    message: "ID produk tidak valid",
                });
            }

            if (
                categoryId === undefined ||
                categoryId === null ||
                !Number.isInteger(Number(categoryId)) ||
                Number(categoryId) <= 0 ||
                typeof name !== "string" ||
                !name.trim() ||
                price === undefined ||
                price === null ||
                !Number.isFinite(Number(price)) ||
                Number(price) < 0 ||
                stock === undefined ||
                stock === null ||
                !Number.isInteger(Number(stock)) ||
                Number(stock) < 0 ||
                (description != null &&
                    typeof description !== "string")
            ) {
                return res.status(400).json({
                    success: false,
                    message: "Data produk tidak valid atau belum lengkap",
                });
            }

            const existing = await db
                .select()
                .from(productsTable)
                .where(eq(productsTable.id, id));

            if (existing.length === 0) {
                return res.status(404).json({
                    success: false,
                    message: "Produk tidak ditemukan",
                });
            }

            if (
                req.user!.role === "seller" &&
                existing[0].sellerId !== req.user!.id
            ) {
                return res.status(403).json({
                    success: false,
                    message: "Kamu hanya boleh mengedit produk milik sendiri",
                });
            }

            if (req.file) {
                uploadedImage = await uploadToCloudinary(req.file);
            }

            await db
                .update(productsTable)
                .set({
                    categoryId: Number(categoryId),
                    name: name.trim(),
                    description: description ?? null,
                    price: String(price),
                    stock: Number(stock),
                    imageUrl: uploadedImage
                        ? uploadedImage.secure_url
                        : existing[0].imageUrl,
                    imagePublicId: uploadedImage
                        ? uploadedImage.public_id
                        : existing[0].imagePublicId,
                })
                .where(eq(productsTable.id, id));

            // Hapus gambar lama setelah perubahan database berhasil
            if (
                uploadedImage &&
                existing[0].imagePublicId
            ) {
                try {
                    await deleteCloudinaryImage(
                        existing[0].imagePublicId
                    );
                } catch (cleanupError) {
                    console.error(
                        "Gagal menghapus gambar lama dari Cloudinary:",
                        cleanupError
                    );
                }
            }

            return res.status(200).json({
                success: true,
                message: "Produk berhasil diperbarui",
                imageUrl: uploadedImage?.secure_url ?? existing[0].imageUrl,
            });
        } catch (error) {
            if (uploadedImage) {
                try {
                    await deleteCloudinaryImage(uploadedImage.public_id);
                } catch (cleanupError) {
                    console.error(
                        "Gagal membersihkan gambar Cloudinary:",
                        cleanupError
                    );
                }
            }

            console.error("Gagal memperbarui produk:", error);

            return res.status(500).json({
                success: false,
                message: "Gagal memperbarui produk",
            });
        }
    }
);

// DELETE produk (seller pemilik atau admin)
router.delete(
    "/:id",
    authenticate,
    authorize("seller", "admin"),
    async (req: AuthRequest, res) => {
        try {
            const id = Number(req.params.id);

            if (!Number.isInteger(id) || id <= 0) {
                return res.status(400).json({
                    success: false,
                    message: "ID produk tidak valid",
                });
            }

            const existing = await db
                .select()
                .from(productsTable)
                .where(eq(productsTable.id, id));

            if (existing.length === 0) {
                return res.status(404).json({
                    success: false,
                    message: "Produk tidak ditemukan",
                });
            }

            if (
                req.user!.role === "seller" &&
                existing[0].sellerId !== req.user!.id
            ) {
                return res.status(403).json({
                    success: false,
                    message: "Kamu hanya boleh menghapus produk milik sendiri",
                });
            }

            // Jangan hapus produk yang masih direferensikan pesanan
            const orderReferences = await db
                .select({ id: orderItemsTable.id })
                .from(orderItemsTable)
                .where(eq(orderItemsTable.productId, id))
                .limit(1);

            if (orderReferences.length > 0) {
                return res.status(409).json({
                    success: false,
                    message: "Produk masih digunakan dalam pesanan dan tidak dapat dihapus",
                });
            }

            // Periksa ulasan sebelum menghapus produk
            const reviewReferences = await db
                .select({ id: reviewsTable.id })
                .from(reviewsTable)
                .where(eq(reviewsTable.productId, id))
                .limit(1);

            if (reviewReferences.length > 0) {
                return res.status(409).json({
                    success: false,
                    message: "Produk masih memiliki ulasan dan tidak dapat dihapus",
                });
            }

            await db
                .delete(productsTable)
                .where(eq(productsTable.id, id));

            // Hapus gambar setelah produk berhasil dihapus
            try {
                await deleteCloudinaryImage(
                    existing[0].imagePublicId
                );
            } catch (cleanupError) {
                console.error(
                    "Gagal menghapus gambar dari Cloudinary:",
                    cleanupError
                );
            }

            return res.status(200).json({
                success: true,
                message: "Produk berhasil dihapus",
            });
        } catch (error) {
            console.error("Gagal menghapus produk:", error);

            return res.status(500).json({
                success: false,
                message: "Gagal menghapus produk. Periksa relasi database.",
            });
        }
    }
);

export default router;
