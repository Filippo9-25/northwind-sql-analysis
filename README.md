# Analisi delle vendite con SQL — Northwind

Analisi delle vendite del database **Northwind** con **SQL Server (T-SQL)**: KPI di vendita, classifiche dei clienti, quote per prodotto e andamento mensile e annuale.

## Obiettivo

Rispondere ad alcune domande di business tipiche di un'azienda commerciale:

1. Quanto fattura l'azienda e come cambia il fatturato nel tempo?
2. Quali sono i clienti più importanti?
3. Quali prodotti e categorie pesano di più sulle vendite?
4. Come cambiano le vendite da un mese all'altro e da un anno all'altro?

## Dataset

[Northwind](https://github.com/microsoft/sql-server-samples/tree/master/samples/databases/northwind-pubs) è un database di esempio di Microsoft che simula un'azienda di import-export alimentare. Tabelle principali usate: `Orders`, `[Order Details]`, `Customers`, `Products`, `Categories`.

## Struttura del progetto

```
northwind-sql-analysis/
├── README.md
├── sql/
│   ├── 01_kpi_generali.sql
│   ├── 02_classifica_clienti.sql
│   ├── 03_quote_prodotti_categorie.sql
│   └── 04_andamento_mensile_annuale.sql
└── img/            (screenshot dei risultati)
```

## Analisi svolte

| File | Domanda | Tecniche SQL |
|---|---|---|
| `01_kpi_generali.sql` | Fatturato totale, numero ordini, valore medio dell'ordine | JOIN, aggregazioni |
| `02_classifica_clienti.sql` | Chi sono i clienti con il fatturato più alto? | CTE, `RANK()` |
| `03_quote_prodotti_categorie.sql` | Che quota di fatturato ha ogni prodotto e categoria? | `SUM() OVER()`, percentuali |
| `04_andamento_mensile_annuale.sql` | Come cambiano le vendite mese su mese e anno su anno? | CTE, `LAG()` |

## Risultati principali

<!-- Sostituisci con i TUOI numeri reali, 3-4 righe al massimo -->
- Fatturato totale: **[valore]** su **[n]** ordini.
- I primi 10 clienti generano il **[x]%** del fatturato.
- La categoria più importante è **[categoria]**, con il **[x]%** delle vendite.
- [Un andamento interessante, es. il mese migliore o la crescita tra due anni.]

## Esempio di query

<!-- Incolla qui la query di cui vai più fiero (es. quella con LAG) e uno screenshot del risultato -->

```sql
-- la tua query qui
```

## Come eseguire il progetto

1. Installa SQL Server e SQL Server Management Studio (SSMS).
2. Crea il database Northwind con lo script ufficiale Microsoft (link sopra).
3. Esegui i file nella cartella `sql/` in ordine numerico.

## Autore

**Filippo Brigida** — Laurea in Scienze Statistiche, Sapienza Università di Roma
[LinkedIn](inserisci-link) · filippobrigida@gmail.com
