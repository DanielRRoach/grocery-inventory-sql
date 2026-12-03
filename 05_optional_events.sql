USE grocery_inventory_demo;

-- Created disabled. Running this file does not change the server scheduler.
CREATE EVENT WeeklyInventoryAudit
ON SCHEDULE EVERY 1 WEEK
STARTS CURRENT_TIMESTAMP
DISABLE
DO
    INSERT INTO InventoryLogs
        (
            ProductID,
            SaleID,
            PurchaseID,
            ChangeType,
            QuantityChange,
            StockBefore,
            StockAfter,
            LogDate,
            Notes
        )
    SELECT
        ProductID,
        NULL,
        NULL,
        'Other',
        0,
        CurrentStock,
        CurrentStock,
        NOW(),
        'Weekly inventory audit'
    FROM Products
    WHERE IsActive = TRUE;

CREATE EVENT DailyExpiredProductCheck
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP
DISABLE
DO
    INSERT INTO InventoryLogs
    (
        ProductID,
        SaleID,
        PurchaseID,
        ChangeType,
        QuantityChange,
        StockBefore,
        StockAfter,
        LogDate,
        Notes)
    SELECT
        p.ProductID,
        NULL,
        p.PurchaseID,
        'Expired',
        0,
        pr.CurrentStock,
        pr.CurrentStock,
        NOW(),
        'Expired purchase batch requires inventory review'
    FROM Purchases p
    JOIN Products pr
        ON p.ProductID = pr.ProductID
    WHERE p.ExpiryDate < CURDATE()
      AND NOT EXISTS (
          SELECT 1
          FROM InventoryLogs il
          WHERE il.PurchaseID = p.PurchaseID
            AND il.ChangeType = 'Expired');
