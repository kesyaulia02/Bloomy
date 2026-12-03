CREATE TABLE `categories` (
    `id` int AUTO_INCREMENT NOT NULL,
    `name` varchar(100) NOT NULL,
    CONSTRAINT `categories_id` PRIMARY KEY(`id`)
);

CREATE TABLE `orders` (
    `id` int AUTO_INCREMENT NOT NULL,
    `user_id` int NOT NULL,
    CONSTRAINT `orders_id` PRIMARY KEY(`id`)
);