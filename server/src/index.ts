
import express from "express";
import cors from "cors";
import authRouter from "./routes/auth/auth.route";
import productsRouter from "./routes/products/products.route";
import categoriesRouter from "./routes/categories/categories.route";
import ordersRouter from "./routes/orders/orders.route";
import paymentsRouter from "./routes/payments/payments.route";

const app = express();
const PORT = 3000;

app.use(cors());
app.use(express.json());

app.get("/", (req, res) => {
    res.send("Hello, World!");
});

app.use("/api/v1/auth", authRouter);
app.use("/api/v1/products", productsRouter);
app.use("/api/v1/categories", categoriesRouter);
app.use("/api/v1/orders", ordersRouter);
app.use("/api/v1/payments", paymentsRouter);

app.listen(PORT, () => {
    console.log(`Server is running on http://localhost:${PORT}`);
});
