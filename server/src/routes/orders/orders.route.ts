
import { Router } from "express";
import { and, eq } from "drizzle-orm";
import { db } from "../../config/db";
import {
    ordersTable,
    orderItemsTable,
    productsTable,
} from "../../config/schema";
import {
    authenticate,
    authorize,
    AuthRequest,
} from "../../middleware/auth.middleware";

const router = Router();

// POST: Membuat pesanan baru
router.post(
    "/",
    authenticate,
    authorize("user"),
    async (req: AuthRequest, res) => {
        try {
            const userId = req.user!.id;
            const { items } = req.body;

            if (!Array.isArray(items) || items.length === 0) {
                return res.status(400).json({
                    success: false,
                    message: "Pesanan harus memiliki minimal satu produk",
                });
            }

            const quantities = new Map<number, number>();

            for (const item of items) {
                const productId = Number(item?.productId);
                const quantity = Number(item?.quantity);

                if (
                    !Number.isSafeInteger(productId) ||
                    productId <= 0 ||
                    !Number.isSafeInteger(quantity) ||
                    quantity <= 0
                ) {
                    return res.status(400).json({
                        success: false,
                        message: "ID produk dan jumlah harus berupa bilangan bulat positif",
                    });
                }

                quantities.set(
                    productId,
                    (quantities.get(productId) || 0) + quantity
                );
            }

            const result = await db.transaction(async (tx) => {
                const orderItems: {
                    productId: number;
                    quantity: number;
                    price: string;
                }[] = [];

                let totalPrice = 0;

                for (const [productId, quantity] of quantities) {
                    const [product] = await tx
                        .select()
                        .from(productsTable)
                        .where(eq(productsTable.id, productId))
                        .limit(1);

                    if (!product) {
                        throw new Error(`Produk dengan ID ${productId} tidak ditemukan`);
                    }

                    if (product.stock < quantity) {
                        throw new Error(
                            `Stok produk "${product.name}" tidak mencukupi`
                        );
                    }

                    const price = Number(product.price);

                    if (!Number.isFinite(price) || price < 0) {
                        throw new Error("Harga produk tidak valid");
                    }

                    totalPrice += price * quantity;

                    orderItems.push({
                        productId,
                        quantity,
                        price: String(product.price),
                    });
                }

                const [order] = await tx
                    .insert(ordersTable)
                    .values({
                        userId,
                        totalPrice: totalPrice.toFixed(2),
                    })
                    .$returningId();

                for (const item of orderItems) {
                    await tx
                        .insert(orderItemsTable)
                        .values({
                            orderId: order.id,
                            productId: item.productId,
                            quantity: item.quantity,
                            price: item.price,
                        });

                    const product = await tx
                        .select({ stock: productsTable.stock })
                        .from(productsTable)
                        .where(eq(productsTable.id, item.productId))
                        .limit(1);

                    if (!product[0] || product[0].stock < item.quantity) {
                        throw new Error("Stok produk berubah. Silakan coba lagi.");
                    }

                    await tx
                        .update(productsTable)
                        .set({
                            stock: product[0].stock - item.quantity,
                        })
                        .where(eq(productsTable.id, item.productId));
                }

                return {
                    orderId: order.id,
                    totalPrice: totalPrice.toFixed(2),
                    items: orderItems,
                };
            });

            return res.status(201).json({
                success: true,
                message: "Pesanan berhasil dibuat",
                data: result,
            });
        } catch (error) {
            const message =
                error instanceof Error ? error.message : "Gagal membuat pesanan";

            const isValidationError =
                message.includes("tidak ditemukan") ||
                message.includes("tidak mencukupi") ||
                message.includes("tidak valid") ||
                message.includes("Stok produk");

            return res.status(isValidationError ? 400 : 500).json({
                success: false,
                message,
            });
        }
    }
);

// GET: Daftar pesanan milik pengguna yang login
router.get(
    "/",
    authenticate,
    authorize("user"),
    async (req: AuthRequest, res) => {
        try {
            const data = await db
                .select()
                .from(ordersTable)
                .where(eq(ordersTable.userId, req.user!.id));

            return res.status(200).json({
                success: true,
                data,
            });
        } catch {
            return res.status(500).json({
                success: false,
                message: "Gagal mengambil daftar pesanan",
            });
        }
    }
);

// GET: Detail pesanan beserta itemnya
router.get(
    "/:id",
    authenticate,
    authorize("user", "admin"),
    async (req: AuthRequest, res) => {
        try {
            const orderId = Number(req.params.id);

            if (!Number.isSafeInteger(orderId) || orderId <= 0) {
                return res.status(400).json({
                    success: false,
                    message: "ID pesanan tidak valid",
                });
            }

            const [order] = await db
                .select()
                .from(ordersTable)
                .where(eq(ordersTable.id, orderId))
                .limit(1);

            if (!order) {
                return res.status(404).json({
                    success: false,
                    message: "Pesanan tidak ditemukan",
                });
            }

            if (req.user!.role !== "admin" && order.userId !== req.user!.id) {
                return res.status(403).json({
                    success: false,
                    message: "Kamu tidak memiliki akses ke pesanan ini",
                });
            }

            const items = await db
                .select({
                    id: orderItemsTable.id,
                    productId: orderItemsTable.productId,
                    productName: productsTable.name,
                    quantity: orderItemsTable.quantity,
                    price: orderItemsTable.price,
                })
                .from(orderItemsTable)
                .innerJoin(
                    productsTable,
                    eq(orderItemsTable.productId, productsTable.id)
                )
                .where(eq(orderItemsTable.orderId, orderId));

            return res.status(200).json({
                success: true,
                data: {
                    ...order,
                    items,
                },
            });
        } catch {
            return res.status(500).json({
                success: false,
                message: "Gagal mengambil detail pesanan",
            });
        }
    }
);

 // DELETE: Menghapus pesanan milik pengguna
router.delete(
    "/:id",
    authenticate,
    authorize("user"),
    async (req: AuthRequest, res) => {
        try {
            const orderId = Number(req.params.id);

            if (!Number.isSafeInteger(orderId) || orderId <= 0) {
                return res.status(400).json({
                    success: false,
                    message: "ID pesanan tidak valid",
                });
            }

            const [order] = await db
                .select()
                .from(ordersTable)
                .where(
                    and(
                        eq(ordersTable.id, orderId),
                        eq(ordersTable.userId, req.user!.id)
                    )
                )
                .limit(1);

            if (!order) {
                return res.status(404).json({
                    success: false,
                    message: "Pesanan tidak ditemukan",
                });
            }

            await db.transaction(async (tx) => {
                await tx
                    .delete(orderItemsTable)
                    .where(eq(orderItemsTable.orderId, orderId));

                await tx
                    .delete(ordersTable)
                    .where(
                        and(
                            eq(ordersTable.id, orderId),
                            eq(ordersTable.userId, req.user!.id)
                        )
                    );
            });

            return res.status(200).json({
                success: true,
                message: "Pesanan berhasil dihapus",
            });
        } catch {
            return res.status(500).json({
                success: false,
                message: "Gagal menghapus pesanan",
            });
        }
    }
);


export default router;
