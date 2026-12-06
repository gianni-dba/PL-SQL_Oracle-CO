/* Classifica prodotti più venduti 
Estrae i primi n prodotti venduti, classificandoli con dense_rank,ed attribuendo un etichetta a quelli sopra un certo prezzo; 
con procedura anonima il cui n. di prodotti, e prezzo da far stampare etichetta è passato via parametro
*/
SET serveroutput ON;

DECLARE 
    
    PROCEDURE report_max_n_venduti ( b IN PLS_INTEGER DEFAULT 10, prezzo_margine IN PLS_INTEGER DEFAULT 35
    ) IS

        CURSOR rep(n PLS_INTEGER) IS 
            WITH totale_prodotti_venduti AS (
                SELECT product_id, SUM(quantity) AS tot_venduto
                FROM order_items 
                GROUP BY product_id
            ),
            classifica_venduti AS (
                SELECT tpv.product_id, pr.product_name, pr.unit_price AS prezzo_listino, tot_venduto, 
                       DENSE_RANK() OVER (ORDER BY tot_venduto DESC) AS posizione
                FROM totale_prodotti_venduti tpv
                JOIN products pr ON pr.product_id = tpv.product_id  
                WHERE tot_venduto >= n
            )
            SELECT product_id, product_name, prezzo_listino, tot_venduto, posizione
            FROM classifica_venduti cv;

        TYPE nt_prodotti IS TABLE OF rep%ROWTYPE;
        nt_prod1 nt_prodotti;
        margine  VARCHAR2(15);
    BEGIN 
        OPEN rep(b);
        FETCH rep BULK COLLECT INTO nt_prod1;
        CLOSE rep;

        IF nt_prod1.COUNT = 0 THEN
            DBMS_OUTPUT.PUT_LINE('Nessun prodotto trovato con almeno ' || b || ' unità vendute.');
        ELSE
            FOR i IN nt_prod1.FIRST .. nt_prod1.LAST LOOP
                IF nt_prod1(i).prezzo_listino >= prezzo_margine THEN 
                    margine := '[MARGINE ALTO]';
                ELSE
                    margine := '';
                END IF;
                
                dbms_output.put_line(
                    nt_prod1(i).product_id || ' ' || nt_prod1(i).product_name || ', prezzo listino: ' || nt_prod1(i).prezzo_listino || 
                    ', venduti: ' || nt_prod1(i).tot_venduto || ', classifica: ' || nt_prod1(i).posizione || ' ' || margine
                );
            END LOOP;
        END IF;
    END report_max_n_venduti;

BEGIN 

    dbms_output.put_line('--- REPORT SOGLIA 30 ---');
    report_max_n_venduti(30, 35);
    dbms_output.new_line;
    dbms_output.put_line('--- REPORT DEFAULT ---');
    report_max_n_venduti();
END;
/
