/* =====================================================================
   04 - ANDAMENTO MENSILE E CONFRONTO ANNO SU ANNO
   ---------------------------------------------------------------------
   Domande:
   - Come cambia il fatturato da un mese al precedente?
   - Lo stesso mese è andato meglio o peggio rispetto all'anno prima?
   - Quanto si è accumulato da inizio anno?

   Attenzione: l'ultimo mese del database contiene solo pochi giorni
   di ordini, quindi il suo calo NON è un calo reale.
   ===================================================================== */

-- Prima di eseguire, seleziona il tuo database Northwind nel menu a tendina di SSMS
-- (oppure togli il commento alla riga sotto e scrivi il nome giusto)
-- USE Northwind;
-- GO

WITH Mensile AS (
    SELECT
        InizioMese,
        Anno,
        Mese,
        SUM(Fatturato)           AS Fatturato,
        COUNT(DISTINCT IdOrdine) AS NumeroOrdini
    FROM dbo.vw_Vendite
    GROUP BY InizioMese, Anno, Mese
)
SELECT
    Anno,
    Mese,
    Fatturato,
    NumeroOrdini,

    -- Mese precedente e variazione percentuale (mese su mese)
    LAG(Fatturato) OVER (ORDER BY InizioMese)                     AS FatturatoMesePrec,
    CAST(100.0 * (Fatturato - LAG(Fatturato) OVER (ORDER BY InizioMese))
         / NULLIF(LAG(Fatturato) OVER (ORDER BY InizioMese), 0) AS DECIMAL(7, 2)) AS VarMeseSuMesePerc,

    -- Stesso mese dell'anno precedente (anno su anno):
    -- partiziono per mese e ordino per anno, così LAG prende lo stesso mese dell'anno prima
    LAG(Fatturato) OVER (PARTITION BY Mese ORDER BY Anno)         AS FatturatoStessoMeseAnnoPrec,
    CAST(100.0 * (Fatturato - LAG(Fatturato) OVER (PARTITION BY Mese ORDER BY Anno))
         / NULLIF(LAG(Fatturato) OVER (PARTITION BY Mese ORDER BY Anno), 0) AS DECIMAL(7, 2)) AS VarAnnoSuAnnoPerc,

    -- Totale progressivo da inizio anno
    SUM(Fatturato) OVER (PARTITION BY Anno ORDER BY Mese
                         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS FatturatoDaInizioAnno
FROM Mensile
ORDER BY InizioMese;
