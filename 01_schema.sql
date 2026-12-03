-- Run once in a fresh local MySQL instance or schema.
CREATE DATABASE grocery_inventory_demo; 
USE grocery_inventory_demo; 
 
CREATE TABLE Categories(  
CategoryID int AUTO_INCREMENT PRIMARY KEY,  
CategoryName Varchar(100) not null 
) ENGINE=InnoDB;  

 
CREATE TABLE Suppliers(  
SupplierID int AUTO_INCREMENT PRIMARY KEY,  
SupplierName VarChar(100) not null,  
ContactName VarChar(75) not null,  
Phone VarChar(25) not null,  
Email VarChar(255),  
Address VarChar(255),  
IsActive Boolean DEFAULT TRUE not null  
) ENGINE=InnoDB;  

 
CREATE TABLE Products(  
ProductID int AUTO_INCREMENT PRIMARY KEY,  
CategoryID int not null,  
SupplierID int,  
ProductName varchar(255) not null,  
RetailPrice decimal(10,2) not null,  
CurrentStock int not null,  
ReorderLevel int not null,  
IsActive Bool DEFAULT TRUE not null,  
FOREIGN key (CategoryID) REFERENCES Categories(CategoryID),  
FOREIGN key (SupplierID) REFERENCES Suppliers(SupplierID)  
) ENGINE=InnoDB;  

 
CREATE TABLE Transactions(  
TransactionID int AUTO_INCREMENT PRIMARY KEY,  
Amount decimal(10,2) not null,  
TransactionDate datetime not null,  
PaymentMethod enum('Credit','Debit','Cash','Gift Card'),  
ProcessedBy varchar(255) 
) ENGINE=InnoDB; 

 
CREATE TABLE Sales(  
SaleID int AUTO_INCREMENT PRIMARY KEY,  
ProductID INT not null,  
TransactionID int not null,  
QuantitySold INT not null,  
UnitPrice decimal(10,2) not null,  
SaleDate datetime not null,  
FOREIGN key (ProductID) REFERENCES Products(ProductID),  
FOREIGN key (TransactionID) REFERENCES Transactions(TransactionID)  
) ENGINE=InnoDB;  

 
CREATE TABLE Purchases(  
PurchaseID int AUTO_INCREMENT PRIMARY KEY,  
ProductID int not null,  
SupplierID int not null,  
QuantityPurchased int not null,  
UnitCost decimal(10,2) not null,  
PurchaseDate datetime not null,  
ExpiryDate date,  
FOREIGN key (ProductID) REFERENCES Products(ProductID),  
FOREIGN key (SupplierID) REFERENCES Suppliers(SupplierID)  
) ENGINE=InnoDB;  

 
CREATE TABLE InventoryLogs( 
InventoryLogID int AUTO_INCREMENT PRIMARY KEY,  
ProductID int not null,  
SaleID int,  
PurchaseID int,  
ChangeType enum('Purchase','Sale','Damage','Theft','Expired','Other'),  
QuantityChange int,  
StockBefore int not null,  
StockAfter int not null,  
LogDate datetime not null,  
Notes varchar(255),  
FOREIGN key (ProductID) REFERENCES Products(ProductID),  
FOREIGN key (SaleID) REFERENCES Sales(SaleID),  
FOREIGN key (PurchaseID) REFERENCES Purchases(PurchaseID)  
) ENGINE=InnoDB;
