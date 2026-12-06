/*
Popolamento massivo tabella riepilogo clienti VIP (FORALL)

Estrae tutti i clienti che hanno speso più di 1000 negli ordini completi e li inserisce nella tabella co_clienti_vip

*/
SET serveroutput ON;

DECLARE
    CURSOR cli IS 
    SELECT od.customer_id, cs.full_name, sum(quantity*unit_price) speso_cliente
    FROM orders od 
    JOIN order_items oi ON od.ORDER_ID = oi.ORDER_ID
    JOIN customers cs ON cs.customer_id = od.customer_id
    WHERE order_status='COMPLETE'
    GROUP BY od.customer_id, cs.full_name
    HAVING sum(quantity*unit_price)>1000
    ORDER BY speso_cliente DESC ;
    
    TYPE nt_speso_clienti IS TABLE OF cli%rowtype;
    nt_clienti nt_speso_clienti;
    l_limite constant pls_integer:=20;
    
    e_bulk_errors EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_bulk_errors, -24381);
BEGIN
	OPEN cli;
	loop
	FETCH cli BULK COLLECT INTO nt_clienti LIMIT l_limite;
	EXIT WHEN nt_clienti.count=0;
    --dbms_output.put_line('conteggio: '||nt_clienti.count);
	begin
		FORALL i IN nt_clienti.FIRST..nt_clienti.LAST SAVE EXCEPTIONS 
			MERGE INTO co_clienti_vip dst USING DUAL ON (dst.customer_id = nt_clienti(i).customer_id)
			WHEN MATCHED THEN UPDATE SET dst.totale_speso = nt_clienti(i).speso_cliente, dst.data_aggiornamento = SYSDATE
			WHEN NOT MATCHED THEN INSERT (customer_id, full_name, totale_speso, data_aggiornamento) VALUES 
    		(nt_clienti(i).customer_id, nt_clienti(i).full_name, nt_clienti(i).speso_cliente, SYSDATE);
        	/*
    		for j in nt_clienti.first..nt_clienti.last loop
                    dbms_output.put_line(SQL%bulk_rowcount(j) ||' riga inserita');
        	end loop;
        	*/
    		dbms_output.put_line(SQL%rowcount||' righe inserite');
			EXCEPTION
		   		WHEN e_bulk_errors THEN
		      		FOR j IN 1..SQL%BULK_EXCEPTIONS.COUNT LOOP
		         		DBMS_OUTPUT.PUT_LINE('Error Index: ' ||SQL%BULK_EXCEPTIONS(j).ERROR_INDEX || ' Error Code: ' 
                        ||SQLERRM(-SQL%BULK_EXCEPTIONS(j).ERROR_CODE) ||sysdate);
					END LOOP;        
	END;
	
  COMMIT;
	END LOOP;
  CLOSE cli;
END;
/
