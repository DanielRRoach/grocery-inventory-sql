USE grocery_inventory_demo;

CREATE VIEW vw_LowStockProducts AS
SELECT
    # 1. Which products are low in stock?
    p.ProductID,
    p.ProductName,
    c.CategoryName,

    # 2. Does it need replenishment and how urgent is the need?
    p.CurrentStock,
    p.ReorderLevel,

    CASE
        WHEN p.CurrentStock < p.ReorderLevel
            THEN 'Below Reorder Level'
        WHEN p.CurrentStock = p.ReorderLevel
            THEN 'At Reorder Level'
    END AS ReorderStatus,

    COALESCE(rs.RecentSales, 0) AS RecentSales,

    CASE
        WHEN COALESCE(rs.RecentSales, 0) > 0
        THEN ROUND(
            p.CurrentStock / (rs.RecentSales / 7.0),
            1
        )
        ELSE NULL
    END AS ApproximateStockCoverage,

    # 3. Whom should we contact?
    s.SupplierName,
    s.Phone AS SupplierPhone,
    s.Email AS SupplierEmail

FROM Products AS p

INNER JOIN Categories AS c
    ON p.CategoryID = c.CategoryID

LEFT JOIN Suppliers AS s
    ON p.SupplierID = s.SupplierID

LEFT JOIN (
    SELECT
        ProductID,
        SUM(QuantitySold) AS RecentSales
    FROM Sales
    WHERE SaleDate >= '2026-08-01'
      AND SaleDate <  '2026-08-08'
    GROUP BY ProductID
) AS rs
    ON p.ProductID = rs.ProductID

WHERE p.CurrentStock <= p.ReorderLevel;

CREATE VIEW vw_ProductSalesSummary AS
SELECT
    p.ProductID,
    p.ProductName,
    c.CategoryName,
    COALESCE(SUM(s.QuantitySold), 0) AS TotalQuantitySold,
    COALESCE(SUM(s.QuantitySold * s.UnitPrice), 0.00) AS TotalSalesRevenue,
    COUNT(s.SaleID) AS NumberOfSales
FROM Products AS p
INNER JOIN Categories AS c
    ON p.CategoryID = c.CategoryID
LEFT JOIN Sales AS s
    ON p.ProductID = s.ProductID
GROUP BY
    p.ProductID,
    p.ProductName,
    c.CategoryName;

CREATE VIEW vw_InventoryMovementSummary AS
SELECT
    p.ProductID,
    p.ProductName,
    c.CategoryName,
    COALESCE(SUM(
        CASE
            WHEN il.ChangeType = 'Purchase'
            THEN il.QuantityChange
            ELSE 0
        END
    ), 0) AS TotalPurchased,
    COALESCE(SUM(
        CASE
            WHEN il.ChangeType = 'Sale'
            THEN ABS(il.QuantityChange)
            ELSE 0
        END
    ), 0) AS TotalSold,
    COALESCE(SUM(
        CASE
            WHEN il.ChangeType IN ('Damage', 'Theft', 'Expired', 'Other')
            THEN ABS(il.QuantityChange)
            ELSE 0
        END
    ), 0) AS TotalAdjustments,
    COUNT(il.InventoryLogID) AS NumberOfMovements

FROM Products AS p
INNER JOIN Categories AS c
    ON p.CategoryID = c.CategoryID
LEFT JOIN InventoryLogs AS il
    ON p.ProductID = il.ProductID
GROUP BY
    p.ProductID,
    p.ProductName,
    c.CategoryName;
