/*
Report "Prodotti Acquistati Insieme" (Cross-Selling)

Trova le coppie di prodotti più spesso acquistate insieme per elaborazione marketing, 
classifica e stampa le prime 10 coppie (pari merito inclusi) di prodotti venduti insieme.
*/
SET serveroutput ON;

DECLARE 
	CURSOR coppie IS 
	WITH coppie AS (
	SELECT oi1.product_id AS id_a, pr.product_name AS prodotto_a, oi2.product_id AS id_b, pr2.product_name AS prodotto_b, 
	count (*) coppie_vendute
	FROM order_items oi1 
	JOIN order_items oi2 ON oi1.order_id=oi2.order_id AND oi1.product_id<oi2.product_id
	JOIN products pr ON oi1.product_id=pr.product_id
	JOIN products pr2 ON oi2.product_id=pr2.product_id
	GROUP BY oi1.product_id, oi2.product_id, pr.product_name, pr2.product_name
	--ORDER BY coppie_vendute ASC, oi1.product_id, oi2.product_id
	), 
	classifica AS (
	SELECT id_a, prodotto_a, id_b, prodotto_b, coppie_vendute,
	RANK() OVER (ORDER BY coppie_vendute DESC) classifica_coppie_vendute
	FROM coppie)
	SELECT id_a, prodotto_a, id_b, prodotto_b, coppie_vendute, classifica_coppie_vendute
	FROM classifica
	WHERE classifica_coppie_vendute <=10;
	
	TYPE nt_coppie_vendute IS TABLE OF coppie%rowtype;
	nt_coppie1 nt_coppie_vendute;
	frequenza varchar2(5):='volte';
BEGIN 
	OPEN coppie;
	FETCH coppie BULK COLLECT INTO nt_coppie1;
	CLOSE coppie;
	
	IF nt_coppie1.count>0 THEN 
		FOR i IN nt_coppie1.FIRST..nt_coppie1.LAST LOOP 
			IF nt_coppie1(i).coppie_vendute=1 THEN 
				frequenza:='volta';
			ELSE 
				frequenza:='volte';
			END IF;
			dbms_output.put_line('prodotto a: '||nt_coppie1(i).prodotto_a||' + prodotto B: '||nt_coppie1(i).prodotto_b||' acquistati insieme '||
			nt_coppie1(i).coppie_vendute||' '||frequenza||', posizione classifica: '||nt_coppie1(i).classifica_coppie_vendute);
				
		END LOOP;
		ELSE 
		dbms_output.put_line('errore, non risultano coppie di prodotti venduti!');
	END IF;
END;
/	
