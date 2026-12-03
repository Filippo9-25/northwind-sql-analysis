/* =====================================================================
   00 - VISTA DI BASE DELLE VENDITE
   ---------------------------------------------------------------------
   Obiettivo: creare una vista con una riga per ogni riga d'ordine,
   già unita a cliente, prodotto e categoria, e con il fatturato
   calcolato. Tutte le analisi successive partono da qui, così la
   formula del fatturato è scritta una volta sola.

   Fatturato di riga = PrezzoUnitario * Quantità * (1 - Sconto)
   ===================================================================== */

-- Prima di eseguire, seleziona il tuo database Northwind nel menu a tendina di SSMS
-- (oppure togli il commento alla riga sotto e scrivi il nome giusto)
-- USE Northwind;
-- GO

CREATE OR ALTER VIEW dbo.vw_Vendite
AS
SELECT
    o.OrderID                                   AS IdOrdine,
    o.OrderDate                                 AS DataOrdine,
    YEAR(o.OrderDate)                           AS Anno,
    MONTH(o.OrderDate)                          AS Mese,
    DATEFROMPARTS(YEAR(o.OrderDate), MONTH(o.OrderDate), 1) AS InizioMese,
    c.CustomerID                                AS IdCliente,
    c.CompanyName                               AS Cliente,
    c.Country                                   AS Paese,
    p.ProductID                                 AS IdProdotto,
    p.ProductName                               AS Prodotto,
    cat.CategoryName                            AS Categoria,
    od.Quantity                                 AS Quantita,
    od.UnitPrice                                AS PrezzoUnitario,
    od.Discount                                 AS Sconto,
    CAST(od.UnitPrice * od.Quantity * (1 - od.Discount) AS DECIMAL(12, 2)) AS Fatturato
FROM dbo.Orders            AS o
JOIN dbo.[Order Details]   AS od  ON od.OrderID   = o.OrderID
JOIN dbo.Customers         AS c   ON c.CustomerID = o.CustomerID
JOIN dbo.Products          AS p   ON p.ProductID  = od.ProductID
JOIN dbo.Categories        AS cat ON cat.CategoryID = p.CategoryID;
GO

-- Controllo veloce: le prime righe della vista
SELECT TOP (10) * FROM dbo.vw_Vendite ORDER BY DataOrdine;
