-----UDF(User Defined Functions) -- Kullanıcı Tanımlı Fonksiyonlar

--Bir fonksiyon olusturdugunuz T-SQL'de bu fonksiyon kesinlikle geriye deger döndürmek zorundadır...

--Fonksiyon isimleri standart olarak emir kiplerinde yazılmalıdır

--Syntax

--DDL ile function olusturma ifadesinde dikkat etmeniz ve karıstırmamanız gereken bir keyword dizisi vardır (returns,return)..T-SQL'de bir fonksiyon yarattıgınızda returns keyword'u ile öncelikle dönecek degerin tipini belirtmek zorundasınız...return ile de ne deger döndürecegini belirtmek zorundasınız...

--Fonksiyonlar T-SQL'de ikiye ayrılırlar...Scalar deger döndüren fonksiyonlar ve tablo döndüren fonksiyonlar(scalar valued functions,table valued functions)

/*
1 => Scalar valued Functions (ilkel tip (tek deger ile ifade edilebilen tipler) döndüren fonksiyonlardır) (nvarchar,money,char,datetime etc.)

2 => Table Valued Functions (Tablo döndüren fonksiyonlar, tablo burada select ile raporlanarak döndürülür)


Parametre : Parametre bir fonksiyon cagrıldıgı zaman calısması icin gerekli bir bilgi alacak mı

Scalar Valued Functions 

create function <ad> (varsa parametre)
returns nvarchar(30) => "Fonksiyonun döndürecegi degerin tipini belirtiyorsunuz"
as
begin
<islemler>

return <deger> => "Fonksiyonun döndürecegi deger"
end


Fonksiyonlar bir batch icerisinde sadece kendileri bulunsun isterler...


*/

create function fncSelamla()
returns nvarchar(15)
as 
 begin
   return 'Hello World'
 end


 select dbo.fncSelamla() as Mesaj

 --parametreli fonksiyonlar

 --sql'de degişkenler ve parametreler @ sembolü ile tanımlanmak zorundadır...Degişken tanımlama syntax'i  # declare  @bissiler <tip> # olarak ifade edilmek zorundadır...Sonra set ve select ile atama yapabilirsiniz...

 create function fncIsimSoyisimBirlestir(@firstName nvarchar(50),@lastName nvarchar(50))
 returns nvarchar(105)
 as
  begin
   declare @fullName nvarchar(105)   -- degişken bu sekilde olusturulur
   set @fullName = @firstName+' '+@lastName  -- degişkenin bu sekilde ataması yapılır
   return @fullName
   end

   select dbo.fncIsimSoyisimBirlestir(e.FirstName,e.LastName) as "Ad soyad"
   from Employees as e

   --kdv hesaplayan bir fonksiyon yazıp sonra bu fonksiyonu Products tablosu üzerinden ürünlerin kdvli fiyatlarını hesaplayıp raporlamak icin kullanabiliriz

   create function fncKdvHesapla(@fiyat money)
   returns money
   as 
    begin 
	  return @fiyat * 1.18
	end

	select
	p.UnitPrice as "Kdvsiz Fiyat",
	dbo.fncKdvHesapla(p.UnitPrice) as "Kdvli Fiyat"
	from Products as p

	--Employee

	--Girilen isim,soyisim ve sirket adı ile bir email adresi olusturan bir fonksiyon

	--nancydavolio@northwind.com

	create function fncEmailOlustur(@isim nvarchar(10),@soyisim nvarchar(10))
	returns nvarchar(30)
	begin 
	 return lower(@isim+'.'+@soyisim+'@northwind.com')
	end

	select
	e.FirstName,
	e.LastName,
	dbo.fncEmailOlustur(e.FirstName,e.LastName) as Email
	from Employees as e

	--update (DML bransı)

	--Employees tablosuna Email sütunu ekleyebilirler(null gecilebilir)
	alter table Employees
	add Email nvarchar(50)

    
	update Employees set Email = dbo.fncEmailOlustur(FirstName,LastName)
	--where EmployeeID = 1 update ve delete komutları kesinlikle cok hassas kullanılmalıdır...Eger özel bir filtre koymazsanız tüm veriler ya degişir ya da güncellenir...

	select
	e.EmployeeID,
	e.FirstName,
	e.LastName,
	e.Email
	from Employees as e

	--delete(DML bransı)
	delete Employees where EmployeeID = 1153


	--Ürün indirimi Hesaplayan fonksiyon

	create function fncIndirimliFiyatBelirle(@fiyat money,@indirimOrani money)
	returns money
	as
	 begin
	   return @fiyat -(@fiyat*@indirimOrani/100)
	 end


	 select
	 p.ProductName,
	 p.UnitPrice as EskiFiyat,
	 dbo.fncIndirimliFiyatBelirle(p.UnitPrice,15) as IndirimliFiyat
	 from Products as p


	 select
	 p.ProductName,
	 p.UnitPrice,
	 od.Discount,
	 dbo.fncIndirimliFiyatBelirle(p.UnitPrice,od.Discount*100) as IndirimliFiyat
	 from Products as p  
	 join [Order Details] as od on od.ProductID = p.ProductID


	--Kargo Teslim Tarihini hesaplayan Fonksiyon
	create function fncTeslimTarihiBelirle(@siparisTarihi datetime,@gun int)
	returns datetime
	as
	 begin 
	   return dateadd(day,@gun,@siparisTarihi) --tarih ekleme fonksiyonu, ilk verdiginiz argüman day olursa gün eklenecegini bildirir,sonraki argümanlar hangi parcayı hangi tarihe ekleyecegini bildirir
	 end


	 select
	 o.OrderID,
	 o.OrderDate as "Siparis Tarihi",
	 dbo.fncTeslimTarihiBelirle(o.OrderDate,10) as TahminiTeslim
	 from Orders as o

	 --Adres formatlayan fonksiyon => ülke ve sehri bir arada getiren (arasına virgül konarak getiren) bir fonksiyon yaratınız ve customers tablosunda kullanınız...

	 create function fncTamAdresOlustur(@sehir nvarchar(40),@ulke nvarchar(40))
	 returns nvarchar(100)
	 as
	  begin
	     return concat(@sehir,', ',@ulke)
	  end

	  select
	  c.CustomerID,
	  c.ContactName,
	  dbo.fncTamAdresOlustur(c.City,c.Country) as "Tam Adres"
	  from Customers as c

------Table Valued Functions(Tablo Döndüren Fonksiyonlar)

--syntax'i

--Scalar fonksiyonlar gibi dısarıdan parametre alabilirler
--Begin end kullanılmaz
--Bu fonksiyonları cagırırken sema ismi kullanmaya gerek yoktur(dbo) ama yazsanız da sorun cıkarmaz
--returns kısmında table yazılır

--Products tablosunu döndüren bir fonksiyon

create function ProductsTablosuGetir()
returns table
return select * from Products

select
*
from Products as p

create function ProductAyrintiliGetir()
returns table
return 
select
p.ProductName,
p.UnitPrice,
c.CategoryName
from Products as p 
join Categories as c on c.CategoryID = p.CategoryID


select
*
from ProductAyrintiliGetir()

--CategoryId'sine göre ürünlerin tablosunu döndüren fonksiyon yaratın

create function KategoriyeGoreUrunleriGetir(@catId int)
returns table
return
select
p.ProductName,
p.UnitPrice,
p.CategoryID
from Products as p
where p.CategoryID = @catId

select
*
from KategoriyeGoreUrunleriGetir(6)


--Verilen kategori ismine göre ürünlerin tablosunu döndüren bir fonksiyon yaratın

create function KategoriIsmineGoreUrunleriGetir(@catName nvarchar(20))
returns table 
return
select
p.ProductName,
p.UnitPrice
from Products as p 
join Categories as c on c.CategoryID = p.CategoryID
where c.CategoryName = @catName


select 
*
from KategoriIsmineGoreUrunleriGetir('Condiments')

--Calisanlar tablosunu verilen EmployeeId'ye göre döndüren bir fonksiyon yazınız

create function EmployeeIdyeGoreSonucGetir(@empId int)
returns table
return 
select
e.EmployeeID,
e.FirstName,
e.LastName
from Employees as e 
where e.EmployeeID = @empId

select
*
from EmployeeIdyeGoreSonucGetir(6)