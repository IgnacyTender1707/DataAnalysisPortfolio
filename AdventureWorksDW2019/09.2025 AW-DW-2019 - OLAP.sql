USE AdventureWorksDW2019; --selecting the correct database


SELECT *
FROM DimAccount

SELECT *
FROM DimCurrency

UPDATE DimCustomer
SET Title = CASE
	WHEN Gender = 'M' THEN 'Mr.'
	WHEN Gender = 'F' AND MaritalStatus = 'S' THEN 'Ms.'
	WHEN Gender = 'F' AND MaritalStatus	= 'M' THEN 'Mrs.'
	ELSE null
END; -- setting correct titles for e-mailing purposes

UPDATE DimCustomer
SET NumberChildrenAtHome = CASE
	WHEN TotalChildren < NumberChildrenAtHome THEN TotalChildren
	ELSE NumberChildrenAtHome -- This solves logical error where customers had more children at home than in total. It was assumed that in this case has all of their children at home.
END;

UPDATE DimCustomer
SET Phone = CASE
				WHEN Phone LIKE '1 (11) %'
					THEN STUFF(Phone, 1, 7, '')
				ELSE Phone
			END;

UPDATE DimCustomer
SET Phone = REPLACE(Phone, ' ', '-');

SELECT *
FROM DimCustomer

SELECT DateKey, FullDateAlternateKey AS Date, DayNumberOfWeek, EnglishDayNameOfWeek, DayNumberOfMonth, DayNumberOfYear, WeekNumberOfYear, EnglishMonthName, MonthNumberOfYear, CalendarQuarter, CalendarYear
FROM DimDate

SELECT *
FROM dbo.DimDepartmentGroup

UPDATE DimEmployee
SET ParentEmployeeNationalIDAlternateKey = EmployeeNationalIDAlternateKey
SELECT em.EmployeeKey, em.EmployeeNationalIDAlternateKey AS EmID, em.ParentEmployeeKey, pa.EmployeeNationalIDAlternateKey AS PaID
FROM DimEmployee AS em
LEFT JOIN DimEmployee AS pa
	ON em.ParentEmployeeKey = pa.EmployeeKey
ORDER BY em.EmployeeKey -- This table seems to show employee-manager relationships, however the ParentEmployeeNationalIDAlternateKey does not work properly (shows 'NULL' in every row). This has been fixed using JOIN.

UPDATE DimEmployee
SET Status = CASE
	WHEN StartDate IS NOT NULL AND EndDate IS NOT NULL THEN 'Alumni'
	WHEN StartDate IS NOT NULL AND EndDate IS NULL THEN 'Staff'
	WHEN StartDate > GETDATE() THEN 'New joiner' -- Signalizes the need for onboarding
	ELSE 'Error'
END;

SELECT *
FROM DimEmployee
WHERE EmailAddress NOT LIKE '%@%' -- Checking for incorrect emails.

SELECT *
FROM DimGeography

SELECT *
FROM DimOrganization

SELECT *
FROM DimProduct
WHERE StandardCost IS NOT NULL -- Selecting products with assigned prices. Checked with FactInternetSales and FactResellerSales and those products haven't been sold.

SELECT dpc.ProductCategoryKey, EnglishProductCategoryName, ProductSubcategoryKey, EnglishProductSubcategoryName
FROM DimProductCategory dpc
FULL JOIN DimProductSubcategory dps on dpc.ProductCategoryKey = dps.ProductCategoryKey -- Merged two table into one

SELECT PromotionKey, PromotionAlternateKey, EnglishPromotionName, DiscountPct, EnglishPromotionType, EnglishPromotionCategory, StartDate, EndDate, MinQty, MaxQty
FROM DimPromotion

SELECT ResellerKey, GeographyKey, ResellerAlternateKey, Phone, BusinessType, ResellerName, NumberEmployees, OrderFrequency, OrderMonth, FirstOrderYear, LastOrderYear, ProductLine, AnnualSales, BankName, AnnualRevenue, YearOpened
FROM DimReseller

SELECT *
FROM DimSalesReason

SELECT SalesTerritoryKey, SalesTerritoryAlternateKey, SalesTerritoryRegion, SalesTerritoryCountry, SalesTerritoryGroup
FROM DimSalesTerritory

SELECT *
FROM FactCurrencyRate

SELECT *
FROM FactFinance

SELECT ProductKey, CustomerKey, PromotionKey, CurrencyKey, SalesTerritoryKey, SalesOrderNumber, SalesOrderLineNumber, RevisionNumber, OrderQuantity, UnitPrice, ExtendedAmount, UnitPriceDiscountPct, DiscountAmount, ProductStandardCost, TotalProductCost, SalesAmount, TaxAmt, Freight, CONVERT(varchar, OrderDate, 103) AS OrderDate, CONVERT(varchar, DueDate, 103) AS DueDate, CONVERT(varchar, ShipDate, 103) AS ShipDate
FROM FactInternetSales

SELECT *
FROM FactInternetSalesReason

SELECT ProductKey, DateKey, CONVERT(varchar, MovementDate, 103) AS MovementDate, UnitCost, UnitsIn, UnitsOut, UnitsBalance
FROM FactProductInventory

SELECT ProductKey, ResellerKey, EmployeeKey, PromotionKey, CurrencyKey, SalesTerritoryKey, SalesOrderNumber, SalesOrderLineNumber, RevisionNumber, OrderQuantity, UnitPrice, ExtendedAmount, UnitPriceDiscountPct, DiscountAmount, ProductStandardCost, TotalProductCost, SalesAmount, TaxAmt, Freight, CONVERT(varchar, OrderDate, 103) AS OrderDate, CONVERT(varchar, DueDate, 103) AS DueDate, CONVERT(varchar, ShipDate, 103) AS ShipDate
FROM FactResellerSales

SELECT SalesQuotaKey, EmployeeKey, CalendarQuarter, CalendarYear, SalesAmountQuota, CONVERT(varchar, Date, 103)
FROM FactSalesQuota