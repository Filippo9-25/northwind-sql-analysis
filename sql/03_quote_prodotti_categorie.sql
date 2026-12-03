/* =====================================================================
   03 - QUOTE PER CATEGORIA E PRODOTTI PIÙ VENDUTI
   ---------------------------------------------------------------------
   Domande:
   - Che quota di fatturato ha ogni categoria?
   - Quali sono i 3 prodotti più importanti in ogni categoria?
   ===================================================================== */

-- Prima di eseguire, seleziona il tuo database Northwind nel menu a tendina di SSMS
-- (oppure togli il commento alla riga sotto e scrivi il nome giusto)
-- USE Northwind;
-- GO

-- 1) Fatturato e quota per categoria
SELECT
    Categoria,
    SUM(Fatturato)                                                  AS Fatturato,
    SUM(Quantita)                                                   AS PezziVenduti,
    CAST(100.0 * SUM(Fatturato) / SUM(SUM(Fatturato)) OVER () AS DECIMAL(5, 2)) AS QuotaPerc
FROM dbo.vw_Vendite
GROUP BY Categoria
ORDER BY Fatturato DESC;

-- 2) I 3 prodotti con più fatturato in ogni categoria
WITH FatturatoProdotto AS (
    SELECT
        Categoria,
        Prodotto,
        SUM(Fatturato) AS Fatturato
    FROM dbo.vw_Vendite
    GROUP BY Categoria, Prodotto
),
Ordinati AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY Categoria ORDER BY Fatturato DESC) AS PosizioneInCategoria,
        CAST(100.0 * Fatturato / SUM(Fatturato) OVER (PARTITION BY Categoria) AS DECIMAL(5, 2)) AS QuotaSuCategoriaPerc
    FROM FatturatoProdotto
)
SELECT Categoria, PosizioneInCategoria, Prodotto, Fatturato, QuotaSuCategoriaPerc
FROM Ordinati
WHERE PosizioneInCategoria <= 3
ORDER BY Categoria, PosizioneInCategoria;
