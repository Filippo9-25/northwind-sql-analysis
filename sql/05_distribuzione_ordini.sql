/* =====================================================================
   05 - DISTRIBUZIONE DEL VALORE DEGLI ORDINI (analisi statistica)
   ---------------------------------------------------------------------
   Domanda: com'è fatto un ordine "tipico"? La media racconta tutto
   o ci sono pochi ordini molto grandi che la spingono in alto?

   Confronto media e mediana, calcolo quartili, deviazione standard
   e conto gli ordini anomali con la regola di Tukey (1,5 x IQR).
   ===================================================================== */

-- Prima di eseguire, seleziona il tuo database Northwind nel menu a tendina di SSMS
-- (oppure togli il commento alla riga sotto e scrivi il nome giusto)
-- USE Northwind;
-- GO

WITH ValoreOrdine AS (
    -- Un valore per ogni ordine
    SELECT IdOrdine, SUM(Fatturato) AS Valore
    FROM dbo.vw_Vendite
    GROUP BY IdOrdine
),
Statistiche AS (
    -- PERCENTILE_CONT in SQL Server è una funzione finestra:
    -- con OVER () restituisce lo stesso valore su ogni riga, quindi prendo DISTINCT
    SELECT DISTINCT
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY Valore) OVER () AS Q1,
        PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY Valore) OVER () AS Mediana,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY Valore) OVER () AS Q3
    FROM ValoreOrdine
)
SELECT
    (SELECT COUNT(*)         FROM ValoreOrdine)               AS NumeroOrdini,
    (SELECT CAST(AVG(Valore)   AS DECIMAL(12, 2)) FROM ValoreOrdine) AS Media,
    CAST(s.Mediana AS DECIMAL(12, 2))                          AS Mediana,
    (SELECT CAST(STDEV(Valore) AS DECIMAL(12, 2)) FROM ValoreOrdine) AS DeviazioneStandard,
    CAST(s.Q1 AS DECIMAL(12, 2))                               AS Q1,
    CAST(s.Q3 AS DECIMAL(12, 2))                               AS Q3,
    CAST(s.Q3 - s.Q1 AS DECIMAL(12, 2))                        AS IQR,
    -- Ordini sopra la soglia di Tukey: Q3 + 1,5 * IQR
    (SELECT COUNT(*) FROM ValoreOrdine
      WHERE Valore > s.Q3 + 1.5 * (s.Q3 - s.Q1))               AS OrdiniAnomaliAlti
FROM Statistiche AS s;

-- Distribuzione per fasce di valore (utile per un istogramma in Excel o Power BI)
WITH ValoreOrdine AS (
    SELECT IdOrdine, SUM(Fatturato) AS Valore
    FROM dbo.vw_Vendite
    GROUP BY IdOrdine
)
SELECT
    CASE
        WHEN Valore <   500 THEN '1) meno di 500'
        WHEN Valore <  1000 THEN '2) 500 - 999'
        WHEN Valore <  2500 THEN '3) 1.000 - 2.499'
        WHEN Valore <  5000 THEN '4) 2.500 - 4.999'
        ELSE                     '5) 5.000 e oltre'
    END                                             AS Fascia,
    COUNT(*)                                        AS NumeroOrdini,
    CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5, 2)) AS PercOrdini,
    CAST(100.0 * SUM(Valore) / SUM(SUM(Valore)) OVER () AS DECIMAL(5, 2)) AS PercFatturato
FROM ValoreOrdine
GROUP BY
    CASE
        WHEN Valore <   500 THEN '1) meno di 500'
        WHEN Valore <  1000 THEN '2) 500 - 999'
        WHEN Valore <  2500 THEN '3) 1.000 - 2.499'
        WHEN Valore <  5000 THEN '4) 2.500 - 4.999'
        ELSE                     '5) 5.000 e oltre'
    END
ORDER BY Fascia;
