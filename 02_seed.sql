USE grocery_inventory_demo;

START TRANSACTION;

INSERT INTO Categories (CategoryID, CategoryName)
VALUES (1, 'Produce'), (2, 'Pantry');

INSERT INTO Suppliers (SupplierID, SupplierName, ContactName, Phone, Email)
VALUES (1, 'Sample Produce Supply', 'Demo Contact', '555-0100', 'produce@example.invalid');

INSERT INTO Products
    (ProductID, CategoryID, SupplierID, ProductName, RetailPrice, CurrentStock, ReorderLevel)
VALUES
    (1, 1, 1, 'Apples', 2.00, 3, 5),
    (2, 2, NULL, 'Rice', 5.00, 5, 5),
    (3, 1, 1, 'Carrots', 3.00, 12, 4);

INSERT INTO Transactions (TransactionID, Amount, TransactionDate, PaymentMethod)
VALUES (1, 16.00, '2026-08-03 09:00:00', 'Debit');

INSERT INTO Sales (SaleID, ProductID, TransactionID, QuantitySold, UnitPrice, SaleDate)
VALUES
    (1, 1, 1, 5, 2.00, '2026-08-03 09:00:00'),
    (2, 3, 1, 2, 3.00, '2026-08-03 09:00:00');

INSERT INTO Purchases
    (PurchaseID, ProductID, SupplierID, QuantityPurchased, UnitCost, PurchaseDate, ExpiryDate)
VALUES
    (1, 1, 1, 10, 1.00, '2026-08-01 08:00:00', '2026-08-06'),
    (2, 3, 1, 14, 1.50, '2026-08-01 08:00:00', '2026-08-12');

INSERT INTO InventoryLogs
    (ProductID, SaleID, PurchaseID, ChangeType, QuantityChange, StockBefore, StockAfter, LogDate)
VALUES
    (1, NULL, 1, 'Purchase', 10, 0, 10, '2026-08-01 08:00:00'),
    (3, NULL, 2, 'Purchase', 14, 0, 14, '2026-08-01 08:00:00'),
    (1, 1, NULL, 'Sale', -5, 10, 5, '2026-08-03 09:00:00'),
    (3, 2, NULL, 'Sale', -2, 14, 12, '2026-08-03 09:00:00'),
    (1, NULL, NULL, 'Damage', -2, 5, 3, '2026-08-04 10:00:00');

COMMIT;
