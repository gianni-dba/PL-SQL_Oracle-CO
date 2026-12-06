/*
Verifica integrità contabile tra ORDERS, ORDER_ITEMS e SHIPMENTS

Corregge anomalie di sincronizzazione in stato ordine (tabella orders), quando è completo, e stato spedizione ancora in viaggio o creata,
aggiornando order_status a spedito invece che completo.
 */
SET serveroutput ON;

DECLARE 
	CURSOR curs IS 
    SELECT od.order_id, od.order_status
    FROM orders od
    WHERE od.order_id IN (
        SELECT oi.order_id
        FROM order_items oi
        JOIN shipments s ON oi.shipment_id = s.shipment_id
        WHERE s.shipment_status IN ('CREATED', 'IN-TRANSIT')
    )
    AND od.order_status = 'COMPLETE'
    FOR UPDATE OF od.order_status;
	
TYPE nt_completi_incoerenti IS TABLE OF curs%rowtype;
	nt_com1 nt_completi_incoerenti;

BEGIN
	OPEN curs;
	FETCH curs BULK COLLECT INTO nt_com1;
	CLOSE curs;
	
	IF nt_com1.count>0 THEN
		forall i in nt_com1.FIRST..nt_com1.LAST 
			UPDATE ORDERS ord
			SET order_status='SHIPPED' 
			WHERE ord.order_id=nt_com1(i).order_id;
		FOR i IN nt_com1.FIRST..nt_com1.LAST loop
			dbms_output.put_line('aggiornato '||SQL%bulk_rowcount(i)||' record, ordine: '||nt_com1(i).order_id);
		END LOOP;
		dbms_output.put_line('aggiornati: '||SQL%rowcount||' record');
	END IF;
	
	ROLLBACK;
END;
/
