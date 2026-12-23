USE inventrix;

-- Warehouse sample data

INSERT INTO warehouses
(warehouse_code, warehouse_name, city, state, capacity)
VALUES
('WH001', 'Eastern Hub', 'Kolkata', 'West Bengal', 5000),
('WH002', 'Southern Hub', 'Chennai', 'Tamil Nadu', 4000),
('WH003', 'Western Hub', 'Mumbai', 'Maharashtra', 6000);

-- Category sample data

INSERT INTO categories
(category_name, description)
VALUES
('Computers', 'Laptops and desktops'),
('Peripherals', 'Keyboards and mice'),
('Displays', 'Monitors and screens'),
('Storage', 'SSDs and hard drives'),
('Networking', 'Routers and switches');

-- Product sample data

INSERT INTO products
(sku, product_name, category_id, selling_price, unit_weight_kg)
VALUES
('LAP-001', 'Dell Inspiron', 1, 55000.00, 2.000),
('LAP-002', 'HP Pavilion', 1, 62000.00, 1.800),
('KEY-001', 'Logitech Keyboard', 2, 1500.00, 0.500),
('MOU-001', 'Logitech Mouse', 2, 800.00, 0.100),
('MON-001', 'Samsung Monitor', 3, 12000.00, 3.500),
('SSD-001', 'Samsung 1TB SSD', 4, 6500.00, 0.080),
('NET-001', 'TP-Link Router', 5, 2500.00, 0.300);

-- Supplier sample data

INSERT INTO suppliers
(supplier_code, supplier_name, email, city, state,
 reliability_score)
VALUES
('SUP001', 'TechSource Electronics',
 'sales@techsource.example',
 'Delhi', 'Delhi', 95.00),

('SUP002', 'Prime Digital Supplies',
 'sales@primedigital.example',
 'Mumbai', 'Maharashtra', 88.00),

('SUP003', 'NextGen Components',
 'sales@nextgen.example',
 'Bengaluru', 'Karnataka', 92.00),

('SUP004', 'ElectroLink Distribution',
 'sales@electrolink.example',
 'Chennai', 'Tamil Nadu', 85.00),

('SUP005', 'Vertex Technologies',
 'sales@vertex.example',
 'Hyderabad', 'Telangana', 97.00);

 -- Supplier Product sample data

INSERT INTO supplier_products
(supplier_id, product_id, purchase_price,
 lead_time_days, min_order_quantity, max_order_quantity)
VALUES
(1, 1, 48000.00, 5, 10, 500),
(2, 1, 46000.00, 8, 20, 400),
(5, 1, 49000.00, 2, 5, 300),

(1, 2, 55000.00, 4, 10, 400),
(3, 2, 53000.00, 6, 15, 350),

(2, 3, 1000.00, 4, 20, 1000),
(3, 3, 1100.00, 3, 10, 800),

(3, 4, 500.00, 3, 20, 1000),
(4, 4, 450.00, 5, 30, 1200),

(1, 5, 10000.00, 5, 10, 300),
(5, 5, 10500.00, 2, 5, 250),

(2, 6, 5000.00, 6, 10, 500),
(4, 6, 5200.00, 3, 10, 400),

(3, 7, 1800.00, 4, 10, 600),
(5, 7, 1900.00, 2, 5, 500);

-- Inventory sample data

INSERT INTO inventory
(warehouse_id, product_id, quantity_on_hand,
 reserved_quantity, safety_stock,
 reorder_level, reorder_quantity)
VALUES

-- Kolkata Warehouse
(1, 1, 500, 100, 80, 150, 200),
(1, 2, 300, 50, 50, 100, 150),
(1, 3, 800, 100, 100, 200, 400),
(1, 4, 1000, 150, 150, 300, 500),
(1, 5, 250, 30, 40, 80, 100),
(1, 6, 400, 50, 60, 120, 200),
(1, 7, 350, 40, 50, 100, 150),

-- Chennai Warehouse
(2, 1, 100, 80, 80, 150, 200),
(2, 2, 150, 30, 50, 100, 150),
(2, 3, 200, 50, 100, 200, 400),
(2, 4, 500, 100, 150, 300, 500),
(2, 5, 80, 50, 40, 80, 100),
(2, 6, 120, 40, 60, 120, 200),
(2, 7, 90, 20, 50, 100, 150),

-- Mumbai Warehouse
(3, 1, 350, 50, 80, 150, 200),
(3, 2, 400, 60, 50, 100, 150),
(3, 3, 900, 100, 100, 200, 400),
(3, 4, 1200, 200, 150, 300, 500),
(3, 5, 300, 40, 40, 80, 100),
(3, 6, 500, 70, 60, 120, 200),
(3, 7, 450, 50, 50, 100, 150);

-- Initial inventory transaction records

INSERT INTO inventory_transactions
(
    warehouse_id,
    product_id,
    transaction_type,
    quantity_change,
    reserved_change,
    quantity_before,
    quantity_after,
    reserved_before,
    reserved_after,
    remarks
)
SELECT
    warehouse_id,
    product_id,
    'OPENING_STOCK',
    quantity_on_hand,
    reserved_quantity,
    0,
    quantity_on_hand,
    0,
    reserved_quantity,
    'Initial inventory balance'
FROM inventory;