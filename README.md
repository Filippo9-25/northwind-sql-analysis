# Analisi delle vendite Northwind — SQL e Power BI

Analisi delle vendite del database **Northwind** in due fasi:

1. **Analisi con SQL Server (T-SQL)**: KPI di vendita, classifica e concentrazione dei clienti, quote per categoria e prodotto, andamento mensile e annuale, distribuzione statistica del valore degli ordini, tempi di spedizione e ritardi.
2. **Dashboard interattiva in Power BI** (4 pagine): gli stessi risultati trasformati in uno strumento che un responsabile commerciale può consultare da solo, filtrando per anno.

## Obiettivo

Rispondere ad alcune domande di business tipiche di un'azienda commerciale:

1. Quanto fattura l'azienda e come cambia nel tempo?
2. Quanto dipende da pochi clienti importanti?
3. Quali categorie e prodotti pesano di più sulle vendite?
4. Come vanno le vendite mese su mese e anno su anno?
5. Com'è fatto un ordine "tipico", e ci sono ordini anomali?
6. Quanto ci mette l'azienda a spedire, quanti ordini arrivano in ritardo e quale corriere conviene?

## Dataset

[Northwind](https://github.com/microsoft/sql-server-samples/tree/master/samples/databases/northwind-pubs) è un database di esempio di Microsoft che simula un'azienda di import-export alimentare. Nella versione usata qui gli ordini vanno da **luglio 2014 a maggio 2016** (830 ordini, 89 clienti). Lo script originale Microsoft ha le stesse tabelle con date 1996–1998: le query funzionano con entrambe le versioni. Tabelle usate: `Orders`, `[Order Details]`, `Customers`, `Products`, `Categories`, `Shippers`.

Fatturato di riga = `PrezzoUnitario × Quantità × (1 − Sconto)`.

## Struttura del progetto

```
northwind-sql-analysis/
├── README.md
├── Northwind.pbix                    (report Power BI)
├── dashboard_panoramica.png          (screenshot delle 4 pagine)
├── dashboard_dettaglio_mensile.png
├── dashboard_clienti.png
├── dashboard_spedizioni.png
└── sql/
    ├── 00_vista_vendite.sql
    ├── 01_kpi_generali.sql
    ├── 02_classifica_clienti.sql
    ├── 03_quote_prodotti_categorie.sql
    ├── 04_andamento_mensile_annuale.sql
    ├── 05_distribuzione_ordini.sql
    ├── 06_funzione_vendite_periodo.sql
    └── 07_spedizioni.sql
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
| `07_spedizioni.sql` | Tempi di spedizione, ritardi e costo del trasporto per corriere | `DATEDIFF`, `CASE WHEN` dentro `SUM`, gestione dei `NULL` |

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

**Spedizioni: pochi ritardi, differenze vere su tempi e costi**
- Tempo medio tra ordine e spedizione: **8,5 giorni**. Gli ordini spediti dopo la data richiesta dal cliente sono **36 su 809 (4,45%)**; 21 ordini risultano ancora da spedire.
- Federal Shipping è il corriere più veloce (7,5 giorni) e con meno ritardi (3,2%); Speedy Express il più economico (65 € di trasporto medio per ordine); United Package il più lento e il più caro (9,3 giorni, 94 €).
- Le differenze nella percentuale di ritardi tra i corrieri **non sono statisticamente significative** (test chi quadrato, p = 0,52): con 8–16 ritardi per corriere potrebbero dipendere dal caso. La scelta del corriere va fatta su tempi e costi.

## Conclusioni

L'azienda è in forte crescita grazie a un aumento del numero di ordini, ma dipende da pochi elementi: un prodotto (il Côte de Blaye) vale l'11% delle vendite, tre clienti il 25% e i grandi ordini quasi metà del fatturato. Le priorità suggerite sono:

1. **Ridurre la dipendenza dal Côte de Blaye**, promuovendo altri prodotti della categoria Beverages.
2. **Seguire con attenzione i tre clienti principali** e chi fa ordini sopra i 2.500 €, perché la perdita anche di uno solo avrebbe un impatto forte.
3. **Capire da dove arrivano i nuovi ordini del 2016** (nuovi clienti o clienti esistenti che ordinano più spesso), per rendere la crescita stabile.
4. **Rivedere l'uso di United Package**, il corriere più usato ma anche il più lento e il più caro, valutando di spostare parte degli ordini su Federal Shipping o Speedy Express.

Il dataset non contiene i costi dei prodotti, quindi l'analisi riguarda il fatturato e non i margini: prima di decidere su quali prodotti puntare o quali eliminare servirebbero i dati sui costi.

## Dashboard Power BI

![Dashboard Power BI - pagina Panoramica](dashboard_panoramica.png)

**Obiettivo:** rendere i risultati dell'analisi SQL consultabili da chi deve prendere decisioni, senza scrivere query.

### Modello dei dati

- **Schema a stella:** `OrderDetails` è la tabella dei fatti; `Orders`, `Customers`, `Products`, `Categories` e `Shippers` sono le dimensioni (`Shippers` è collegata a `Orders` tramite `ShipVia`, che ha un nome diverso da `ShipperID` e va collegata a mano).
- **Tabella `Calendario`** creata in DAX, con una riga per ogni giorno, segnata come tabella data e collegata a `Orders[OrderDate]`.
- **Preparazione in Power Query:** `OrderDate` conteneva anche l'orario, che impediva il collegamento con il calendario (gran parte del fatturato risultava "senza data"). La colonna è stata convertita in tipo Data.

### Misure DAX principali

```DAX
Fatturato = SUMX(OrderDetails, OrderDetails[UnitPrice] * OrderDetails[Quantity] * (1 - OrderDetails[Discount]))

Numero ordini = DISTINCTCOUNT(Orders[OrderID])

Valore medio ordini = DIVIDE([Fatturato], [Numero ordini])

-- Crescita rispetto all'anno precedente, calcolata solo su periodi confrontabili
Var anno su anno % =
VAR PrimaData = CALCULATE(MIN(Orders[OrderDate]), ALL(Calendario))
VAR UltimaData = CALCULATE(MAX(Orders[OrderDate]), ALL(Calendario))
VAR DateConfrontabili =
    FILTER(VALUES(Calendario[Date]),
           Calendario[Date] <= UltimaData && EDATE(Calendario[Date], -12) >= PrimaData)
VAR Corrente = CALCULATE([Fatturato], DateConfrontabili)
VAR Precedente = CALCULATE([Fatturato], SAMEPERIODLASTYEAR(DateConfrontabili))
RETURN IF(ISBLANK(Corrente) || ISBLANK(Precedente), BLANK(), DIVIDE(Corrente - Precedente, Precedente))

-- Pareto: quota di fatturato cumulata dei clienti che fatturano almeno quanto quello corrente
Fatturato cumulato % =
VAR FattCliente = [Fatturato]
VAR Totale = CALCULATE([Fatturato], ALL(Customers))
VAR Cumulato = SUMX(FILTER(ALL(Customers[CompanyName]), CALCULATE([Fatturato]) >= FattCliente),
                    CALCULATE([Fatturato]))
RETURN IF(ISBLANK(FattCliente), BLANK(), DIVIDE(Cumulato, Totale))

Fascia ABC = SWITCH(TRUE(), ISBLANK([Fatturato]), BLANK(),
                    [Fatturato cumulato %] <= 0.8, "A", [Fatturato cumulato %] <= 0.95, "B", "C")

-- Spedizioni: si contano solo gli ordini già spediti
Giorni medi spedizione = AVERAGEX(FILTER(Orders, NOT ISBLANK(Orders[ShippedDate])),
                                  DATEDIFF(Orders[OrderDate], Orders[ShippedDate], DAY))

Ordini in ritardo = COUNTROWS(FILTER(Orders, NOT ISBLANK(Orders[ShippedDate])
                                     && Orders[ShippedDate] > Orders[RequiredDate]))
```

### Pagine del report

1. **Panoramica:** quattro KPI (fatturato, ordini, valore medio, crescita), andamento mensile con una linea per anno, fatturato per categoria, primi 5 clienti e un riquadro con i punti chiave. Il filtro per anno aggiorna tutta la pagina.
2. **Dettaglio mensile:** matrice anno → mese con fatturato, crescita, numero di ordini e valore medio, più le note per leggere correttamente i numeri.
3. **Clienti:** clienti attivi, numero di clienti che fanno l'80% del fatturato, curva di Pareto (fatturato per cliente e quota cumulata) e tabella con le fasce ABC.
4. **Spedizioni:** giorni medi di spedizione, percentuale di ordini in ritardo, costo medio del trasporto, ordini non spediti, andamento mensile dei tempi, ritardi per corriere e tabella per paese.

![Dashboard Power BI - pagina Dettaglio mensile](dashboard_dettaglio_mensile.png)

![Dashboard Power BI - pagina Clienti](dashboard_clienti.png)

![Dashboard Power BI - pagina Spedizioni](dashboard_spedizioni.png)

### Scelte di analisi

- **Confronti solo tra periodi omogenei.** I dati coprono da luglio 2014 a inizio maggio 2016. Un confronto ingenuo "anno contro anno" darebbe per il 2016 un **−28,55%** (4 mesi contro 12) e per il 2015 un **+196%** (12 mesi contro 6). La misura confronta invece solo le date presenti in entrambi gli anni: **+119,5% per il 2016** e **+59,1% per il 2015**, coerenti con l'analisi SQL.
- **Mesi senza dati lasciati vuoti** invece di mostrare un fuorviante −100%.
- **La scheda "Crescita annua" va letta con un anno selezionato** nel filtro: senza filtro riassume l'intero periodo confrontabile.
- **Ritardi e costi calcolati solo sugli ordini spediti.** Includere i 21 ordini non ancora spediti abbasserebbe artificialmente il costo medio del trasporto (80,63 € invece di 81,50 €).
- **Validazione:** totali e variazioni sono stati confrontati con i risultati delle query SQL (es. fatturato 1.266.354 €, 830 ordini, valore medio 1.526 €, 33 clienti per l'80% del fatturato, 36 ordini in ritardo). Il controllo incrociato ha fatto emergere una differenza di un ordine nei ritardi, risolta verificando ordine per ordine.

## Note sui dati

- Il primo e l'ultimo anno sono parziali: i confronti annuali vanno letti con cautela.
- L'ultimo mese contiene pochi giorni di ordini, quindi il calo in quel mese non è reale.

## Come eseguire il progetto

1. Installa SQL Server (anche la versione gratuita Express o Developer) e SQL Server Management Studio (SSMS).
2. Crea il database Northwind (per esempio con lo script ufficiale `instnwnd.sql` di Microsoft, link sopra).
3. Esegui i file della cartella `sql/` in ordine numerico, partendo da `00_vista_vendite.sql`.
4. Per la dashboard apri `Northwind.pbix` con Power BI Desktop (gratuito) e, se necessario, aggiorna l'origine dati con il nome del tuo server SQL (Home → Trasforma dati → Impostazioni origine dati).

## Autore

**Filippo Brigida** — Laurea in Scienze Statistiche, Sapienza Università di Roma
[LinkedIn](https://www.linkedin.com/in/filippo-brigida-47a1a6290) · filippobrigida@gmail.com
