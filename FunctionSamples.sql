--Table Valued Functions


--Yazdıgımız bir ülkedeki Müsterileri tablo olarak döndüren bir Fonksiyon...CustomerId,CompanyName,City ve Country 

create function fncUlkeyeGoreMusteriler(@ulke nvarchar(40))
returns table
as
return 
(
 select
	c.CustomerID,
	c.CompanyName,
	c.City,
	c.Country
 from Customers as c 
 where c.Country = @ulke
)


select 
  *
 from fncUlkeyeGoreMusteriler('Germany')

 --Belirli bir Kategori ismindeki ürünleri döndüren bir fonksiyon tanımlayınız

 create function KategoriIsmineGoreUrunleriGetir(@kategoriIsmi nvarchar(50))
 returns table
 as 
 return
 (
  select 
    p.ProductName,
	c.CategoryName
    from Products as p 
	join Categories as c on c.CategoryID = p.CategoryID
	where c.CategoryName = @kategoriIsmi
 )


 select
 *
 from KategoriIsmineGoreUrunleriGetir('Beverages')

 --Belirli bir fiyat aralıgındaki ürünleri tablo olarak döndüren bir fonksiyon tasarlayınız(aralık dahil alınsın)

 create function fncFiyatAraliginaGoreGetir(@min money,@max money)
 returns table
 as 
  return 
 (  
   select
    p.ProductName,
	p.UnitPrice
	from Products as p 
	where p.UnitPrice between @min and @max
 )

 select * from fncFiyatAraliginaGoreGetir(10,50)


 --------------Genel örnekler
 ---Müsterinin sipariş sayısını döndüren fonksiyonu (Fonksiyona müsteri id girilecek ve fonksiyon bana siparis sayısını döndürecek)

 create function fncMusteriSiparisSayisi(@musteriId nchar(10))
 returns int
 as 
   begin

   return (select count(*) from Orders as o  where o.CustomerID = @musteriId)

   end
   
   select
   c.CustomerID,
   c.CompanyName,
   dbo.fncMusteriSiparisSayisi(c.CustomerID) as "Vermiş oldugu Siparis Sayısı"
   from Customers as c


--Ürünün stok durumunu acıklamalı bir şekilde döndüren bir fonksiyon

alter function fncStokDurumu(@stok int)
returns nvarchar(30)
as
 begin
   return case 
      when @stok = 0 then 'Tükendi'
	  when @stok < 10 then 'Az kaldı'
	  when @stok >=10 then 'Stokta var'
	  else 'Acil tedarik'
   end
 end

 select
 p.ProductName,
 p.UnitsInStock,
 dbo.fncStokDurumu(p.UnitsInStock) as Durum
 from Products as p
 order by 2 desc

 --Kâr hesaplayan fonksiyon (Liste fiyat-alıs fiyat)

 --Northwind'de UnitPrice düz satıs fiyatıdır, Products tablosunda standart bir belirtec veya maliyet tablosu yoktur...Varsayalım ki %70 maliyet olsun 

 --Kâr hesaplayan fonksiyonunuz

 
create function fncKarTutari(@fiyat money)
 returns money
 as

 begin 
    declare @maliyet money = @fiyat * 0.7 --tahmini maliyet
	return @fiyat - @maliyet
 end

 --Kullanımı : 
 select
  p.productName,
  p.UnitPrice,
  dbo.fncKarTutari(p.UnitPrice) as Kâr
 from Products as p

 --Table
 --Satısta en cok kazandıran ürünleri döndüren fonksiyon

 --En cok ciro yapmıs olan ürünleri döndürecek

 create function fncEnCokSatisYapanUrunler(@minSatis money)
 returns table
 as
 return  
  (
    select
	p.ProductID,
	p.ProductName,
	sum(od.Quantity * od.UnitPrice * (1-od.Discount)) as ToplamSatis
	from [Order Details] as od
	join Products as p on p.ProductID = od.ProductID
	group by p.ProductID,p.ProductName
	having sum(od.Quantity * od.UnitPrice * (1-od.Discount)) >= @minSatis
  )
 
 --kullanımı : 
 select  fnc.ProductName,fnc.ToplamSatis from fncEnCokSatisYapanUrunler(2000) as fnc order by 2 desc

 --Stokta olup hic satılmamıs ürünleri döndüren fonksiyon

 ---





 select
 count(od.ProductID)
 from [Order Details] as od
 where od.ProductID = 5


 create function fncSatisiOlmayanurunler()
 returns table
 as
 return (
 select
  p.ProductID,
  p.ProductName,
  p.UnitsInStock
 from Products as p
 where p.ProductID not in(select distinct ProductId from [Order Details]) and p.UnitsInStock is not null and p.UnitsInStock >0
 )


 --Kullanımı : 
 select * from dbo.fncSatisiOlmayanurunler()


 ---Belirli bir yılın toplam satıs tutarını döndüren scalar fonksiyon

 create function fncYillikSatisToplami(@yil int)
 returns money
 as 
  begin 
  return
  (
  select sum(od.Quantity * od.UnitPrice * (1-od.Discount)) 
  from [Order Details] as od  
  join Orders as  o on o.OrderID = od.OrderID
  where year(o.OrderDate) = @yil
  )
 end

 --Kullanımı : 
 select dbo.fncYillikSatisToplami(1997) as SatisToplami

 select
 o.OrderDate 
 from Orders as o
 order by 1 desc





--Belirlit bir ay ve yıl icin toplam satıs tutarını hesaplayan fonksiyon 

--year(o.OrderDate) month(o.OrderDate)

create function fncAylikSatisToplami(@yil int,@ay int)
returns money
as
 begin
 return
 (
 select
 sum(od.Quantity * od.UnitPrice*(1-od.Discount)) as SatisTutari
 from [Order Details] as od 
 join Orders as o on o.OrderID = od.OrderID
 where year(o.OrderDate) = @yil 
 and month(o.OrderDate) = @ay
 )

 end

 --Kullanımı:
 select dbo.fncAylikSatisToplami(1997,3) as Mart1997Satisi

--Belirli bir yılın her ayına ait satıs toplamını detaylı döndüren fonksiyon


create function fncAylikSatisRaporu(@yil int)
returns table
as 
 return 
 (

   select
   month(o.OrderDate) as Ay,
   sum(od.Quantity * od.UnitPrice * (1-od.Discount) ) as ToplamSatis
   from Orders as o 
   join [Order Details] as od on od.OrderID = o.OrderID
   where year(o.OrderDate) = @yil
   group by month(o.OrderDate)
    
 )

 --Kullanımı

 select * from dbo.fncAylikSatisRaporu(1998) order by Ay