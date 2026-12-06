# Oracle PL/SQL Batch & Bulk Processing (Schema CO)

Raccolta di script e routine batch in **Oracle PL/SQL** sviluppati sullo schema standard **Oracle Customer Orders (`CO`)**, focalizzati sull'ottimizzazione delle prestazioni, la gestione della memoria e l'integrità transazionale in scenari e-commerce.

## Obiettivi Tecnici

Il laboratorio approfondisce i pattern avanzati di elaborazione massiva per ridurre i *context switch* tra motore PL/SQL e motore SQL:

* **Bulk Processing**: Utilizzo di `BULK COLLECT` (diretto e a lotti tramite clausola `LIMIT`) per il controllo dell'allocazione in memoria PGA.
* **DML Massivi**: Operazioni `FORALL` (`INSERT`, `UPDATE`, `DELETE`) abbinate a `SQL%BULK_ROWCOUNT` e gestione parziale degli errori tramite `SAVE EXCEPTIONS` (`ORA-24381`).
* **Cattura Dati al Volo**: Utilizzo di `RETURNING ... BULK COLLECT INTO` per operazioni di archiviazione e audit senza query preliminari.
* **Strutture Dati e SQL Analitico**: Uso combinato di *Nested Tables*, *Associative Arrays* (`INDEX BY PLS_INTEGER`), CTE multilivello e *Window Functions* (`RANK`, `DENSE_RANK`).
* **Controllo Concorrenza**: Gestione dei lock a livello di riga tramite `FOR UPDATE` e sicurezza transazionale (`COMMIT` / `ROLLBACK`).

## Prerequisiti e Setup

1. **Schema di base**: Gli script operano sullo schema di esempio ufficiale [Oracle Sample Schema `CO` (Customer Orders)](https://github.com/oracle-samples/db-sample-schemas).
2. **Tabelle ausiliarie**: Prima di eseguire gli script di archiviazione o riordino, lanciare lo script `00_setup_tabelle_ausiliarie.sql` per creare le tabelle di servizio (`CO_CLIENTI_VIP`, `CO_RIORDINI_MAGAZZINO`, `ORDERS_ARCHIVE`, `ORDER_ITEMS_ARCHIVE`).
3. **Esecuzione**: Connettersi con l'utente `CO` (via SQL Developer, DBeaver o SQLcl), abilitare l'output a console (`SET SERVEROUTPUT ON;`) ed eseguire i singoli file `.sql`.

## Elenco degli Script

| File | Scenario Operativo | Tecniche Principali |
| :--- | :--- | :--- |
| `00_setup_tabelle_ausiliarie.sql` | Creazione tabelle di staging e archivio storico | DDL, Primary Key composte, gestione vincoli |
| `01_fatturato_per_negozio.sql` | Report performance vendite per punto vendita e calcolo media globale | `LEFT JOIN`, `BULK COLLECT`, `Nested Table` |
| `02_classifica_prodotti_piu_venduti.sql` | Classifica prodotti più venduti con soglia dinamica ed etichetta margine | `PROCEDURE` locale, cursore parametrico, CTE, `DENSE_RANK` |
| `03_clienti_vip_merge.sql` | Popolamento/aggiornamento storico clienti VIP | `SEQUENCE`, `BULK COLLECT LIMIT`, `FORALL MERGE` |
| `04_riordino_prodotti_giacenze.sql` | Job notturno di riordino articoli sottoscorta per punto vendita | CTE, `CURSOR ... BULK COLLECT LIMIT`, `FORALL INSERT`, `SAVE EXCEPTIONS` |
| `05_spostamento_ordini_cancellati.sql` | Storicizzazione e pulizia ordini annullati | `FOR UPDATE`, `FORALL DELETE ... RETURNING`, `FORALL INSERT` su tabelle `_ARCHIVE` |
| `06_carrello_medio.sql` | Segmentazione clienti per *Average Order Value* (Platinum/Gold/Standard) | CTE, `BULK COLLECT`, `Associative Array`, iterazione `.FIRST`/`.NEXT` |
| `07_incoerenze_ordini.sql` | Audit logistico e riallineamento stati tra ordini e spedizioni | `FORALL UPDATE`, `SQL%BULK_ROWCOUNT`, lock `FOR UPDATE` |
| `08_coppie_vendute.sql` | Analisi *Cross-Selling* dei prodotti acquistati insieme | Self-Join su `ORDER_ITEMS`, `RANK`, `BULK COLLECT` |
