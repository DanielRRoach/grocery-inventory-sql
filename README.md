# Grocery Inventory and Sales Management System

This MySQL project grew out of a group database management project at Humber College. We designed a database to track how stock comes into a grocery store, how it leaves through sales or adjustments, and how staff can use those records to decide what needs a closer look.

The repository includes a reproducible version of the seven-table design and three reporting views. It uses a small synthetic dataset so each result can be checked against the underlying transactions. The inventory loss procedure in this repo adapts one of the stored procedures from the coursework. The separate sale-or-purchase procedure is described in the original course report.

## My contribution

I designed the ERD and database schema, developed the stored procedures, and contributed to the written report. The reporting views and the broader database implementation were part of the group project.

## Database design

![Seven-table relationship diagram showing categories, suppliers, products, transactions, sales, purchases, and inventory logs](schema.png)

| Table | What one row represents |
| --- | --- |
| Categories | One product category |
| Suppliers | One supplier |
| Products | One product and its current stock level |
| Transactions | One checkout transaction |
| Sales | One product line within a checkout transaction |
| Purchases | One inbound purchase batch for a product |
| InventoryLogs | One stock movement, snapshot, or flag |

A product can have no assigned supplier. A log can reference a sale, a purchase, or neither. For example, the seed data records two damaged apples without attaching the adjustment to a checkout.

## What the views answer

| View | Question it helps answer |
| --- | --- |
| `vw_LowStockProducts` | Which products have reached reorder level, and how long might stock last at the observed sales pace? |
| `vw_ProductSalesSummary` | How many units and how much revenue did each product generate, including products with zero sales? |
| `vw_InventoryMovementSummary` | How much stock moved through purchases, sales, and other adjustments? |

The low-stock view uses the fixed demo reporting week of August 1–7, 2026. Apples have three units left and sold five during that week, giving about 4.2 days of estimated coverage. Rice is at its reorder level, but zero observed sales leave coverage unknown. The week is deliberately short and the coverage calculation is a simple estimate.

## Run the project

1. Connect MySQL Workbench to a local MySQL 8 server. Use an account that can create a demo schema, tables, and views.
2. Open and run [01_schema.sql](sql/01_schema.sql), [02_seed.sql](sql/02_seed.sql), and [03_views.sql](sql/03_views.sql) in order. Run the schema and seed once on a fresh setup.
3. Run [06_validation.sql](sql/06_validation.sql). Compare the result sets with the checks below.
4. If you want to explore stored programs, run [04_optional_routines.sql](sql/04_optional_routines.sql) with an account permitted to create routines. [05_optional_events.sql](sql/05_optional_events.sql) requires the `EVENT` privilege and creates both schedules disabled.

After checking the baseline results, you can try the loss procedure in a fresh session with no active transaction. This call changes the seed data.

```sql
USE grocery_inventory_demo;
CALL RecordInventoryLoss(1, 1, 'Damage', 'Demo adjustment');
CALL GetProductStock(1, @stock);
SELECT @stock AS AppleStock;
```

Apples should drop from three units to two, with a new log showing a change of −1. Calling the procedure with a quantity greater than the remaining stock should fail and leave both tables as they were. Use a clean local instance to repeat from the original seed state.

The weekly event records a stock snapshot. The expiry event flags a dated purchase batch for review without changing on-hand stock. It uses the server date and the original project’s existence check to avoid repeat flags during normal sequential runs. This demo does not track how much stock remains in each specific purchase batch.

## Expected checks

- Apples and rice appear in the low-stock view. Carrots are above reorder level.
- The product sales view returns all three products. Apples contribute 10.00, carrots contribute 6.00, and rice contributes 0.00.
- Apples show 10 units purchased, 5 sold, and 2 removed due to damage.
- The three exception queries return zero rows for transaction reconciliation, movement arithmetic, and current stock reconciliation.
