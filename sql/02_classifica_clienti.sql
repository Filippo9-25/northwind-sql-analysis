/* =====================================================================
   02 - CLASSIFICA CLIENTI E CONCENTRAZIONE DEL FATTURATO
   ---------------------------------------------------------------------
   Domande:
   - Quali sono i clienti con il fatturato più alto?
   - Quanto dipende l'azienda dai suoi clienti principali?
     (analisi di Pareto: quota cumulata del fatturato)
   ===================================================================== */

-- Prima di eseguire, seleziona il tuo database Northwind nel menu a tendina di SSMS
-- (oppure togli il commento alla riga sotto e scrivi il nome giusto)
-- USE Northwind;
-- GO

WITH FatturatoCliente AS (
    -- Passo 1: fatturato e numero di ordini per cliente
    SELECT
        IdCliente,
        Cliente,
        Paese,
        SUM(Fatturato)           AS Fatturato,
        COUNT(DISTINCT IdOrdine) AS NumeroOrdini
    FROM dbo.vw_Vendite
    GROUP BY IdCliente, Cliente, Paese
),
Classifica AS (
    -- Passo 2: posizione in classifica, quota sul totale e quota cumulata
    SELECT
        *,
        RANK() OVER (ORDER BY Fatturato DESC) AS Posizione,
        CAST(100.0 * Fatturato / SUM(Fatturato) OVER () AS DECIMAL(5, 2)) AS QuotaPerc,
        CAST(100.0 * SUM(Fatturato) OVER (ORDER BY Fatturato DESC
                                          ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
             / SUM(Fatturato) OVER () AS DECIMAL(5, 2))                   AS QuotaCumulataPerc
    FROM FatturatoCliente
)
-- Passo 3: i primi 10 clienti
SELECT TOP (10)
    Posizione, Cliente, Paese, NumeroOrdini, Fatturato, QuotaPerc, QuotaCumulataPerc
FROM Classifica
ORDER BY Posizione;

-- Quanti clienti servono per arrivare all'80% del fatturato?
WITH FatturatoCliente AS (
    SELECT IdCliente, SUM(Fatturato) AS Fatturato
    FROM dbo.vw_Vendite
    GROUP BY IdCliente
),
Cumulata AS (
    SELECT
        IdCliente,
        100.0 * SUM(Fatturato) OVER (ORDER BY Fatturato DESC
                                     ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
              / SUM(Fatturato) OVER () AS QuotaCumulataPerc
    FROM FatturatoCliente
)
SELECT
    COUNT(*)                                                  AS ClientiPer80Perc,
    (SELECT COUNT(*) FROM FatturatoCliente)                   AS ClientiTotali,
    CAST(100.0 * COUNT(*) / (SELECT COUNT(*) FROM FatturatoCliente) AS DECIMAL(5, 2)) AS PercClienti
FROM Cumulata
WHERE QuotaCumulataPerc <= 80;
