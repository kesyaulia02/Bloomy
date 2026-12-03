
import { Router } from "express";
import CategoriesController from "../../controllers/categories/categories.controller";
import {
    authenticate,
    authorize,
} from "../../middleware/auth.middleware";

const router = Router();

// GET semua kategori
router.get("/", CategoriesController.getAll);

// GET kategori berdasarkan ID
router.get("/:id", CategoriesController.getById);

// POST tambah kategori - khusus admin
router.post(
    "/",
    authenticate,
    authorize("admin"),
    CategoriesController.create
);

// PUT edit kategori - khusus admin
router.put(
    "/:id",
    authenticate,
    authorize("admin"),
    CategoriesController.update
);

// DELETE hapus kategori - khusus admin
router.delete(
    "/:id",
    authenticate,
    authorize("admin"),
    CategoriesController.delete
);

export default router;
