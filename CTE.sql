--CTE (Common Table Expressions)

--Sorgunuz icinde yasayan gizli sanal tablolardır
-- subquery, ana sorgunuzda sadece bir pozisyon icin yer alan ve sadece bir kez kullanılan bir formül yaratır
--cte, modülerlik sunar...cok daha kücük bilgi parcacıklarıyla sanki gercek bir tabloymus gibi rapor sunup o spesifik raporun tekrar kullanılabilir bir şeiklde (modüler bir halde) karsınıza cıkmasını saglar...



---Standalone CTE => Bagımsız CTE sorgulamaları


-- Her müster icin total satısı bulalım

select
o.CustomerID,
sum(o.Sales) as ToplamSatis
from Sales.Orders as o
group by o.CustomerID;

--CTE ile yazılacak versiyonu

--Bu syntax ile SQL'e bu query'nin bir cte sorgusu olacagını söylüyoruz...Bu şekilde SQL bu özel CTE sorgusunu cache'te daha sonra ana bir sorguda kullanılmak üzere tutacaktır...

with CTEToplamSatis as
( 
select
o.CustomerID,
sum(o.Sales) as ToplamSatis
from Sales.Orders as o
group by o.CustomerID
)

--Main Query
select
c.CustomerID,
c.FirstName,
c.LastName,
cte.ToplamSatis
from Sales.Customers as c
left join CTEToplamSatis as cte on cte.CustomerId = c.CustomerID
where cte.ToplamSatis < 100

--Burada eger CTE kullanmasaydık, aynı sum hesaplamasını birkaz kez tekrarlamak zorunda kalacaktınız..Bu da tekrar eden kod(code duplication) ve bakım zorlugu demek olurdu...
------Join ile 
select
c.CustomerID,
c.FirstName,
c.LastName,
sum(o.Sales) as ToplamSatis
from Sales.Orders as o 
right join Sales.Customers as c on c.CustomerID = o.CustomerID
group by c.CustomerID,c.FirstName,c.LastName
having sum(o.Sales) < 100


/*

CTE ve Gecicilik (Temporary View Felsefesi)

CTE, bir bakıma View gibidir ama sadece o sorgu boyunca yasar

View'larda olusan TEmp Table olusmaz (temp table'ler performans maliyeti yoktur)

Bellek kullanımı en düsük yapılarınızdan bir tanesidir

Dolayısıyla performans acısından View yerine hafif bir alternatif gibidir...


*/
