----Window Frame

----Frame clause satırlarla ilgili windowed function icerisine aggregate talimatları vermenizi saglar...Olusturulmus bir panel icin bir spesifik sub panel olusturur


--specifik subset of data

/*
Anahtar sözcük anlamları

Unbounded preceding Pencerenin en basına kadar git 

n predecing  n satır geriye kadar git

current row sadece mevcut satır
n following n satır sonrasına kadar git
unbounded following pencerenin sonuna kadar git

Window Function icerisindeki over clause'iniz icerisinde order by varsa varsayılan olarak otomatik Frame kullanmıs olursunuz...

--Window Frame Order by olmadan kullanılamaz...



*/




select
o.OrderId,
o.ProductID,
o.OrderStatus
from Sales.Orders as o


select
o.ProductID,
o.OrderDate,
count(*) over (partition by o.ProductId  rows unbounded preceding )
from Sales.Orders as o





select
o.ProductID,
o.OrderDate,
o.OrderStatus,
o.sales,
count(*) over (partition by o.ProductID order by Orderdate rows between current row and 2 following) as TotalSales
from Sales.Orders as o


--

select
o.OrderID,
o.OrderDate,
o.OrderStatus,
o.Sales,
Sum(o.Sales) over (partition by OrderStatus order by o.OrderDate rows between 2 preceding and current row)
from Sales.Orders as o

--es anlamlısı (Bu kısa yol sadece preceding keyword'u icin gecerlidir)
select
o.OrderID,
o.OrderDate,
o.OrderStatus,
o.Sales,
Sum(o.Sales) over (partition by OrderStatus order by o.OrderDate rows  2 preceding)
from Sales.Orders as o

--count ile 
select
o.OrderID,
o.OrderDate,
o.OrderStatus,
o.Sales,
count(*) over (partition by OrderStatus order by o.OrderDate rows between 2 preceding and current row)
from Sales.Orders as o






--default frame --hidden frame --order by her zaman frame kullanır ve eger siz bir frame keyword'u belirtmezseniz unbounded preceding yapar

select
o.OrderID,
o.OrderDate,
o.OrderStatus,
o.Sales,
sum(o.Sales) over (partition by o.OrderStatus order by orderdate)
from Sales.Orders as o


select
o.OrderID,
o.OrderDate,
o.OrderStatus,
o.Sales,
sum(o.Sales) over (partition by o.OrderStatus order by OrderDate  rows between current row and 3 following) as "Satıs Toplamı"
from Sales.Orders as o


--Karakterler, Sınıf, Sehirleri, Zindanları, Mesleklerini , Irkları

--1 Sınıf            n  Karakter
-- 1 Karakter         1 Sınıf

--1 Irk              n Karakter
--1 Karakter           1 Irk

--1 Sehir              n Zindan
--1 Zindan               1 Sehir

--1 Karakter              n Meslek
--1 Meslek               n Karakter

--1 Irk                   1 Sehir
--1 Sehir                n Irk


















