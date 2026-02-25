-- ========================================
-- DROP DATABASE
-- ========================================
DROP DATABASE IF EXISTS pet_shop;

CREATE DATABASE pet_shop
CHARACTER SET utf8mb4
COLLATE utf8mb4_0900_ai_ci;

USE pet_shop;

-- ========================================
-- DROP TRIGGERS
-- ========================================
DROP TRIGGER IF EXISTS trg_after_insert_variant;
DROP TRIGGER IF EXISTS trg_after_update_variant;
DROP TRIGGER IF EXISTS trg_after_delete_variant;

-- ========================================
-- DROP TABLES (theo thứ tự tránh lỗi FK)
-- ========================================
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS cart_items;
DROP TABLE IF EXISTS cart;
DROP TABLE IF EXISTS product_variant_image;
DROP TABLE IF EXISTS product_images;
DROP TABLE IF EXISTS product_variants;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS role_permissions;
DROP TABLE IF EXISTS permission;
DROP TABLE IF EXISTS role;

-- ========================================
-- ROLE & PERMISSION
-- ========================================
CREATE TABLE role (
  name VARCHAR(255) NOT NULL,
  description VARCHAR(255),
  PRIMARY KEY (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE permission (
  name VARCHAR(255) NOT NULL,
  description VARCHAR(255),
  PRIMARY KEY (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE role_permissions (
  role_name VARCHAR(255) NOT NULL,
  permissions_name VARCHAR(255) NOT NULL,
  PRIMARY KEY (role_name, permissions_name),
  FOREIGN KEY (role_name) REFERENCES role(name),
  FOREIGN KEY (permissions_name) REFERENCES permission(name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ========================================
-- USERS
-- ========================================
CREATE TABLE users (
  id INT NOT NULL AUTO_INCREMENT,
  email VARCHAR(100) NOT NULL,
  password VARCHAR(100) NOT NULL,
  username VARCHAR(100) NOT NULL,
  full_name VARCHAR(100) NOT NULL,
  phone VARCHAR(100) NOT NULL,
  role_name VARCHAR(255),
  is_deleted VARCHAR(1),
  created_date DATETIME(6),
  updated_date DATETIME(6),
  PRIMARY KEY (id),
  UNIQUE KEY uk_users_email (email),
  UNIQUE KEY uk_users_username (username),
  FOREIGN KEY (role_name) REFERENCES role(name) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ========================================
-- CATEGORIES
-- ========================================
CREATE TABLE categories (
  id INT NOT NULL AUTO_INCREMENT,
  name VARCHAR(255) NOT NULL,
  description VARCHAR(255),
  is_featured VARCHAR(1),
  is_deleted VARCHAR(1),
  created_date DATETIME(6),
  updated_date DATETIME(6),
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ========================================
-- PRODUCTS
-- ========================================
CREATE TABLE products (
  id INT NOT NULL AUTO_INCREMENT,
  category_id INT,
  name VARCHAR(255) NOT NULL,
  short_description TEXT,
  description TEXT,
  sold_quantity INT NOT NULL DEFAULT 0,
  stock_quantity INT NOT NULL DEFAULT 0,
  is_featured VARCHAR(1),
  is_deleted VARCHAR(1),
  created_date DATETIME(6),
  updated_date DATETIME(6),
  animal VARCHAR(255),
  brand VARCHAR(255),
  PRIMARY KEY (id),
  FOREIGN KEY (category_id) REFERENCES categories(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ========================================
-- PRODUCT VARIANTS
-- ========================================
CREATE TABLE product_variants (
  id INT NOT NULL AUTO_INCREMENT,
  product_id INT NOT NULL,
  variant_name VARCHAR(255) NOT NULL,
  weight FLOAT,
  price FLOAT,
  stock_quantity INT NOT NULL DEFAULT 0,
  sold_quantity INT NOT NULL DEFAULT 0,
  product_image_id INT,
  is_deleted VARCHAR(1),
  created_date DATETIME(6),
  updated_date DATETIME(6),
  PRIMARY KEY (id),
  FOREIGN KEY (product_id) REFERENCES products(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ========================================
-- PRODUCT IMAGES
-- ========================================
CREATE TABLE product_images (
  id INT NOT NULL AUTO_INCREMENT,
  product_id INT NOT NULL,
  image_url VARCHAR(255) NOT NULL,
  public_id VARCHAR(255),
  position INT DEFAULT 0,
  is_primary INT,
  is_deleted VARCHAR(1),
  created_date DATETIME(6),
  updated_date DATETIME(6),
  PRIMARY KEY (id),
  FOREIGN KEY (product_id) REFERENCES products(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE product_variant_image (
  id INT NOT NULL AUTO_INCREMENT,
  variant_id INT NOT NULL,
  image_id INT NOT NULL,
  sort_order INT DEFAULT 0,
  created_date DATETIME(6),
  updated_date DATETIME(6),
  PRIMARY KEY (id),
  UNIQUE KEY uk_variant_image (variant_id, image_id),
  FOREIGN KEY (variant_id) REFERENCES product_variants(id) ON DELETE CASCADE,
  FOREIGN KEY (image_id) REFERENCES product_images(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ========================================
-- CART
-- ========================================
CREATE TABLE cart (
  id INT NOT NULL AUTO_INCREMENT,
  user_id INT NOT NULL,
  created_date DATETIME(6),
  updated_date DATETIME(6),
  PRIMARY KEY (id),
  UNIQUE KEY uk_cart_user (user_id),
  FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE cart_items (
  id INT NOT NULL AUTO_INCREMENT,
  quantity INT NOT NULL,
  cart_id INT,
  product_variant_id INT,
  created_date DATETIME(6),
  updated_date DATETIME(6),
  is_deleted VARCHAR(1),
  PRIMARY KEY (id),
  FOREIGN KEY (cart_id) REFERENCES cart(id),
  FOREIGN KEY (product_variant_id) REFERENCES product_variants(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ========================================
-- ORDERS
-- ========================================
CREATE TABLE orders (
  id INT NOT NULL AUTO_INCREMENT,
  user_id INT NOT NULL,
  order_code VARCHAR(255) NOT NULL,
  status VARCHAR(255) NOT NULL,
  total_amount DECIMAL(38,2) NOT NULL,
  shipping_amount DECIMAL(38,2) NOT NULL,
  discount_amount FLOAT,
  shipping_address VARCHAR(500) NOT NULL,
  note VARCHAR(500),
  payment_method VARCHAR(100),
  payment_expired_at DATETIME(6),
  final_amount DECIMAL(15,2)
    GENERATED ALWAYS AS (total_amount - COALESCE(discount_amount,0)) STORED,
  address_id INT,
  is_deleted VARCHAR(1),
  created_date DATETIME(6),
  updated_date DATETIME(6),
  PRIMARY KEY (id),
  UNIQUE KEY uk_orders_code (order_code),
  FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE order_items (
  id INT NOT NULL AUTO_INCREMENT,
  order_id INT NOT NULL,
  product_variant_id INT NOT NULL,
  quantity INT NOT NULL,
  unit_price DECIMAL(38,2) NOT NULL,
  total_price DECIMAL(38,2) NOT NULL,
  is_deleted VARCHAR(1),
  created_date DATETIME(6),
  updated_date DATETIME(6),
  PRIMARY KEY (id),
  FOREIGN KEY (order_id) REFERENCES orders(id),
  FOREIGN KEY (product_variant_id) REFERENCES product_variants(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE payments (
  id BIGINT NOT NULL AUTO_INCREMENT,
  order_id INT NOT NULL,
  provider TEXT NOT NULL,
  amount DECIMAL(18,2) NOT NULL,
  currency VARCHAR(10) DEFAULT 'VND',
  status TEXT NOT NULL,
  response_code VARCHAR(10),
  transaction_no VARCHAR(50),
  bank_code VARCHAR(20),
  provider_ref VARCHAR(100),
  paid_at DATETIME,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  FOREIGN KEY (order_id) REFERENCES orders(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ========================================
-- TRIGGERS
-- ========================================
DELIMITER $$

CREATE TRIGGER trg_after_insert_variant
AFTER INSERT ON product_variants
FOR EACH ROW
BEGIN
    UPDATE products
    SET stock_quantity = (
        SELECT COALESCE(SUM(v.stock_quantity), 0)
        FROM product_variants v
        WHERE v.product_id = NEW.product_id
        AND v.is_deleted = 0
    ),
    sold_quantity = (
        SELECT COALESCE(SUM(v.sold_quantity), 0)
        FROM product_variants v
        WHERE v.product_id = NEW.product_id
        AND v.is_deleted = 0
    )
    WHERE id = NEW.product_id;
END$$

CREATE TRIGGER trg_after_update_variant
AFTER UPDATE ON product_variants
FOR EACH ROW
BEGIN
    UPDATE products
    SET stock_quantity = (
        SELECT COALESCE(SUM(v.stock_quantity), 0)
        FROM product_variants v
        WHERE v.product_id = NEW.product_id
        AND v.is_deleted = 0
    ),
    sold_quantity = (
        SELECT COALESCE(SUM(v.sold_quantity), 0)
        FROM product_variants v
        WHERE v.product_id = NEW.product_id
        AND v.is_deleted = 0
    )
    WHERE id = NEW.product_id;
END$$

CREATE TRIGGER trg_after_delete_variant
AFTER DELETE ON product_variants
FOR EACH ROW
BEGIN
    UPDATE products
    SET stock_quantity = (
        SELECT COALESCE(SUM(v.stock_quantity), 0)
        FROM product_variants v
        WHERE v.product_id = OLD.product_id
        AND v.is_deleted = 0
    ),
    sold_quantity = (
        SELECT COALESCE(SUM(v.sold_quantity), 0)
        FROM product_variants v
        WHERE v.product_id = OLD.product_id
        AND v.is_deleted = 0
    )
    WHERE id = OLD.product_id;
END$$

DELIMITER ;
