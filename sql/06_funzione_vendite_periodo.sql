/* =====================================================================
   06 - FUNZIONE RIUTILIZZABILE: CLASSIFICA CLIENTI IN UN PERIODO
   ---------------------------------------------------------------------
   Obiettivo: creare una funzione con valori di tabella (TVF) che
   restituisce il fatturato per cliente tra due date qualsiasi.
   Così chi fa i report può cambiare periodo senza riscrivere la query.
   ===================================================================== */

-- Prima di eseguire, seleziona il tuo database Northwind nel menu a tendina di SSMS
-- (oppure togli il commento alla riga sotto e scrivi il nome giusto)
-- USE Northwind;
-- GO

CREATE OR ALTER FUNCTION dbo.fn_ClientiPerPeriodo
(
    @DataInizio DATE,
    @DataFine   DATE      -- esclusa: il periodo è [DataInizio, DataFine)
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        IdCliente,
        Cliente,
        Paese,
        SUM(Fatturato)                         AS Fatturato,
        COUNT(DISTINCT IdOrdine)               AS NumeroOrdini,
        RANK() OVER (ORDER BY SUM(Fatturato) DESC) AS Posizione
    FROM dbo.vw_Vendite
    WHERE DataOrdine >= @DataInizio
      AND DataOrdine <  @DataFine
    GROUP BY IdCliente, Cliente, Paese
);
GO

-- Le date degli esempi si calcolano dai dati, così funzionano con
-- qualsiasi versione di Northwind (anni 1996-1998, 2014-2016, ecc.)
DECLARE @UltimoAnno   INT = (SELECT MAX(YEAR(OrderDate)) FROM dbo.Orders);
DECLARE @AnnoCompleto INT = @UltimoAnno - 1;   -- l'unico anno con tutti i 12 mesi

-- Esempio 1: i 5 clienti migliori dell'anno completo
SELECT TOP (5) *
FROM dbo.fn_ClientiPerPeriodo(DATEFROMPARTS(@AnnoCompleto, 1, 1),
                              DATEFROMPARTS(@UltimoAnno, 1, 1))
ORDER BY Posizione;

-- Esempio 2: i primi 10 dell'anno completo, che posizione hanno
-- nei primi 4 mesi dell'anno successivo? (NULL = nessun ordine)
SELECT
    a.Cliente,
    a.Posizione AS PosizioneAnnoCompleto,
    b.Posizione AS PosizioneGenAprAnnoDopo
FROM dbo.fn_ClientiPerPeriodo(DATEFROMPARTS(@AnnoCompleto, 1, 1),
                              DATEFROMPARTS(@UltimoAnno, 1, 1)) AS a
LEFT JOIN dbo.fn_ClientiPerPeriodo(DATEFROMPARTS(@UltimoAnno, 1, 1),
                                   DATEFROMPARTS(@UltimoAnno, 5, 1)) AS b
       ON b.IdCliente = a.IdCliente
WHERE a.Posizione <= 10
ORDER BY a.Posizione;
