/* =====================================================================
   01 - KPI GENERALI
   ---------------------------------------------------------------------
   Domanda: quanto fattura l'azienda, con quanti ordini e clienti,
   e qual è il valore medio di un ordine? Come cambia anno per anno?

   Nota: nel database il primo e l'ultimo anno sono parziali (gli
   ordini non coprono tutti i 12 mesi). La query 0 qui sotto mostra
   il periodo esatto coperto dai dati.
   ===================================================================== */

-- Prima di eseguire, seleziona il tuo database Northwind nel menu a tendina di SSMS
-- (oppure togli il commento alla riga sotto e scrivi il nome giusto)
-- USE Northwind;
-- GO

-- 0) Periodo coperto dai dati
SELECT
    MIN(DataOrdine) AS PrimoOrdine,
    MAX(DataOrdine) AS UltimoOrdine
FROM dbo.vw_Vendite;

-- 1) KPI sull'intero periodo
SELECT
    SUM(Fatturato)                                     AS FatturatoTotale,
    COUNT(DISTINCT IdOrdine)                           AS NumeroOrdini,
    COUNT(DISTINCT IdCliente)                          AS NumeroClienti,
    CAST(SUM(Fatturato) / COUNT(DISTINCT IdOrdine) AS DECIMAL(12, 2)) AS ValoreMedioOrdine,
    CAST(SUM(Fatturato) / COUNT(DISTINCT IdCliente) AS DECIMAL(12, 2)) AS FatturatoMedioPerCliente
FROM dbo.vw_Vendite;

-- 2) Gli stessi KPI anno per anno
SELECT
    Anno,
    COUNT(DISTINCT Mese)                               AS MesiConOrdini,   -- utile per vedere gli anni parziali
    SUM(Fatturato)                                     AS Fatturato,
    COUNT(DISTINCT IdOrdine)                           AS NumeroOrdini,
    COUNT(DISTINCT IdCliente)                          AS ClientiAttivi,
    CAST(SUM(Fatturato) / COUNT(DISTINCT IdOrdine) AS DECIMAL(12, 2)) AS ValoreMedioOrdine
FROM dbo.vw_Vendite
GROUP BY Anno
ORDER BY Anno;
