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
2. **Tabelle ausiliarie**: Prima di eseguire gli script di archiviazione o riordino, lanciare lo script `00_setup_tabelle_ausiliarie.sql` per creare le tabelle di servizio (`CO_RIORDINI_MAGAZZINO`, `ORDERS_ARCHIVE`, `ORDER_ITEMS_ARCHIVE`).
3. **Esecuzione**: Connettersi con l'utente `CO` (via SQL Developer, DBeaver o SQLcl), abilitare l'output a console (`SET SERVEROUTPUT ON;`) ed eseguire i singoli file `.sql`.
