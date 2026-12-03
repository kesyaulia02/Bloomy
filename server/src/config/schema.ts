import {
  mysqlTable,
  mysqlEnum,
  int,
  varchar,
  text,
  timestamp,
  decimal,
} from "drizzle-orm/mysql-core";

// ROLES
export const rolesTable = mysqlTable("roles", {
  id: int("id").autoincrement().primaryKey(),
  name: varchar("name", { length: 30 }).notNull().unique(),
  createdAt: timestamp("created_at").defaultNow(),
});

// USERS
export const usersTable = mysqlTable("users", {
  id: int("id").autoincrement().primaryKey(),
  roleId: int("role_id")
    .notNull()
    .references(() => rolesTable.id),
  username: varchar("username", { length: 50 }).notNull(),
  email: varchar("email", { length: 100 }).notNull().unique(),
  password: varchar("password", { length: 255 }).notNull(),
  createdAt: timestamp("created_at").defaultNow(),
  updatedAt: timestamp("updated_at").defaultNow().onUpdateNow(),
});

// CATEGORIES
export const categoriesTable = mysqlTable("categories", {
  id: int("id").autoincrement().primaryKey(),
  name: varchar("name", { length: 100 }).notNull().unique(),
  description: text("description"),
  createdAt: timestamp("created_at").defaultNow(),
});

// PRODUCTS
export const productsTable = mysqlTable("products", {
  id: int("id").autoincrement().primaryKey(),
  sellerId: int("seller_id")
    .notNull()
    .references(() => usersTable.id),
  categoryId: int("category_id")
    .notNull()
    .references(() => categoriesTable.id),
  name: varchar("name", { length: 150 }).notNull(),
  description: text("description"),
  price: decimal("price", { precision: 12, scale: 2 }).notNull(),
  stock: int("stock").notNull().default(0),
  imageUrl: text("image_url"),
  imagePublicId: varchar("image_public_id", { length: 255 }),
  createdAt: timestamp("created_at").defaultNow(),
  updatedAt: timestamp("updated_at").defaultNow().onUpdateNow(),
});

// ORDERS
export const ordersTable = mysqlTable("orders", {
  id: int("id").autoincrement().primaryKey(),
  userId: int("user_id")
    .notNull()
    .references(() => usersTable.id),
  totalPrice: decimal("total_price", {
    precision: 12,
    scale: 2,
  }).notNull(),
  status: mysqlEnum("status", [
    "pending",
    "processing",
    "completed",
    "cancelled",
  ])
    .notNull()
    .default("pending"),
  createdAt: timestamp("created_at").defaultNow(),
  updatedAt: timestamp("updated_at").defaultNow().onUpdateNow(),
});

// ORDER ITEMS
export const orderItemsTable = mysqlTable("order_items", {
  id: int("id").autoincrement().primaryKey(),
  orderId: int("order_id")
    .notNull()
    .references(() => ordersTable.id, { onDelete: "cascade" }),
  productId: int("product_id")
    .notNull()
    .references(() => productsTable.id),
  quantity: int("quantity").notNull(),
  price: decimal("price", { precision: 12, scale: 2 }).notNull(),
});

// PAYMENTS
export const paymentsTable = mysqlTable("payments", {
  id: int("id").autoincrement().primaryKey(),
  orderId: int("order_id")
    .notNull()
    .references(() => ordersTable.id),
  method: varchar("method", { length: 50 }).notNull(),
  amount: decimal("amount", { precision: 12, scale: 2 }).notNull(),
  status: mysqlEnum("status", [
    "pending",
    "paid",
    "failed",
  ])
    .notNull()
    .default("pending"),
  createdAt: timestamp("created_at").defaultNow(),
});

// REVIEWS
export const reviewsTable = mysqlTable("reviews", {
  id: int("id").autoincrement().primaryKey(),
  userId: int("user_id")
    .notNull()
    .references(() => usersTable.id),
  productId: int("product_id")
    .notNull()
    .references(() => productsTable.id),
  rating: int("rating").notNull(),
  comment: text("comment"),
  createdAt: timestamp("created_at").defaultNow(),
});
