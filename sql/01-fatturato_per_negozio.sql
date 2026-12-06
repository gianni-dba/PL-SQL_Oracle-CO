/* 
Report fatturato per negozio (Store Performance)

Calcola per ogni negozio gli ordini totali completi ed il fatturato totale in ordine decrescrente;
inserisce i risultati in una nested table con bulk collect, stampa il report, ed il fatturato medio tra tutti i negozi
 */

SET serveroutput ON;

DECLARE 
   CURSOR rep IS 
    SELECT st.store_id, st.store_name,  NVL(SUM(oi.quantity * oi.unit_price), 0) AS fatturato_totale
	FROM stores st
	LEFT JOIN orders od ON st.store_id = od.store_id AND od.order_status = 'COMPLETE'
	LEFT JOIN order_items oi ON od.order_id = oi.order_id
	GROUP BY st.store_id, st.store_name 
	ORDER BY fatturato_totale DESC;
	TYPE nt_fatturato IS TABLE OF rep%ROWTYPE;
	nt_fatt1 nt_fatturato;
	media number(11,2):=1;
	co_tot_fatturato NUMBER(12,2):=0;
BEGIN
	OPEN rep;
	FETCH rep BULK COLLECT INTO nt_fatt1;
	CLOSE rep;

	IF nt_fatt1 IS empty THEN
		dbms_output.put_line('la collezione è vuota');
	ELSE 
		FOR i IN nt_fatt1.FIRST..nt_fatt1.LAST LOOP
			IF nt_fatt1(i).fatturato_totale!=0 then
				dbms_output.put_line(nt_fatt1(i).store_id||' '||nt_fatt1(i).store_name
				||', fatturato totale: '||nt_fatt1(i).fatturato_totale);
				co_tot_fatturato:=co_tot_fatturato + nt_fatt1(i).fatturato_totale;
			ELSE 
				dbms_output.put_line('fatturato zero del negozio '||nt_fatt1(i).store_id);
			END IF;
		END LOOP;
		media:=co_tot_fatturato/nt_fatt1.count;
		dbms_output.put_line('la media di vendita dei negozi è: '||to_char(media));
	END IF;	
END;
/
