# Analisi delle vendite con SQL — Northwind

Analisi delle vendite del database **Northwind** con **SQL Server (T-SQL)**: KPI di vendita, classifica e concentrazione dei clienti, quote per categoria e prodotto, andamento mensile e annuale, distribuzione statistica del valore degli ordini.

## Obiettivo

Rispondere ad alcune domande di business tipiche di un'azienda commerciale:

1. Quanto fattura l'azienda e come cambia nel tempo?
2. Quanto dipende da pochi clienti importanti?
3. Quali categorie e prodotti pesano di più sulle vendite?
4. Come vanno le vendite mese su mese e anno su anno?
5. Com'è fatto un ordine "tipico", e ci sono ordini anomali?

## Dataset

[Northwind](https://github.com/microsoft/sql-server-samples/tree/master/samples/databases/northwind-pubs) è un database di esempio di Microsoft che simula un'azienda di import-export alimentare. Nella versione usata qui gli ordini vanno da **luglio 2014 a maggio 2016** (830 ordini, 89 clienti). Lo script originale Microsoft ha le stesse tabelle con date 1996–1998: le query funzionano con entrambe le versioni. Tabelle usate: `Orders`, `[Order Details]`, `Customers`, `Products`, `Categories`.

Fatturato di riga = `PrezzoUnitario × Quantità × (1 − Sconto)`.

## Struttura del progetto

```
northwind-sql-analysis/
├── README.md
├── sql/
│   ├── 00_vista_vendite.sql
│   ├── 01_kpi_generali.sql
│   ├── 02_classifica_clienti.sql
│   ├── 03_quote_prodotti_categorie.sql
│   ├── 04_andamento_mensile_annuale.sql
│   ├── 05_distribuzione_ordini.sql
│   └── 06_funzione_vendite_periodo.sql
└── img/            (screenshot dei risultati)
```

## Analisi svolte

| File | Domanda | Tecniche SQL |
|---|---|---|
| `00_vista_vendite.sql` | Base comune per tutte le analisi | VIEW, JOIN su 5 tabelle |
| `01_kpi_generali.sql` | Fatturato, ordini, clienti, valore medio dell'ordine, per anno | Aggregazioni, `COUNT(DISTINCT)` |
| `02_classifica_clienti.sql` | Chi sono i clienti migliori? Quanti clienti fanno l'80% del fatturato? | CTE, `RANK()`, somma cumulata (Pareto) |
| `03_quote_prodotti_categorie.sql` | Quota per categoria e top 3 prodotti per categoria | `SUM() OVER()`, `ROW_NUMBER()` con `PARTITION BY` |
| `04_andamento_mensile_annuale.sql` | Variazione mese su mese, anno su anno e totale da inizio anno | `LAG()`, `PARTITION BY`, totale progressivo |
| `05_distribuzione_ordini.sql` | Media vs mediana, quartili, ordini anomali, fasce di valore | `PERCENTILE_CONT`, `STDEV`, regola di Tukey |
| `06_funzione_vendite_periodo.sql` | Classifica clienti per un periodo qualsiasi | Funzione con valori di tabella (TVF) |

## Risultati principali

**Andamento: l'azienda cresce, e cresce sempre più in fretta**
- Gennaio–aprile 2016: **+121%** di fatturato rispetto agli stessi mesi del 2015 (secondo semestre 2015: +61% sul 2014).
- La crescita viene dal **numero di ordini** (+108%), non dal valore medio per ordine, salito solo del 6% (da 1.555 € a 1.651 €).
- Il fatturato mensile è molto variabile (es. -37% a febbraio 2015, -35% a novembre 2015), quindi i confronti sono fatti su periodi omogenei di più mesi.

**Prodotti: forte dipendenza da pochi articoli**
- Beverages è la prima categoria (21,2% del fatturato), seguita da Dairy Products (18,5%): insieme valgono il 40%.
- Il **Côte de Blaye** genera il 52,8% del fatturato Beverages, circa l'**11% del fatturato totale** con un solo prodotto.
- In Meat/Poultry, Grains/Cereals e Produce il primo prodotto supera il 40% della categoria; Condiments e Seafood sono più equilibrate.
- Meat/Poultry è l'8% dei pezzi venduti ma il 12,9% del fatturato (circa 39 € a pezzo), Seafood il contrario (circa 17 € a pezzo).

**Clienti: tre clienti dominanti, poi una base ampia**
- I primi 3 clienti (QUICK-Stop, Ernst Handel, Save-a-lot Markets) generano il **25%** del fatturato e ognuno fattura più del doppio del quarto. I primi 10 arrivano al 45%.
- Circa 33 clienti su 89 (37%) generano l'80% del fatturato: la concentrazione è meno forte del classico 80/20.

**Ordini: pochi ordini grandi pesano moltissimo**
- Valore mediano di un ordine **943 €**, media **1.526 €**: forte asimmetria positiva. Il 50% centrale degli ordini è tra 459 € e 1.887 €.
- Gli ordini sopra i 5.000 € sono il **3,7%** del totale ma fanno il **21%** del fatturato; quelli sopra i 2.500 € sono il 16% e fanno quasi metà del fatturato (49%).
- Gli ordini sotto i 1.000 € sono più della metà (51%) ma valgono solo il 16% del fatturato.
- 59 ordini (7,1%) superano la soglia di Tukey di 4.029 €: non sono errori, ma ordini grandi da analizzare.

## Conclusioni

L'azienda è in forte crescita grazie a un aumento del numero di ordini, ma dipende da pochi elementi: un prodotto (il Côte de Blaye) vale l'11% delle vendite, tre clienti il 25% e i grandi ordini quasi metà del fatturato. Le priorità suggerite sono:

1. **Ridurre la dipendenza dal Côte de Blaye**, promuovendo altri prodotti della categoria Beverages.
2. **Seguire con attenzione i tre clienti principali** e chi fa ordini sopra i 2.500 €, perché la perdita anche di uno solo avrebbe un impatto forte.
3. **Capire da dove arrivano i nuovi ordini del 2016** (nuovi clienti o clienti esistenti che ordinano più spesso), per rendere la crescita stabile.

Il dataset non contiene i costi dei prodotti, quindi l'analisi riguarda il fatturato e non i margini: prima di decidere su quali prodotti puntare o quali eliminare servirebbero i dati sui costi.

## Note sui dati

- Il primo e l'ultimo anno sono parziali: i confronti annuali vanno letti con cautela.
- L'ultimo mese contiene pochi giorni di ordini, quindi il calo in quel mese non è reale.

## Come eseguire il progetto

1. Installa SQL Server (anche la versione gratuita Express o Developer) e SQL Server Management Studio (SSMS).
2. Crea il database Northwind (per esempio con lo script ufficiale `instnwnd.sql` di Microsoft, link sopra).
3. Esegui i file della cartella `sql/` in ordine numerico, partendo da `00_vista_vendite.sql`.

## Autore

**Filippo Brigida** — Laurea in Scienze Statistiche, Sapienza Università di Roma
[LinkedIn](https://www.linkedin.com/in/filippo-brigida-47a1a6290) · filippobrigida@gmail.com
