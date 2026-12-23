USE inventrix;

-- Query 1: Warehouse-wise inventory status

SELECT
    w.warehouse_name,
    p.product_name,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.available_quantity,
    i.safety_stock,
    i.reorder_level,

    CASE
        WHEN i.available_quantity = 0
            THEN 'OUT OF AVAILABLE STOCK'

        WHEN i.available_quantity < i.safety_stock
            THEN 'CRITICAL'

        WHEN i.available_quantity <= i.reorder_level
            THEN 'REORDER REQUIRED'

        ELSE 'HEALTHY'
    END AS inventory_status

FROM inventory i

JOIN warehouses w
    ON i.warehouse_id = w.warehouse_id

JOIN products p
    ON i.product_id = p.product_id;

-- Query 2: Inventory transaction history

SELECT
    t.transaction_id,
    w.warehouse_name,
    p.product_name,
    t.transaction_type,
    t.quantity_before,
    t.quantity_change,
    t.quantity_after,
    t.reserved_before,
    t.reserved_change,
    t.reserved_after,
    t.created_at

FROM inventory_transactions t

JOIN warehouses w
    ON t.warehouse_id = w.warehouse_id

JOIN products p
    ON t.product_id = p.product_id

ORDER BY
    t.created_at DESC,
    t.transaction_id DESC;

-- Query 3: Warehouse-wise stock movement summary

SELECT
    w.warehouse_name,

    SUM(
        CASE
            WHEN t.quantity_change > 0
            THEN t.quantity_change
            ELSE 0
        END
    ) AS total_stock_in,

    SUM(
        CASE
            WHEN t.quantity_change < 0
            THEN ABS(t.quantity_change)
            ELSE 0
        END
    ) AS total_stock_out

FROM inventory_transactions t

JOIN warehouses w
    ON t.warehouse_id = w.warehouse_id

WHERE t.transaction_type <> 'OPENING_STOCK'

GROUP BY
    w.warehouse_id,
    w.warehouse_name;

-- Query 4: Warehouse transportation network

SELECT
    r.route_id,
    src.warehouse_name AS source_warehouse,
    dest.warehouse_name AS destination_warehouse,
    r.distance_km,
    r.estimated_transit_days,
    r.fixed_transport_cost,
    r.cost_per_kg,
    r.max_transfer_weight_kg

FROM warehouse_routes r

JOIN warehouses src
    ON r.source_warehouse_id = src.warehouse_id

JOIN warehouses dest
    ON r.destination_warehouse_id = dest.warehouse_id

WHERE r.is_active = TRUE
    AND src.status = 'ACTIVE'
    AND dest.status = 'ACTIVE';

-- Query 5: Feasible stock transfer options

SET @required_quantity = 100;
SET @destination_id = 2;
SET @product_id = 1;
SET @max_days = 3;

SELECT
    src.warehouse_name AS source_warehouse,
    dest.warehouse_name AS destination_warehouse,
    p.product_name,

    GREATEST(
        0,
        i.available_quantity - i.safety_stock
    ) AS transferable_quantity,

    @required_quantity * p.unit_weight_kg
        AS shipment_weight,

    r.estimated_transit_days,

    r.fixed_transport_cost +
    (
        @required_quantity *
        p.unit_weight_kg *
        r.cost_per_kg
    ) AS estimated_transfer_cost

FROM warehouse_routes r

JOIN warehouses src
    ON r.source_warehouse_id = src.warehouse_id

JOIN warehouses dest
    ON r.destination_warehouse_id = dest.warehouse_id

JOIN inventory i
    ON r.source_warehouse_id = i.warehouse_id

JOIN products p
    ON i.product_id = p.product_id

WHERE r.destination_warehouse_id = @destination_id

    AND i.product_id = @product_id

    AND r.is_active = TRUE

    AND src.status = 'ACTIVE'
    AND dest.status = 'ACTIVE'
    AND p.status = 'ACTIVE'

    AND i.available_quantity - i.safety_stock
        >= @required_quantity

    AND @required_quantity * p.unit_weight_kg
        <= r.max_transfer_weight_kg

    AND r.estimated_transit_days <= @max_days

ORDER BY estimated_transfer_cost ASC;