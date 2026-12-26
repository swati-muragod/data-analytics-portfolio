create database adventure_works;
use adventure_works;
show tables ;


-- Creating a master table 
Create table Sales_Master as 
	select * 
	from factinternetsales
union 
	select * 
	from fact_internet_sales_new;
    
select count(*) from Sales_Master;
select * from Sales_Master;

alter table Sales_Master
ADD ProductName VARCHAR(255),
ADD CustomerFullName VARCHAR(255),
ADD Year INT,
ADD MonthNo INT,
ADD MonthFullName VARCHAR(20),
ADD Quarter VARCHAR(5),
ADD YearMonth VARCHAR(20),
ADD WeekdayNo INT,
ADD WeekdayName VARCHAR(20),
ADD FinancialMonth INT,
ADD FinancialQuarter VARCHAR(5),
ADD ProductionCost DECIMAL(18,2),
ADD Profit DECIMAL(18,2);

-- 1.Lookup the productname from the Product sheet to Sales sheet.

SET SQL_SAFE_UPDATES = 0;
SET SQL_SAFE_UPDATES = 1;

update Sales_Master s
join DimProduct p
on s.ProductKey = p.ProductKey
set s.ProductName = p.EnglishProductName
where s.ProductName is null ;

--
CREATE INDEX idx_sales_customer
ON Sales_Master(CustomerKey);

UPDATE Sales_Master s
JOIN DimCustomer c
ON s.CustomerKey = c.CustomerKey
SET s.CustomerFullName =
TRIM(
 CONCAT(
  c.FirstName,' ',
  IFNULL(c.MiddleName,''),' ',
  c.LastName
 )
)
WHERE s.CustomerFullName IS NULL;


-- q3 
----
-- year
----
update Sales_Master
set Year =
YEAR(STR_TO_DATE(OrderDate,'%d-%m-%Y'));

----
-- Month no
----
update Sales_Master
set MonthNo =
MONTH(STR_TO_DATE(OrderDate,'%d-%m-%Y'));

----
-- Month Full Name
----
update Sales_Master
set MonthFullName =
MONTHNAME(STR_TO_DATE(OrderDate,'%d-%m-%Y'));

----
-- Quarter
----
update Sales_Master
set Quarter =
CONCAT('Q',QUARTER(STR_TO_DATE(OrderDate,'%d-%m-%Y')));

----
-- year month
----
update Sales_Master
set YearMonth =
DATE_FORMAT(
STR_TO_DATE(OrderDate,'%d-%m-%Y'),'%Y-%b');

----
-- Weekday number 
----
update Sales_Master
set WeekdayNo =
DAYOFWEEK(STR_TO_DATE(OrderDate,'%d-%m-%Y'));

----
-- weekday name
----
update Sales_Master
set WeekdayName =
DAYNAME(STR_TO_DATE(OrderDate,'%d-%m-%Y'));

----
-- financial quarter 
----
update Sales_Master
set FinancialQuarter =
case
when FinancialMonth BETWEEN 1 AND 3 THEN 'Q1'
when FinancialMonth BETWEEN 4 AND 6 THEN 'Q2'
when FinancialMonth BETWEEN 7 AND 9 THEN 'Q3'
else 'Q4'
end;

----
-- financial month 
----
update Sales_Master
set FinancialMonth =
(case
when month (STR_TO_DATE(OrderDate,'%d-%m-%Y')) >= 4
then month (STR_TO_DATE(OrderDate,'%d-%m-%Y')) - 3
else month(STR_TO_DATE(OrderDate,'%d-%m-%Y')) + 9
end);

-- q4
alter table Sales_Master
add SalesAmount_Calc DECIMAL(18,2);

update Sales_Master
set SalesAmount_Calc = UnitPrice * OrderQuantity;

-- q5
update Sales_Master
set ProductionCost = ProductStandardCost * OrderQuantity;

-- q6 
update Sales_Master
set Profit = SalesAmount_Calc - ProductionCost;


