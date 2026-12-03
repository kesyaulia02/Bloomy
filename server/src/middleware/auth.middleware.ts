
import { Request, Response, NextFunction } from "express";
import jwt from "jsonwebtoken";

export interface AuthRequest extends Request {
    user?: {
        id: number;
        username: string;
        email: string;
        role: string;
    };
}

export const authenticate = (
    req: AuthRequest,
    res: Response,
    next: NextFunction
) => {
    const authHeader = req.headers.authorization;

    if (!authHeader?.startsWith("Bearer ")) {
        return res.status(401).json({
            success: false,
            message: "Token tidak ditemukan. Silakan login.",
        });
    }

    const token = authHeader.slice(7);
    const jwtSecret = process.env.JWT_SECRET;

    if (!jwtSecret) {
        console.error("JWT_SECRET belum dikonfigurasi");

        return res.status(500).json({
            success: false,
            message: "Konfigurasi autentikasi belum tersedia",
        });
    }

    try {
        const decoded = jwt.verify(token, jwtSecret);

        if (
            typeof decoded === "string" ||
            typeof decoded !== "object" ||
            typeof decoded.id !== "number" ||
            typeof decoded.username !== "string" ||
            typeof decoded.email !== "string" ||
            typeof decoded.role !== "string"
        ) {
            return res.status(403).json({
                success: false,
                message: "Token tidak valid",
            });
        }

        req.user = {
            id: decoded.id,
            username: decoded.username,
            email: decoded.email,
            role: decoded.role,
        };

        next();
    } catch {
        return res.status(403).json({
            success: false,
            message: "Token tidak valid atau sudah kedaluwarsa",
        });
    }
};

export const authorize = (...allowedRoles: string[]) => {
    return (
        req: AuthRequest,
        res: Response,
        next: NextFunction
    ) => {
        if (!req.user) {
            return res.status(401).json({
                success: false,
                message: "Silakan login terlebih dahulu",
            });
        }

        if (!allowedRoles.includes(req.user.role)) {
            return res.status(403).json({
                success: false,
                message: "Kamu tidak memiliki akses ke fitur ini",
            });
        }

        next();
    };
};
