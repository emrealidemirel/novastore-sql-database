-- VERİ TABANI OLUŞTURMA
CREATE DATABASE NovaStoreDB;
GO

USE NovaStoreDB;
GO

-- TABLOLARIN OLUŞTURULMASI

-- Categories (Kategoriler Tablosu)
CREATE TABLE Categories (
CategoryID INT IDENTITY(1,1) PRIMARY KEY,
CategoryName VARCHAR(50) NOT NULL
);

-- Customers (Müşteriler Tablosu)
CREATE TABLE Customers(
CustomerID INT IDENTITY(1,1) PRIMARY KEY,
FullName VARCHAR(50),
City VARCHAR(20),
Email VARCHAR(100) UNIQUE
);

-- Products (Ürünler Tablosu)
CREATE TABLE Products(
ProductID INT IDENTITY(1,1) PRIMARY KEY,
ProductName VARCHAR(100) NOT NULL,
Price DECIMAL(10,2),
Stock INT DEFAULT 0,
CategoryID INT,
FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);

-- Orders (Siparişler Tablosu)
CREATE TABLE Orders(
OrderID INT IDENTITY(1,1) PRIMARY KEY,
CustomerID INT,
OrderDate DATETIME DEFAULT GETDATE(),
TotalAmount DECIMAL(10,2),
FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

-- Order Details (Sipariş Detayları Tablosu)
CREATE TABLE OrderDetails(
DetailID INT IDENTITY(1,1) PRIMARY KEY,
OrderID INT,
ProductID INT,
Quantity INT,
FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- ÖRNEK VERİ EKLEME (INSERT)

-- Categories
INSERT INTO Categories (CategoryName)
VALUES
('Elektronik'),
('Giyim'),
('Kitap'),
('Kozmetik'),
('Ev ve Yaşam');

-- Products
INSERT INTO Products (ProductName, Price, Stock, CategoryID)
VALUES
('Laptop',25000,15,1),
('Akıllı Telefon',18000,30,1),
('Bluetooth Kulaklık',1200,40,1),
('Tişört',350,50,2),
('Kot Pantolon',900,25,2),
('Roman Kitap',120,80,3),
('Kişisel Gelişim Kitabı',180,60,3),
('Parfüm',950,20,4),
('Ruj',250,35,4),
('Kahve Makinesi',3200,12,5),
('Blender',2100,15,5),
('Elektrikli Süpürge',4500,8,5);

-- Customers
INSERT INTO Customers (FullName, City, Email)
VALUES
('Ahmet Yılmaz','İstanbul','ahmet@gmail.com'),
('Ayşe Demir','Ankara','ayse@gmail.com'),
('Mehmet Kaya','İzmir','mehmet@gmail.com'),
('Zeynep Çelik','Bursa','zeynep@gmail.com'),
('Ali Vural','Antalya','ali@gmail.com'),
('Fatma Şahin','İstanbul','fatma@gmail.com');

-- Orders
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount)
VALUES
(1,'2024-01-05',25000),
(2,'2024-01-10',900),
(3,'2024-01-12',350),
(1,'2024-02-02',1200),
(4,'2024-02-10',2100),
(5,'2024-02-15',120),
(6,'2024-03-01',3200),
(2,'2024-03-03',250),
(3,'2024-03-05',4500),
(1,'2024-03-06',180);

-- Order Details
INSERT INTO OrderDetails (OrderID, ProductID, Quantity)
VALUES
(1,1,1),
(2,5,1),
(3,4,1),
(4,3,1),
(5,11,1),
(6,6,1),
(7,10,1),
(8,9,1),
(9,12,1),
(10,7,1);

-- SORGULAMA VE ANALİZ

-- 1) Temel Listeleme
SELECT ProductName, Stock
FROM Products
WHERE Stock < 20
ORDER BY Stock DESC;

-- 2) Veri Birleştirme
SELECT c.FullName, c.City, o.OrderDate, o.TotalAmount
FROM Customers c
INNER JOIN Orders o
ON c.CustomerID = o.CustomerID;

-- 3) Çoklu Birleştirme ve Detay Raporu
SELECT p.ProductName, p.Price, cat.CategoryName
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID
JOIN Categories cat ON p.CategoryID = cat.CategoryID
WHERE c.FullName = 'Ahmet Yılmaz';

-- 4) Gruplama ve Aggregate Fonksiyonlar
SELECT cat.CategoryName,
COUNT(p.ProductID) AS UrunSayisi
FROM Categories cat
LEFT JOIN Products p
ON cat.CategoryID = p.CategoryID
GROUP BY cat.CategoryName;

-- 5) Ciro Analizi
SELECT c.FullName,
SUM(o.TotalAmount) AS ToplamCiro
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.FullName
ORDER BY ToplamCiro DESC;

-- 6) Zaman Analizi
SELECT OrderID, OrderDate,
DATEDIFF(DAY, OrderDate, GETDATE()) AS GecenGun
FROM Orders; 

-- İLERİ SEVİYE VERİ TABANI NESNELERİ

-- View (Görünüm) Oluşturma
GO
CREATE VIEW vw_SiparisOzet AS
SELECT
c.FullName AS MusteriAdi,
o.OrderDate AS SiparisTarihi,
p.ProductName AS UrunAdi,
od.Quantity AS Adet
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID;

-- Backup (Yedekleme)
BACKUP DATABASE NovaStoreDB
TO DISK = 'C:\Yedek\NovaStoreDB.bak';