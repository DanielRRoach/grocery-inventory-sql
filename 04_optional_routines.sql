USE grocery_inventory_demo;

DELIMITER $$
CREATE PROCEDURE GetProductStock(IN p_product_id INT, OUT p_current_stock INT)
READS SQL DATA
SQL SECURITY INVOKER
BEGIN
    SET p_current_stock = (
        SELECT CurrentStock FROM Products WHERE ProductID = p_product_id
    );
END$$

-- Call in a standalone session with no active transaction.
-- This routine owns the transaction and records non-sale stock losses.
CREATE PROCEDURE RecordInventoryLoss(
    IN p_product_id INT,
    IN p_quantity INT,
    IN p_reason VARCHAR(20),
    IN p_notes VARCHAR(255)
)
MODIFIES SQL DATA
SQL SECURITY INVOKER
BEGIN
    DECLARE v_stock_before INT DEFAULT NULL;
    DECLARE v_stock_after INT;

    IF p_quantity IS NULL OR p_quantity <= 0
        OR p_reason IS NULL OR p_reason NOT IN ('Damage', 'Theft', 'Expired', 'Other') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Provide a positive quantity and valid loss reason';
    END IF;

    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            ROLLBACK;
            RESIGNAL;
        END;

        START TRANSACTION;

        SELECT CurrentStock INTO v_stock_before
        FROM Products
        WHERE ProductID = p_product_id
        FOR UPDATE;

        IF v_stock_before IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Product not found';
        END IF;

        IF p_quantity > v_stock_before THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantity exceeds current stock';
        END IF;

        SET v_stock_after = v_stock_before - p_quantity;

        INSERT INTO InventoryLogs
            (ProductID, ChangeType, QuantityChange, StockBefore, StockAfter, LogDate, Notes)
        VALUES
            (p_product_id, p_reason, -p_quantity, v_stock_before, v_stock_after, NOW(), p_notes);

        UPDATE Products
        SET CurrentStock = v_stock_after
        WHERE ProductID = p_product_id;

        COMMIT;
    END;
END$$

CREATE FUNCTION ShelfLifeDays(p_expiry_date DATE, p_as_of_date DATE)
RETURNS INT
DETERMINISTIC
NO SQL
SQL SECURITY INVOKER
BEGIN
    RETURN DATEDIFF(p_expiry_date, p_as_of_date);
END$$
DELIMITER ;

CALL GetProductStock(1, @current_stock);
SELECT @current_stock AS AppleStock;  -- 3 before any new loss
SELECT ShelfLifeDays('2026-08-06', '2026-08-04') AS DaysRemaining;  -- 2
