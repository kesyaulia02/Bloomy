
import { Request, Response } from "express";
import { ZodError } from "zod";
import { loginSchema, registerSchema } from "../../validations/auth.validations";
import { db } from "../../config/db";
import { eq } from "drizzle-orm";
import { usersTable, rolesTable } from "../../config/schema";
import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";

export class AuthController {
    register = async (req: Request, res: Response) => {
        try {
            const validatedData = registerSchema.parse(req.body);
            const { username, email, password } = validatedData;

            const existingEmail = await db
                .select()
                .from(usersTable)
                .where(eq(usersTable.email, email));

            if (existingEmail.length > 0) {
                return res.status(409).json({
                    success: false,
                    message: "Email sudah terdaftar",
                });
            }

            // Role default untuk pendaftar baru adalah user (id 3).
            const defaultRole = await db
                .select()
                .from(rolesTable)
                .where(eq(rolesTable.id, 3));

            if (defaultRole.length === 0) {
                return res.status(500).json({
                    success: false,
                    message: "Role user belum tersedia di database",
                });
            }

            const hashedPassword = await bcrypt.hash(password, 10);

            const result = await db
                .insert(usersTable)
                .values({
                    roleId: 3,
                    username: username.trim(),
                    email: email.trim().toLowerCase(),
                    password: hashedPassword,
                });

            const insertedId = Number(result[0].insertId);

            return res.status(201).json({
                success: true,
                message: "Register berhasil",
                data: {
                    id: insertedId,
                    username: username.trim(),
                    email: email.trim().toLowerCase(),
                    role: "user",
                },
            });
        } catch (error: unknown) {
            if (error instanceof ZodError) {
                return res.status(400).json({
                    success: false,
                    message: "Data registrasi tidak valid",
                    errors: error.issues,
                });
            }

            console.error("Register error:", error);

            return res.status(500).json({
                success: false,
                message: "Terjadi kesalahan pada server",
            });
        }
    };

    login = async (req: Request, res: Response) => {
        try {
            const validatedData = loginSchema.parse(req.body);
            const email = validatedData.email.trim().toLowerCase();
            const { password } = validatedData;

            const users = await db
                .select()
                .from(usersTable)
                .where(eq(usersTable.email, email));

            const user = users[0];

            if (!user) {
                return res.status(401).json({
                    success: false,
                    message: "Email atau password salah",
                });
            }

            const isPasswordValid = await bcrypt.compare(
                password,
                user.password
            );

            if (!isPasswordValid) {
                return res.status(401).json({
                    success: false,
                    message: "Email atau password salah",
                });
            }

            const roles = await db
                .select()
                .from(rolesTable)
                .where(eq(rolesTable.id, user.roleId));

            const role = roles[0]?.name;

            if (!role) {
                return res.status(500).json({
                    success: false,
                    message: "Role pengguna tidak ditemukan",
                });
            }

            const jwtSecret = process.env.JWT_SECRET;

            if (!jwtSecret) {
                console.error("JWT_SECRET belum dikonfigurasi");

                return res.status(500).json({
                    success: false,
                    message: "Konfigurasi autentikasi belum tersedia",
                });
            }

            const token = jwt.sign(
                {
                    id: user.id,
                    username: user.username,
                    email: user.email,
                    role,
                },
                jwtSecret,
                { expiresIn: "7d" }
            );

            return res.status(200).json({
                success: true,
                message: "Login berhasil",
                data: {
                    token,
                    user: {
                        id: user.id,
                        username: user.username,
                        email: user.email,
                        role,
                    },
                },
            });
        } catch (error: unknown) {
            if (error instanceof ZodError) {
                return res.status(400).json({
                    success: false,
                    message: "Data login tidak valid",
                    errors: error.issues,
                });
            }

            console.error("Login error:", error);

            return res.status(500).json({
                success: false,
                message: "Terjadi kesalahan pada server",
            });
        }
    };
}

export default new AuthController();
