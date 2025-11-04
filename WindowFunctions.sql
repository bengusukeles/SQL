--Group  by ile yaptıgımız aggregate fonksiyonlarında verilerin ayrıntılı durumunu kaybederiz ve sadece aggregate fonksiyonunun hesapladıgı sonuçları görürüz...Yani kısacası group by graniluler olarak sadece aggregate fonksiyonunun operasyonuna bakar...



select
c.CategoryName,
count(*) as "Ürün Sayısı"
from Products as p
join  Categories as c on c.categoryId = p.categoryId
group by c.CategoryName

select
p.ProductName,
p.UnitPrice,
c.CategoryName
from Products as p
join Categories as c on c.CategoryID = p.CategoryID

--Satıslarda ProductID'lere göre o üründen toplam kac adet satmıs oldugumuzu raporlayınız...
select
od.ProductID,
sum(od.Quantity) as "Ürün adedi"
from [Order Details] as od
group by od.ProductID

--Group By clause'i ile birlikte ayrıntılı veri istemek amacladıgınız aggregation hesaplamanızı yok eder...

select
p.ProductName,
p.CategoryID,
count(*) as "Ürün sayısı"
from Products as p  
group by p.CategoryID,p.ProductName




-----Window Functions

--With Group By 

--Group By clause'i ile birlikte ayrıntılı veri istemek amacladıgınız aggregation hesaplamanızı yok eder...
select
p.ProductName,
p.CategoryID,
count(*) as "Ürün sayısı"
from Products as p  
group by p.CategoryID,p.ProductName

--With Window Function
--over , Window Function kullandıgınız belirten bir ifadedir

--Kategorilerie göre ürün sayılarımızı raporlayın ve bu raporun icerisinde o kategoride olan ürünlerin isim ,fiyat ve kategoriId'leri de gelsin,Kategori isimleri de gelsin...Kategorisi olmayan ürünler de gelsin

--Eger join sorgusu ile Categories tablosunu da formüle katarsanız Kategorisi olmayanların gelmedigini göreceksiniz...

select
p.ProductName,
p.UnitPrice,
p.CategoryID,
c.CategoryName,
count(*) over(partition by p.CategoryId)
from Products as p
left join Categories as c on c.CategoryID = p.CategoryID


--Satıslarda ProductID'lere göre o üründen toplam kac adet satmıs oldugumuzu raporlayınız...ÜrünId'si ve OrderId'si de bu raporda ayrıntılı bir şekilde gözüksün...Hatta o Orderlarda quantity de gözüksün...
select
od.ProductID,
od.OrderID,
od.Quantity,
sum(od.Quantity) over(partition by od.ProductId) as "Ürün adedi"
from [Order Details] as od


---Window Function her satırın ayrıntısını koruyarak raporu cıkarır...


--partition clause,order clause

--partition clause bos bırakılabilir ama bilmelisiniz ki öyle bir durumda artık ilgili aggregate sonucu sizin sütunlarınıza göre dagıtılmayacaktır...

select
p.ProductName,
p.UnitPrice,
p.CategoryID,
c.CategoryName,
count(*) over()
from Products as p
left join Categories as c on c.CategoryID = p.CategoryID


--Her ürünün miktarına göre yapılmıs olan satısları bulunuz ve ProductId'si, Quantity'sini ve OrderId'sini de raporlayınız...
select
od.ProductID,
od.OrderID,
od.Quantity,
sum(od.Quantity) over (partition by od.productId) as TotalPerProduct
from [Order Details] as od

--Calısanlarımızı ise giriş tarihlerine göre(Hire date'e göre) en erken işe girenden itibaren sıralamaya sokunuz...İsim ve soyisimlerini ve ünvanlarını getiriniz..İşe alım tarihlerini de getiriniz...

select
e.FirstName,
e.LastName,
e.Title,
e.HireDate,
rank() over (order by e.HireDate) as Sıra
from Employees as e
where e.HireDate is not null

--Her bir OrderId icin yapılmıs olan toplam satıs miktarını bulunuz..OrderId,Quantity'sini gösteriniz...

select
od.OrderID,
od.ProductID,
od.Quantity,
sum(od.Quantity) over(partition by od.OrderId) as TotalPerOrder
from [Order Details] as od

--Her bir ProductId'nin kendi icindeki satıs adedi sıralamasını satır sırasına göre bulun...ProductId,OrderId ve Quantity gelsin...En yüksek satıslar ilk sırada gelsin
select
od.ProductID,
od.OrderID,
od.Quantity,
row_number() over(order by od.Quantity desc) as QuantityRank
from [Order Details] as od


select
od.ProductID,
od.OrderID,
od.Quantity,
rank() over(order by od.Quantity desc) as QuantityRank
from [Order Details] as od


--Her bir ProductId icin Quantity ortalamasını bulup Product ve Quantity Detayı ile gösteriniz

select
od.ProductID,
od.OrderID,
od.Quantity,
avg(od.Quantity) over (partition by od.ProductId) as "Her ürün icin Ortalama Satıs"
from [Order Details] as od


select
count(*)
from Products as p


select
od.Quantity,
count(*) as "Satis Sayisi"
from [Order Details] as od
group by od.Quantity


select
*
from [Order Details] as od
where od.Quantity = 9


----Order Details tablosundaki toplam quantity'i verilerin OrderId, ProductId ve Quantity'lerini koruyarak gösterir misiniz...
select
od.OrderID,
od.ProductID,
od.Quantity,
sum(od.Quantity) over() as "Total Quantity"
from [Order Details] as od

--ProductId ve OrderId birlikte partition yaptıgımızda dikkat ediniz...Eger özgün keylerden bunu yapıyorsanız bunun artık normal ayrıntılı bir select sorgusundan farkı kalmaz...

select
od.OrderID,
od.ProductID,
od.Quantity,
sum(od.Quantity) over(partition by od.ProductID,od.OrderId) as "Total Quantity"
from [Order Details] as od


select
od.OrderID,
od.ProductID,
od.Quantity
from [Order Details] as od


select
sum(od.Quantity)
from [Order Details] as od
