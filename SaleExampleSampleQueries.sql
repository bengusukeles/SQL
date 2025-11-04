--Customers(Musteriler) , Products(Urunler), Orders(Siparis)

--Veritabanını olustur
create database SaleExampleDb
go
use SaleExampleDb

--Customers tablosu

create table Customers
(
   CustomerId int primary key identity(1,1),
   FirstName nvarchar(50) not null,
   LastName nvarchar(50) not null,
   Country nvarchar(50)
)

--Products Tablosu
create table Products
(
  ProductId int primary key identity(1,1),
  ProductName nvarchar(50) not null,
  UnitPrice money
)

--Orders Tablosu

create table Orders
(
  OrderId int primary key identity(1,1),
  CustomerId int foreign key references Customers(CustomerId),
  ProductId int foreign key references Products(ProductId),
  Quantity int,
  OrderDate date
)

--veri ekleme
insert into Customers(FirstName,LastName,Country) Values
('Ahmet','Yılmaz','Türkiye'),
('İrem','Danyıldız','Türkiye'),
('Mehmet','Demir','Türkiye'),
('Kübra','Aslan','Türkiye'),
('Ömer Faruk','Üçer','Türkiye'),
('George','Washington','Amerika'),
('Winston','Churchill','İngiltere'),
('Ivan','Petrov','Rusya'),
('Nathan','Drake','Amerika'),
('Jackie','Chan','Çin');

insert into Products(ProductName,UnitPrice) values
('Laptop',1200),
('Mouse',25),
('Klavye',45),
('Monitor',300),
('Telefon',900);

insert into Orders(CustomerId,ProductId,Quantity,OrderDate) values
(1,1,2,'2024-05-01'),
(1,2,5,'2024-05-01'),
(2,3,3,'2024-05-03'),
(2,1,1,'2024-06-10'),
(3,5,2,'2024-06-11'),
(3,4,1,'2024-07-12'),
(4,1,1,'2024-07-15'),
(4,2,2,'2024-08-01'),
(5,5,3,'2024-08-02'),
(5,4,2,'2024-09-01')

-----siparislerin iclerinde hangi müsteri hangi üründen kac adet(quantity) almıs müsteri isim soyisim ve ürün ismiyle  sipariş tarihi ürün fiyatıyla gösteriniz...

select
  o.OrderId,
  c.FirstName,
  c.LastName,
  p.ProductName,
  o.Quantity,
  p.UnitPrice,
  o.OrderDate
from Orders as o
join Customers as c on c.CustomerId = o.CustomerId
join Products as p on p.ProductId = o.ProductId


--MÜsteri bazında toplam satıs tutarını bulunuz

select
c.FirstName,
c.LastName,
sum(o.Quantity * p.UnitPrice) as TotalSales
from Orders as o
join Customers as c on c.CustomerId = o.CustomerId
join Products as p on o.ProductId = p.ProductId
group by c.FirstName,c.LastName
order by 3 desc


--ülke bazında ortalama satıs

select
c.Country,
avg(o.Quantity * p.UnitPrice) as OrtalamaSatis
from Orders as o
join Customers as c on c.CustomerId = o.CustomerId
join Products as p on p.ProductId = o.ProductId
group by c.Country

--Her müsterinin kac sipariş verdigini raporlar mısınız...

select
c.FirstName,
c.LastName,
count(*)
from Customers as c
join Orders as o on o.CustomerId = c.CustomerId
group by c.FirstName,c.LastName

--Ürün fiyatı ortalama ürün fiyatı üzerindeki ürünleri listeleyiniz...

select
p.ProductName,
p.unitPrice
from Products as p
where p.UnitPrice > (select avg(p.UnitPrice) from Products as p)

----Satıs toplamı genel ortalamadan yüksek olan müsterileri gösteriniz

select
c.FirstName,
c.LastName,
sum(o.Quantity * p.UnitPrice ) as Ciro
from Orders as o
join Customers as c on c.CustomerId = o.CustomerId
join Products as p on p.ProductId = o.ProductId
group by c.FirstName,c.LastName
having sum(o.Quantity * p.UnitPrice )  > 
(
 select 
 avg(o2.Quantity* p2.UnitPrice)
 from Orders as o2 
 join Products as p2  on p2.ProductId = o2.ProductId
)
