--multiple dimension in partition by

select
o.ProductID,
o.orderStatus,
o.Quantity,
o.OrderId,
sum(o.Quantity) over (partition by o.ProductId,o.OrderStatus) as "Satılan ürün sayısı"
from Sales.Orders as o

--- Rank fonksiyonu kendisini order by'a göre sekillendirip order by'in tarzına göre bir sıralama sayısı cıkaran fonksiyondur...Mesela order by fonksiyonu artan sıradaysa en kücük sayı rank'te 1.sıradan baslayacaktır...

--Order clause
select
o.OrderID,
o.OrderDate,
o.Sales, 
rank() over(order by o.Sales desc) as RankSales
from Sales.Orders as o


--row_number() kendisini order by'a göre sekillendirir ama satır sırasına göre sıralar
select
o.OrderID,
o.OrderDate,
o.Sales, 
row_number() over(order by o.Sales desc) as RankSales
from Sales.Orders as o
