-- 07_spedizioni.sql
-- Tempi di spedizione, ritardi e costo del trasporto per corriere.
-- Un ordine è "in ritardo" se ShippedDate > RequiredDate.
-- Gli ordini non ancora spediti (ShippedDate NULL) sono esclusi dalle medie
-- e contati a parte nella seconda query.

-- Tempi di spedizione e ritardi per corriere
SELECT
    s.CompanyName AS Corriere,
    COUNT(*) AS Ordini_spediti,
    CAST(AVG(CAST(DATEDIFF(DAY, o.OrderDate, o.ShippedDate) AS DECIMAL(10,2))) AS DECIMAL(10,2)) AS Giorni_medi,
    SUM(CASE WHEN o.ShippedDate > o.RequiredDate THEN 1 ELSE 0 END) AS Ordini_in_ritardo,
    CAST(100.0 * SUM(CASE WHEN o.ShippedDate > o.RequiredDate THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS Perc_ritardo,
    CAST(AVG(o.Freight) AS DECIMAL(10,2)) AS Trasporto_medio
FROM Orders AS o
JOIN Shippers AS s ON s.ShipperID = o.ShipVia
WHERE o.ShippedDate IS NOT NULL
GROUP BY s.CompanyName
ORDER BY Perc_ritardo DESC;

-- Ordini non ancora spediti
SELECT COUNT(*) AS Ordini_non_spediti
FROM Orders
WHERE ShippedDate IS NULL;
