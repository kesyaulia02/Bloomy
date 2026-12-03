
import { Router } from "express";
import { eq, desc } from "drizzle-orm";
import { db } from "../../config/db";
import {
    paymentsTable,
    ordersTable,
} from "../../config/schema";
import {
    authenticate,
    authorize,
    AuthRequest,
} from "../../middleware/auth.middleware";

const router = Router();

// POST: Membuat pembayaran untuk pesanan
router.post(
    "/",
    authenticate,
    authorize("user"),
    async (req: AuthRequest, res) => {
        try {
            const userId = req.user!.id;
            const orderId = Number(req.body.orderId);
            const method =
                typeof req.body.method === "string"
                    ? req.body.method.trim()
                    : "";

            const allowedMethods = ["transfer_bank", "e_wallet", "cod"];

            if (
                !Number.isSafeInteger(orderId) ||
                orderId <= 0 ||
                !allowedMethods.includes(method)
            ) {
                return res.status(400).json({
                    success: false,
                    message:
                        "ID pesanan tidak valid atau metode pembayaran tidak didukung",
                    allowedMethods,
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

            if (order.userId !== userId) {
                return res.status(403).json({
                    success: false,
                    message: "Kamu tidak memiliki akses ke pesanan ini",
                });
            }

            if (order.status === "cancelled") {
                return res.status(400).json({
                    success: false,
                    message: "Pesanan yang dibatalkan tidak dapat dibayar",
                });
            }

            const existingPayment = await db
                .select()
                .from(paymentsTable)
                .where(eq(paymentsTable.orderId, orderId))
                .limit(1);

            if (existingPayment.length > 0) {
                return res.status(409).json({
                    success: false,
                    message: "Pembayaran untuk pesanan ini sudah dibuat",
                    data: existingPayment[0],
                });
            }

            const result = await db
                .insert(paymentsTable)
                .values({
                    orderId,
                    method,
                    amount: String(order.totalPrice),
                    status: "pending",
                });

            const paymentId = Number(result[0].insertId);

            return res.status(201).json({
                success: true,
                message: "Data pembayaran berhasil dibuat",
                data: {
                    id: paymentId,
                    orderId,
                    method,
                    amount: String(order.totalPrice),
                    status: "pending",
                },
            });
        } catch (error) {
            console.error("Create payment error:", error);

            return res.status(500).json({
                success: false,
                message: "Gagal membuat data pembayaran",
            });
        }
    }
);

// GET: Daftar pembayaran milik pengguna
router.get(
    "/",
    authenticate,
    authorize("user"),
    async (req: AuthRequest, res) => {
        try {
            const data = await db
                .select({
                    id: paymentsTable.id,
                    orderId: paymentsTable.orderId,
                    method: paymentsTable.method,
                    amount: paymentsTable.amount,
                    status: paymentsTable.status,
                    createdAt: paymentsTable.createdAt,
                })
                .from(paymentsTable)
                .innerJoin(
                    ordersTable,
                    eq(paymentsTable.orderId, ordersTable.id)
                )
                .where(eq(ordersTable.userId, req.user!.id))
                .orderBy(desc(paymentsTable.createdAt));

            return res.status(200).json({
                success: true,
                data,
            });
        } catch (error) {
            console.error("Get payments error:", error);

            return res.status(500).json({
                success: false,
                message: "Gagal mengambil daftar pembayaran",
            });
        }
    }
);

// GET: Detail pembayaran
router.get(
    "/:id",
    authenticate,
    authorize("user", "admin"),
    async (req: AuthRequest, res) => {
        try {
            const paymentId = Number(req.params.id);

            if (!Number.isSafeInteger(paymentId) || paymentId <= 0) {
                return res.status(400).json({
                    success: false,
                    message: "ID pembayaran tidak valid",
                });
            }

            const [payment] = await db
                .select({
                    id: paymentsTable.id,
                    orderId: paymentsTable.orderId,
                    method: paymentsTable.method,
                    amount: paymentsTable.amount,
                    status: paymentsTable.status,
                    createdAt: paymentsTable.createdAt,
                    userId: ordersTable.userId,
                })
                .from(paymentsTable)
                .innerJoin(
                    ordersTable,
                    eq(paymentsTable.orderId, ordersTable.id)
                )
                .where(eq(paymentsTable.id, paymentId))
                .limit(1);

            if (!payment) {
                return res.status(404).json({
                    success: false,
                    message: "Pembayaran tidak ditemukan",
                });
            }

            if (
                req.user!.role !== "admin" &&
                payment.userId !== req.user!.id
            ) {
                return res.status(403).json({
                    success: false,
                    message: "Kamu tidak memiliki akses ke pembayaran ini",
                });
            }

            const { userId: _userId, ...data } = payment;

            return res.status(200).json({
                success: true,
                data,
            });
        } catch (error) {
            console.error("Get payment detail error:", error);

            return res.status(500).json({
                success: false,
                message: "Gagal mengambil detail pembayaran",
            });
        }
    }
);

export default router;
