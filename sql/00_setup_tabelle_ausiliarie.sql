/*
 * Script:      00_setup_tabelle_ausiliarie.sql
 * Schema:      Oracle Customer Orders (CO)
 * Obiettivo:   Creazione delle tabelle di servizio e archivio storico necessarie
 *              per gli script di riordino magazzino e archiviazione ordini.
 */

CREATE TABLE co_clienti_vip (
    id NUMBER GENERATED ALWAYS AS IDENTITY, 
	customer_id NUMBER, 
	full_name varchar2(255), 
	totale_speso NUMBER, 
	data_aggiornamento DATE DEFAULT sysdate,
	CONSTRAINT pk_clientivip_id PRIMARY KEY(id) 
);

CREATE TABLE co_riordini_magazzino (
    store_id         NUMBER, 
    product_id       NUMBER, 
    giacenza_attuale NUMBER, 
    venduti_totali   NUMBER, 
    data_richiesta   DATE DEFAULT SYSDATE,
    CONSTRAINT co_riordini_magazzino_pk PRIMARY KEY (store_id, product_id) 
);

CREATE TABLE orders_archive (
    order_id     NUMBER(*,0)        NOT NULL, 
    order_tms    TIMESTAMP (6)      NOT NULL, 
    customer_id  NUMBER(*,0)        NOT NULL, 
    order_status VARCHAR2(10 CHAR)  NOT NULL, 
    store_id     NUMBER(*,0)        NOT NULL, 
    CONSTRAINT orders_archive_pk PRIMARY KEY (order_id) 
);

CREATE TABLE order_items_archive (
    order_id     NUMBER(*,0)   NOT NULL, 
    line_item_id NUMBER(*,0)   NOT NULL, 
    product_id   NUMBER(*,0)   NOT NULL, 
    unit_price   NUMBER(10,2)  NOT NULL, 
    quantity     NUMBER(*,0)   NOT NULL, 
    shipment_id  NUMBER(*,0), 
    CONSTRAINT order_items_archive_pk PRIMARY KEY (order_id, line_item_id) 
);

/*
-- Pulizia opzionale delle tabelle ausiliarie:
DROP TABLE order_items_archive CASCADE CONSTRAINTS;
DROP TABLE orders_archive CASCADE CONSTRAINTS;
DROP TABLE co_riordini_magazzino CASCADE CONSTRAINTS;
DROP TABLE co_clienti_vip CASCADE CONSTRAINTS;
*/
