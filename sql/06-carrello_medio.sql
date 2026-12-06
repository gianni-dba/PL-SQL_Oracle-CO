/* 
Analisi del "Carrello Medio" e comportamento d'acquisto per Cliente

Il team Marketing vuole segmentare i clienti in fasce (PLATINUM, GOLD, STANDARD) in base al valore medio dei loro ordini completati
 e al numero di acquisti effettuati.
Estrae i clienti che abbiano almeno 2 ordini complete riportando il totale speso, il numero di ordini e il carrello medio 
per poi metterli in una collezione a cui aggiungere un etichetta (platinum, gold, standard) e stampare il riepilogo.
*/

SET serveroutput ON;

DECLARE 
CURSOR cur_rep IS 
WITH ordini_cliente AS (
SELECT od.customer_id, count(DISTINCT od.order_id) n_ordini, sum(oi.quantity*oi.unit_price) AS totale_speso
FROM orders od 
JOIN order_items oi ON od.ORDER_ID = oi.ORDER_ID
WHERE upper(od.ORDER_STATUS) ='COMPLETE'
GROUP BY od.customer_id 
HAVING count(DISTINCT od.order_id) >=2
)
SELECT oc.customer_id, oc.n_ordini, oc.totale_speso, 
round(oc.totale_speso/oc.n_ordini,2) AS spesa_media, CAST(NULL AS varchar2(20)) AS fascia
FROM ordini_cliente oc 
ORDER BY oc.customer_id ;
TYPE aa_report IS TABLE OF cur_rep%rowtype INDEX BY pls_integer; 
aa_clienti aa_report;

indice pls_integer;
platcnt pls_integer:=0;
goldcnt pls_integer:=0;
standardcnt pls_integer:=0;
BEGIN 
	OPEN cur_rep;
		FETCH cur_rep BULK COLLECT INTO aa_clienti ;		
		dbms_output.put_line(cur_rep%rowcount||' inseriti');
	CLOSE cur_rep;
	
	indice:=aa_clienti.FIRST;
	WHILE indice IS NOT NULL LOOP 
		IF aa_clienti(indice).spesa_media>300 THEN
			platcnt:=platcnt+1;
			aa_clienti(indice).fascia:='PLATINUM';
		ELSIF aa_clienti(indice).spesa_media>=150 THEN
			goldcnt:=goldcnt+1;
			aa_clienti(indice).fascia:='GOLD';
		ELSE
			standardcnt:=standardcnt+1;
			aa_clienti(indice).fascia:='STANDARD';
		END IF;
		dbms_output.put_line('cliente: '||aa_clienti(indice).customer_id||' ordini: '||aa_clienti(indice).n_ordini||' totale speso: '||
		aa_clienti(indice).totale_speso||' spesa media: '||aa_clienti(indice).spesa_media||', fascia: '||aa_clienti(indice).fascia);
		
		indice:=aa_clienti.next(indice);
	END LOOP;
	dbms_output.put_line('--- riepilogo clienti ---');
	dbms_output.put_line('platinum: '||platcnt||', gold: '||goldcnt||', standard: '||standardcnt);
END;
/
