-- Inventrix Database Schema

CREATE DATABASE IF NOT EXISTS inventrix;

USE inventrix;

-- =====================================
-- MODULE 1: MASTER DATA
-- =====================================

-- Table 1: Warehouses

CREATE TABLE warehouses (
    warehouse_id INT AUTO_INCREMENT PRIMARY KEY,
    warehouse_code VARCHAR(20) NOT NULL UNIQUE,
    warehouse_name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,

    capacity INT NOT NULL CHECK (capacity > 0),

    status ENUM('ACTIVE', 'INACTIVE')
        NOT NULL DEFAULT 'ACTIVE',

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Table 2: Categories

CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Table 3: Products

CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    sku VARCHAR(30) NOT NULL UNIQUE,
    product_name VARCHAR(150) NOT NULL,
    category_id INT NOT NULL,
    description TEXT,

    selling_price DECIMAL(12,2) NOT NULL
        CHECK (selling_price >= 0),

    unit_weight_kg DECIMAL(10,3) NOT NULL
        CHECK (unit_weight_kg > 0),

    status ENUM('ACTIVE', 'INACTIVE')
        NOT NULL DEFAULT 'ACTIVE',

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_product_category
        FOREIGN KEY (category_id)
        REFERENCES categories(category_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE

) ENGINE=InnoDB;

-- Table 4: Suppliers

CREATE TABLE suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_code VARCHAR(20) NOT NULL UNIQUE,
    supplier_name VARCHAR(150) NOT NULL,
    email VARCHAR(150),
    phone VARCHAR(20),
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,

    reliability_score DECIMAL(5,2) NOT NULL
        CHECK (reliability_score BETWEEN 0 AND 100),

    status ENUM('ACTIVE', 'INACTIVE')
        NOT NULL DEFAULT 'ACTIVE',

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP

) ENGINE=InnoDB;

-- Table 5: Supplier Products

CREATE TABLE supplier_products (
    supplier_id INT NOT NULL,
    product_id INT NOT NULL,

    purchase_price DECIMAL(12,2) NOT NULL
        CHECK (purchase_price > 0),

    lead_time_days INT NOT NULL
        CHECK (lead_time_days > 0),

    min_order_quantity INT NOT NULL DEFAULT 1
        CHECK (min_order_quantity > 0),

    max_order_quantity INT NOT NULL,

    is_available BOOLEAN NOT NULL DEFAULT TRUE,

    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (supplier_id, product_id),

    CONSTRAINT chk_order_quantity
        CHECK (max_order_quantity >= min_order_quantity),

    CONSTRAINT fk_sp_supplier
        FOREIGN KEY (supplier_id)
        REFERENCES suppliers(supplier_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_sp_product
        FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE

) ENGINE=InnoDB;

-- =====================================
-- MODULE 2: INVENTORY MANAGEMENT
-- =====================================

-- Table 6: Inventory

CREATE TABLE inventory (
    warehouse_id INT NOT NULL,
    product_id INT NOT NULL,

    quantity_on_hand INT NOT NULL DEFAULT 0
        CHECK (quantity_on_hand >= 0),

    reserved_quantity INT NOT NULL DEFAULT 0
        CHECK (reserved_quantity >= 0),

    available_quantity INT
        GENERATED ALWAYS AS
        (quantity_on_hand - reserved_quantity) STORED,

    safety_stock INT NOT NULL DEFAULT 0
        CHECK (safety_stock >= 0),

    reorder_level INT NOT NULL DEFAULT 0,

    reorder_quantity INT NOT NULL
        CHECK (reorder_quantity > 0),

    last_restocked_at DATETIME,

    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (warehouse_id, product_id),

    CONSTRAINT chk_reserved_stock
        CHECK (reserved_quantity <= quantity_on_hand),

    CONSTRAINT chk_reorder_level
        CHECK (reorder_level >= safety_stock),

    CONSTRAINT fk_inventory_warehouse
        FOREIGN KEY (warehouse_id)
        REFERENCES warehouses(warehouse_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_inventory_product
        FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE

) ENGINE=InnoDB;

-- Table 7: Inventory Transactions

CREATE TABLE inventory_transactions (
    transaction_id BIGINT AUTO_INCREMENT PRIMARY KEY,

    warehouse_id INT NOT NULL,
    product_id INT NOT NULL,

    transaction_type ENUM(
        'OPENING_STOCK',
        'PURCHASE_RECEIPT',
        'RESERVATION',
        'RESERVATION_RELEASE',
        'SALE_DISPATCH',
        'TRANSFER_OUT',
        'TRANSFER_IN',
        'CUSTOMER_RETURN',
        'ADJUSTMENT_IN',
        'ADJUSTMENT_OUT'
    ) NOT NULL,

    quantity_change INT NOT NULL DEFAULT 0,
    reserved_change INT NOT NULL DEFAULT 0,

    quantity_before INT NOT NULL,
    quantity_after INT NOT NULL,

    reserved_before INT NOT NULL,
    reserved_after INT NOT NULL,

    reference_type VARCHAR(30),
    reference_id BIGINT,

    remarks VARCHAR(255),

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_transaction_quantity
        CHECK (
            quantity_before >= 0
            AND quantity_after >= 0
            AND quantity_after =
                quantity_before + quantity_change
        ),

    CONSTRAINT chk_transaction_reserved
        CHECK (
            reserved_before >= 0
            AND reserved_after >= 0
            AND reserved_before <= quantity_before
            AND reserved_after <= quantity_after
            AND reserved_after =
                reserved_before + reserved_change
        ),

    CONSTRAINT chk_transaction_change
        CHECK (
            quantity_change <> 0
            OR reserved_change <> 0
        ),

    CONSTRAINT fk_transaction_inventory
        FOREIGN KEY (warehouse_id, product_id)
        REFERENCES inventory(warehouse_id, product_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    INDEX idx_transaction_history
        (warehouse_id, product_id, created_at),

    INDEX idx_transaction_reference
        (reference_type, reference_id)

) ENGINE=InnoDB;

-- Table 8: Warehouse Routes

CREATE TABLE warehouse_routes (
    route_id INT AUTO_INCREMENT PRIMARY KEY,

    source_warehouse_id INT NOT NULL,
    destination_warehouse_id INT NOT NULL,

    distance_km DECIMAL(10,2) NOT NULL
        CHECK (distance_km > 0),

    estimated_transit_days INT NOT NULL
        CHECK (estimated_transit_days > 0),

    fixed_transport_cost DECIMAL(12,2) NOT NULL
        CHECK (fixed_transport_cost >= 0),

    cost_per_kg DECIMAL(10,2) NOT NULL
        CHECK (cost_per_kg >= 0),

    max_transfer_weight_kg DECIMAL(12,3) NOT NULL
        CHECK (max_transfer_weight_kg > 0),

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT uq_warehouse_route
        UNIQUE (
            source_warehouse_id,
            destination_warehouse_id
        ),

    CONSTRAINT chk_different_warehouses
        CHECK (
            source_warehouse_id <>
            destination_warehouse_id
        ),

    CONSTRAINT fk_route_source
        FOREIGN KEY (source_warehouse_id)
        REFERENCES warehouses(warehouse_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_route_destination
        FOREIGN KEY (destination_warehouse_id)
        REFERENCES warehouses(warehouse_id)
        ON DELETE RESTRICT

) ENGINE=InnoDB;