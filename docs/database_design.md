# Inventrix — Database Design

## Database Technology

- Database: MySQL 8.0
- Storage Engine: InnoDB
- Database Name: inventrix

## Module 1: Master Data

### Table 1: Warehouses

**Purpose:** Stores information about warehouses operated by the organization.

**Primary Key:** warehouse_id

**Unique Key:** warehouse_code

**Attributes:**

- warehouse_id
- warehouse_code
- warehouse_name
- city
- state
- capacity
- status
- created_at
- updated_at

**Business Rules:**

- Every warehouse must have a unique warehouse code.
- Warehouse capacity must be greater than zero.
- Warehouse status must be ACTIVE or INACTIVE.
- Inactive warehouses cannot receive new stock allocations.
- Historical warehouse records must be preserved.
- Total physical inventory must not exceed warehouse capacity.

**Design Decision:** Warehouse information is maintained separately from product inventory to support multiple warehouse locations and reduce data redundancy. Capacity is measured in product units for the initial implementation.

Capacity enforcement and allocation restrictions will be implemented through inventory transactions and backend validation.

### Table 2: Categories

**Purpose:** Classifies products into logical groups for inventory management, forecasting and analytics.

**Primary Key:** category_id

**Unique Key:** category_name

**Attributes:**

- category_id
- category_name
- description
- created_at

**Business Rules:**

- Every category must have a unique name.
- A category can contain multiple products.
- A category cannot be deleted while products reference it.

**Design Decision:** Categories are stored separately to reduce redundancy and prevent update anomalies.

### Table 3: Products

**Purpose:** Maintains centralized product information independent of warehouse locations.

**Primary Key:** product_id

**Unique Key:** sku

**Foreign Key:** category_id references categories(category_id).

**Attributes:**

- product_id
- sku
- product_name
- category_id
- description
- selling_price
- unit_weight_kg
- status
- created_at
- updated_at

**Business Rules:**

- Every product must have a unique SKU.
- Every product must belong to a valid category.
- Selling price cannot be negative.
- Product weight must be greater than zero.
- Product status must be ACTIVE or INACTIVE.
- Historical product records must be preserved.

**Relationship:** Categories and Products share a one-to-many relationship.

**Design Decision:** Stock quantities and supplier-specific purchase prices are maintained in separate tables to support multiple warehouses and suppliers without data redundancy.

### Table 4: Suppliers

**Purpose:** Maintains information about suppliers used for product procurement.

**Primary Key:** supplier_id

**Unique Key:** supplier_code

**Attributes:** supplier_id, supplier_code, supplier_name, email, phone, city, state, reliability_score, status, created_at, updated_at.

**Business Rules:**

- Every supplier must have a unique supplier code.
- Reliability score must range from 0 to 100.
- Inactive suppliers must not receive new purchase orders.
- Historical supplier records must be preserved.

**Design Decision:** Supplier reliability is initially represented using synthetic scores and may later be calculated from historical delivery performance.

### Table 5: Supplier Products

**Purpose:** Maintains supplier-specific product pricing, lead times and order quantity restrictions.

**Composite Primary Key:** (supplier_id, product_id)

**Foreign Keys:**

- supplier_id references suppliers(supplier_id).
- product_id references products(product_id).

**Attributes:** supplier_id, product_id, purchase_price, lead_time_days, min_order_quantity, max_order_quantity, is_available, updated_at.

**Business Rules:**

- Each supplier-product combination must be unique.
- Purchase price must be positive.
- Delivery lead time must be greater than zero.
- Minimum order quantity must be positive.
- Maximum order quantity cannot be less than minimum order quantity.
- Unavailable products must be excluded from procurement recommendations.

**Relationship:** Suppliers and Products share a many-to-many relationship through the supplier_products junction table.

**Design Decision:** Supplier-specific pricing and delivery information are stored separately from the products table to support supplier comparison and procurement optimization.

## Module 2: Inventory Management

### Table 6: Inventory

**Purpose:** Maintains warehouse-specific product inventory, stock reservations and replenishment thresholds.

**Composite Primary Key:** (warehouse_id, product_id)

**Foreign Keys:**

- warehouse_id references warehouses(warehouse_id).
- product_id references products(product_id).

**Attributes:** warehouse_id, product_id, quantity_on_hand, reserved_quantity, available_quantity, safety_stock, reorder_level, reorder_quantity, last_restocked_at, updated_at.

**Business Rules:**

- Each warehouse-product combination must be unique.
- Physical and reserved stock cannot be negative.
- Reserved stock cannot exceed physical stock.
- Available stock is automatically calculated as physical stock minus reserved stock.
- Safety stock cannot be negative.
- Reorder level must be greater than or equal to safety stock.
- Reorder quantity must be positive.
- Total physical inventory must not exceed warehouse capacity.
- Stock reservations and movements must be performed using atomic database transactions.

**Relationship:** Warehouses and Products share a many-to-many relationship through the inventory table.

**Advanced DBMS Features:** Composite primary keys, foreign keys, generated columns, CHECK constraints and automatic timestamps.

**Design Decision:** Physical stock and reserved stock are maintained separately to prevent over-allocation. Available stock is implemented as a stored generated column to maintain consistency.

Warehouse capacity enforcement and concurrency control will be implemented during transaction management. Initial reorder levels and safety stock values are synthetic and will later be refined using demand forecasting and procurement optimization.

### Table 7: Inventory Transactions

**Purpose:** Maintains a complete historical record of physical inventory movements and stock reservation changes.

**Primary Key:** transaction_id

**Composite Foreign Key:** (warehouse_id, product_id) references inventory(warehouse_id, product_id).

**Attributes:** transaction_id, warehouse_id, product_id, transaction_type, quantity_change, reserved_change, quantity_before, quantity_after, reserved_before, reserved_after, reference_type, reference_id, remarks, created_at.

**Business Rules:**

- Every inventory transaction must reference a valid warehouse-product combination.
- Physical and reserved inventory balances cannot be negative.
- Reserved inventory cannot exceed physical inventory.
- Closing balances must equal opening balances plus the corresponding changes.
- Every transaction must record a physical or reserved inventory change.
- Inventory updates and transaction records must be committed atomically.
- Historical transaction records must not be modified or deleted through normal application operations.
- Incorrect historical transactions must be corrected using compensating transactions.

**Indexes:**

- idx_transaction_history: warehouse_id, product_id, created_at.
- idx_transaction_reference: reference_type, reference_id.

**Relationship:** Inventory and Inventory Transactions share a one-to-many relationship.

**Advanced DBMS Features:** Composite foreign keys, composite indexes, CHECK constraints, ACID transactions and audit trails.

**Design Decision:** Current inventory balances and historical stock movements are maintained separately. Transaction records store before-and-after balances for traceability and auditing.

Reference identifiers are maintained as flexible application-validated references. Transaction-specific validation, append-only permissions and atomic stock updates will be implemented during backend development.

### Table 8: Warehouse Routes

**Purpose:** Maintains directional transportation connections between warehouses for inventory redistribution and transportation cost optimization.

**Primary Key:** route_id

**Composite Unique Key:** (source_warehouse_id, destination_warehouse_id)

**Foreign Keys:**

- source_warehouse_id references warehouses(warehouse_id).
- destination_warehouse_id references warehouses(warehouse_id).

**Attributes:** route_id, source_warehouse_id, destination_warehouse_id, distance_km, estimated_transit_days, fixed_transport_cost, cost_per_kg, max_transfer_weight_kg, is_active, updated_at.

**Business Rules:**

- Source and destination warehouses must be different.
- Each directional warehouse route must be unique.
- Distance and transit duration must be positive.
- Transportation costs cannot be negative.
- Maximum shipment weight must be positive.
- Inactive routes and warehouses must be excluded from new transfer recommendations.
- Stock transfers must satisfy inventory availability, safety stock, shipment weight, destination capacity and delivery requirements.

**Relationship:** Warehouses have a recursive many-to-many relationship through warehouse_routes.

**Advanced DBMS Features:** Composite unique constraints, multiple foreign keys referencing the same table, CHECK constraints and multiple joins using table aliases.

**Design Decision:** Transportation routes are directional because costs and transit durations may vary by direction. Transportation cost is calculated using a fixed shipment cost and a variable weight-based cost.

Initial route distances, costs, shipment limits and transit times are synthetic. The initial implementation assumes direct routes and a simplified transportation pricing model.