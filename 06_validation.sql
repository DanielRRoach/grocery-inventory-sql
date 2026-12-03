USE grocery_inventory_demo;

-- Expect Apples (below reorder, 5 sold, 4.2 days) and Rice (at reorder, no coverage estimate).
SELECT ProductName, ReorderStatus, RecentSales, ApproximateStockCoverage
FROM vw_LowStockProducts
ORDER BY ProductID;

-- Expect Sample sales revenue to reconcile to 16.00 across all products.
SELECT ProductName, TotalQuantitySold, TotalSalesRevenue, NumberOfSales
FROM vw_ProductSalesSummary
ORDER BY ProductID;

SELECT ProductName, TotalPurchased, TotalSold, TotalAdjustments, NumberOfMovements
FROM vw_InventoryMovementSummary
ORDER BY ProductID;

-- Expect zero rows. Pre-aggregate sale lines before checking transaction headers.
SELECT t.TransactionID, t.Amount, COALESCE(x.LineTotal, 0) AS LineTotal
FROM Transactions AS t
LEFT JOIN (
    SELECT TransactionID, SUM(QuantitySold * UnitPrice) AS LineTotal
    FROM Sales
    GROUP BY TransactionID
) AS x USING (TransactionID)
WHERE t.Amount <> COALESCE(x.LineTotal, 0);

-- Expect zero rows. Check that each movement balances.
SELECT InventoryLogID, StockBefore, QuantityChange, StockAfter
FROM InventoryLogs
WHERE StockBefore + QuantityChange <> StockAfter;

-- Expect zero rows. Reconcile current stock to the final recorded change where a log exists.
WITH RankedLogs AS (
    SELECT ProductID, StockAfter,
           ROW_NUMBER() OVER (
               PARTITION BY ProductID ORDER BY LogDate DESC, InventoryLogID DESC
           ) AS RowNum
    FROM InventoryLogs
)
SELECT p.ProductID, p.CurrentStock, r.StockAfter
FROM Products AS p
JOIN RankedLogs AS r ON r.ProductID = p.ProductID AND r.RowNum = 1
WHERE p.CurrentStock <> r.StockAfter;
