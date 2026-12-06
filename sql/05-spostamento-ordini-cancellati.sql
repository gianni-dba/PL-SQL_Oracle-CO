/*
Pulizia ordini abbandonati (CANCELLED / vecchio stato) e log

Pulisce le tabelle ordini e oggetti ordinati da vecchi ordini cancellati, prima di una certa data, 
per limitare l'appesantimento delle tabelle, trasferendoli in altre tabelle 'ARCHIVE' create ad hoc;

creazione tabelle archive prendendo i comandi ddl da quelle già presenti, evitando vincoli a parte pk
*/
SET serveroutput ON;

DECLARE 
	TYPE nt_da_cancellare IS TABLE OF co.orders%rowtype;
	nt_da_canc nt_da_cancellare;

  TYPE nt_ordini_cancellati IS TABLE OF co.orders_archive%rowtype;
	nt_canc nt_ordini_cancellati;
	
	TYPE nt_dettaglio_ordini_cancellati IS TABLE OF co.order_items_archive%rowtype;
	nt_dettcanc nt_dettaglio_ordini_cancellati;
	
	TYPE t_conteggio_cli IS TABLE OF PLS_INTEGER INDEX BY PLS_INTEGER;
	aa_conteggi t_conteggio_cli;
	
	indice pls_integer:=0;
	v_cid pls_integer:=0;
	cont_dett_arch pls_integer:=0;
	cont_ord_arch pls_integer:=0;
BEGIN 
	SELECT * BULK COLLECT INTO nt_da_canc FROM orders od
	WHERE order_status='CANCELLED' AND od.order_tms<to_date('01-ott-2021','dd-mon-yyyy') FOR UPDATE SKIP LOCKED;
	
	IF nt_da_canc.count>0 then
		forall i IN nt_da_canc.FIRST..nt_da_canc.LAST 
		DELETE FROM order_items WHERE nt_da_canc(i).order_id =order_id 
		RETURNING order_id, line_item_id, product_id, unit_price, quantity, shipment_id BULK COLLECT INTO nt_dettcanc;
		dbms_output.put_line('conteggio dettaglio ordini cancellati: '||nt_dettcanc.count);
	
		
		forall i IN nt_da_canc.FIRST..nt_da_canc.LAST
		DELETE FROM ORDERS WHERE nt_da_canc(i).order_id=order_id 
		returning order_id, order_tms, customer_id, order_status, store_id BULK COLLECT INTO nt_canc; 
		dbms_output.put_line('conteggio ordini cancellati: '||nt_canc.count);
	END IF;
	
	--ROLLBACK;
	
	IF nt_canc.count>0 then
	
		forall i IN nt_canc.FIRST..nt_canc.LAST 
		INSERT INTO orders_archive VALUES (nt_canc(i).order_id, nt_canc(i).order_tms, nt_canc(i).customer_id, nt_canc(i).order_status, nt_canc(i).store_id);
		cont_ord_arch :=SQL%rowcount;
		dbms_output.put_line('inseriti in orders_archive: '||cont_ord_arch);
		
		FOR i IN nt_canc.FIRST..nt_canc.LAST LOOP
			v_cid:=nt_canc(i).customer_id;
			IF aa_conteggi.EXISTS(v_cid) THEN
    			aa_conteggi(v_cid) := aa_conteggi(v_cid) + 1;
			ELSE
    			aa_conteggi(v_cid) := 1;
			END IF;
			
		END LOOP;
		
	END IF;

	IF nt_dettcanc.count>0 then
		forall i IN nt_dettcanc.FIRST..nt_dettcanc.LAST 
		INSERT INTO order_items_archive VALUES (nt_dettcanc(i).order_id, nt_dettcanc(i).line_item_id, nt_dettcanc(i).product_id, nt_dettcanc(i).unit_price, nt_dettcanc(i).quantity, nt_dettcanc(i).shipment_id);
		cont_dett_arch :=SQL%rowcount;
		dbms_output.put_line('inseriti in order_items_archive: '||cont_dett_arch);
	END IF;
	
	IF aa_conteggi.count>0 THEN
		dbms_output.put_line('--- ordini cancellati ---');
		indice:=aa_conteggi.FIRST;
		 LOOP
			dbms_output.put_line('cliente: '||indice||', n. ordini cancellati: '||aa_conteggi(indice));
			EXIT WHEN indice = aa_conteggi.last;
			indice:=aa_conteggi.next(indice);
		END LOOP;
	END IF;
	ROLLBACK;	
END;
/
