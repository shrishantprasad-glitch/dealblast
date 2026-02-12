-- Create Database
CREATE DATABASE IF NOT EXISTS `affiliate_store`;
USE `affiliate_store`;

-- Admins Table
CREATE TABLE IF NOT EXISTS `admins` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `admins` (`username`, `password`, `email`) VALUES
('admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin@dealblast.com');

-- Categories Table
CREATE TABLE IF NOT EXISTS `categories` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `icon` varchar(50) NOT NULL DEFAULT 'fa-tag',
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `categories` (`name`, `icon`) VALUES
('Mobiles', 'fa-mobile-alt'),
('Fashion', 'fa-tshirt'),
('Electronics', 'fa-laptop'),
('Home', 'fa-couch'),
('Beauty', 'fa-gem'),
('Shoes', 'fa-shoe-prints'),
('Watches', 'fa-clock'),
('Grocery', 'fa-shopping-basket');

-- Products Table
CREATE TABLE IF NOT EXISTS `products` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `brand` varchar(100) NOT NULL,
  `description` text DEFAULT NULL,
  `price` decimal(10,2) NOT NULL,
  `mrp` decimal(10,2) NOT NULL,
  `discount` int(11) DEFAULT 0,
  `rating` decimal(3,1) DEFAULT 4.5,
  `reviews` int(11) DEFAULT 0,
  `image_url` varchar(500) NOT NULL,
  `affiliate_link` varchar(500) NOT NULL,
  `category_id` int(11) DEFAULT NULL,
  `is_featured` tinyint(1) DEFAULT 0,
  `is_bestseller` tinyint(1) DEFAULT 0,
  `product_tag` varchar(100) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `category_id` (`category_id`),
  CONSTRAINT `products_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Sample Products
INSERT INTO `products` (`name`, `brand`, `description`, `price`, `mrp`, `discount`, `rating`, `reviews`, `image_url`, `affiliate_link`, `category_id`, `is_featured`, `is_bestseller`, `product_tag`) VALUES
('ColorFit Pro 4 Smart Watch', 'Noise', '1.72" HD display, 10-day battery life', 2499.00, 5999.00, 58, 4.5, 2300, 'https://m.media-amazon.com/images/I/61gNcFz3bGL._AC_UL480_FMwebp_QL65_.jpg', 'https://amazon.in/dp/B09XYZ', 7, 1, 1, '⚡ 58% OFF'),
('Airdopes 141 Bluetooth Earbuds', 'boAt', '42H playback, ASAP charging', 1299.00, 3999.00, 67, 4.2, 33700, 'https://m.media-amazon.com/images/I/61nFZP5ASCL._AC_UL480_FMwebp_QL65_.jpg', 'https://amazon.in/dp/B09ABC', 3, 1, 1, '🔥 67% OFF'),
('20000mAh Power Bank 3i', 'Mi', '18W fast charging, 3 USB ports', 1799.00, 2999.00, 40, 4.5, 8700, 'https://m.media-amazon.com/images/I/61V3IY9U1ML._AC_UL480_FMwebp_QL65_.jpg', 'https://amazon.in/dp/B08XYZ', 3, 1, 0, '⚡ 40% OFF'),
('Banarasi Silk Saree', 'Banarasi Silk', 'Pure Banarasi silk saree with blouse piece', 1299.00, 2599.00, 50, 4.5, 2300, 'https://m.media-amazon.com/images/I/71eH3Z7y4JL._AC_UL480_FMwebp_QL65_.jpg', 'https://amazon.in/dp/B07ABC', 2, 0, 1, '🎯 50% OFF'),
('Printed Cotton Kurti', 'Libas', 'Women printed cotton kurti with palazzo', 599.00, 1499.00, 60, 4.3, 1200, 'https://m.media-amazon.com/images/I/71o9Vz28FwL._AC_UL480_FMwebp_QL65_.jpg', 'https://amazon.in/dp/B08ABC', 2, 0, 1, '🎯 60% OFF');
