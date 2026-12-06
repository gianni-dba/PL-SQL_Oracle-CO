/*
Riordino automatico magazzino (Alert Sottoscorta)

Job che controlla la giacenza dei prodotti in ogni negozio, i cui criteri di ricerca sono: 
che abbiano venduto almeno 10 pezzi nel negozio stesso e siano in numero inferiore a 8, o che che siano in esaurimento (<=2 pezzi),
se ve ne sono li segna nella tabella CO_RIORDINI_MAGAZZINO per poterli riordinare.
CO_RIORDINI_MAGAZZINO (store_id NUMBER, product_id NUMBER, giacenza_attuale NUMBER, venduti_totali NUMBER, data_richiesta DATE DEFAULT sysdate)
*/
SET serveroutput ON;

DECLARE 
	CURSOR cur IS 
	WITH venduti_negozio AS (
    SELECT od.store_id, oi.product_id, SUM(oi.quantity) AS venduti
    FROM orders od 
    JOIN order_items oi ON od.order_id = oi.order_id
    GROUP BY od.store_id, oi.product_id
	), 
	giacenza_negozio AS (
    SELECT i.store_id, i.product_id, SUM(i.product_inventory) AS giacenza
    FROM inventory i
    GROUP BY i.store_id, i.product_id
    HAVING SUM(i.product_inventory) < 8
	)
	SELECT gn.store_id, gn.product_id, gn.giacenza, NVL(vn.venduti, 0) AS venduti 
	FROM venduti_negozio vn 
	RIGHT JOIN giacenza_negozio gn ON gn.store_id = vn.store_id AND gn.product_id = vn.product_id
	WHERE vn.venduti >= 10 OR gn.giacenza <= 2
	ORDER BY gn.store_id, gn.product_id;

	TYPE nt_giacenze IS TABLE OF cur%rowtype;
	nt_giac1 nt_giacenze;
	
	l_limit constant pls_integer:=50;
	e_bulk_errors EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_bulk_errors, -24381);
	tot_ins pls_integer:=0;
BEGIN
	OPEN cur;
	LOOP
		FETCH cur BULK COLLECT INTO nt_giac1 LIMIT l_limit;
		EXIT WHEN nt_giac1.count=0;
	
	BEGIN
		FORALL i IN nt_giac1.FIRST..nt_giac1.LAST SAVE EXCEPTIONS 
			INSERT INTO co_riordini_magazzino (store_id, product_id, giacenza_attuale, venduti_totali) 
			VALUES (nt_giac1(i).store_id, nt_giac1(i).product_id, nt_giac1(i).giacenza, nt_giac1(i).venduti);
    	/*    
		  for j in nt_giac1.first..nt_giac1.last loop
        dbms_output.put_line(SQL%bulk_rowcount(j) ||'riga inserita');
      end loop;
      */
			EXCEPTION
		   		WHEN e_bulk_errors THEN
		      		FOR j IN 1..SQL%BULK_EXCEPTIONS.COUNT LOOP
		         		dbms_output.put_line('Error Index: ' ||SQL%BULK_EXCEPTIONS(j).ERROR_INDEX || ' Error Code: ' 
                        ||SQLERRM(-SQL%BULK_EXCEPTIONS(j).ERROR_CODE) ||sysdate);
					END LOOP;
	END;
	dbms_output.put_line(SQL%rowcount||'righe inserite');
	tot_ins :=tot_ins+SQL%rowcount;
		
	ROLLBACK;	
	END LOOP;
	dbms_output.put_line('righe inserite totali: '||tot_ins);
	CLOSE cur;
END;
/
