class_name Regole
## Il regolamento completo e illustrato, pagina per pagina, in due colonne senza barre di scorrimento.
## Blocchi: h titoletto, p testo, n nota, i icona e testo, c carte (altezza), m tessere (altezza),
## d immagine (percorso, altezza), t tabella.

const PAGINE := [
{"t": "Il viaggio in breve", "s": [
	["p", "Baghdad, circa 820 dopo Cristo: il Califfato abbaside è al suo massimo splendore. Siete esploratori, cartografi e astronomi che partono dalla città per [b]disegnare la mappa[/b] delle terre attorno, dei fiumi e dei mari, e del cielo."],
	["p", "Guidate la vostra [b]carovana[/b] di lavoratori e strumenti e tornate spesso alla [b]Casa della Sapienza[/b] per scrivere le vostre scoperte nel [b]Diario[/b]."],
	["h", "Come si vince"],
	["p", "Vince chi ha più [b]punti vittoria[/b] alla fine. I punti arrivano soprattutto dalle carte che mappano la Terra, l'Acqua e il Cielo, poi dalle Migliorie della carovana, dalle Ispirazioni e dalla maggioranza nelle tre Gilde."],
	["n", "La partita finisce quando qualcuno raggiunge l'ultima colonna del Diario: da lì ognuno fa ancora un turno."]],
 "d": [["c", ["terra_19", "acqua_17", "cielo_36", "abitanti_09"], 230],
	["p", "Da 1 a 4 giocatori, 60-90 minuti. In questa versione l'IA può prendere i posti liberi e c'è il solitario ufficiale contro l'Automa."],
	["i", "diario", "Il [b]Diario[/b] dà il ritmo: chi avanza prende premi e tessere, e chi arriva in fondo fa finire il viaggio."]]},
{"t": "Che cosa c'è sul tavolo", "s": [
	["i", "c_abitante", "[b]36 Abitanti[/b]: personaggi da mettere sotto le carte Terra e Acqua."],
	["i", "c_terra", "[b]36 carte Terra[/b]: Città (spazi per i dadi) e Panorami (vantaggi continui)."],
	["i", "c_acqua", "[b]36 carte Acqua[/b]: Porti (spazi per i dadi) e Mari aperti (premi immediati)."],
	["i", "c_cielo", "[b]36 carte Cielo[/b]: Sole, Luna, Pianeti, Comete e Stelle, che danno punti."],
	["i", "c_ispirazione", "[b]16 Ispirazioni[/b]: obiettivi che raddoppiano i punti di una carta Cielo."],
	["i", "u_tutte", "[b]62 Migliorie[/b] per la carovana: gialle (Terra), blu (Acqua), nere (Cielo), verdi (base) e 10 rosa (speciali)."]],
 "d": [["c", ["dorso_abitanti", "dorso_terra", "dorso_acqua", "dorso_cielo", "dorso_ispirazione"], 170],
	["i", "argento", "[b]Argento[/b] e [b]Provviste[/b] {provviste}: le due risorse. Non hanno limite."],
	["i", "inf_a", "[b]15 Influenze[/b] per giocatore, da mettere sulle carte o nelle Gilde."],
	["i", "recupera", "[b]Lavoratori[/b] gialli, blu e verdi. Ognuno parte con uno giallo e uno blu."],
	["i", "rinnova", "[b]5 dadi[/b] per giocatore: 3 in mano e 2 da guadagnare nel Diario."],
	["n", "Le 8 carte promozionali (con la stella bianca) si possono togliere prima di cominciare."]]},
{"t": "Preparazione", "s": [
	["p", "Il gioco prepara tutto da solo:"],
	["i", "1", "Il [b]tabellone[/b] in tre sezioni, con le cinque file di carte attorno: 4 scoperte per ogni mazzo."],
	["i", "2", "Le [b]10 tessere del Diario[/b] a caso sugli spazi vuoti del percorso e [b]4 lavoratori verdi[/b] lungo il percorso."],
	["i", "3", "Le [b]Migliorie[/b]: le 10 rosa, e una per giocatore di ogni tessera gialla, blu, nera e verde."],
	["i", "4", "Per ognuno: una [b]plancia[/b] a caso, 5 dadi (3 tirati, 2 di riserva), 15 Influenze, un segnalino all'inizio del Diario, un lavoratore giallo e uno blu."]],
 "d": [["h", "Che cosa si riceve"],
	["t", [["Turno", "{provviste}", "{argento}", "Gilde"], ["1º", "2", "3", "{inf_b}"], ["2º", "2", "3", "{inf_b} {inf_y}"], ["3º", "2", "3", "{inf_b} {inf_y} {inf_k}"], ["4º", "3", "3", "{inf_b} {inf_y} {inf_k}"]]],
	["n", "Il primo giocatore è estratto a sorte e si gioca in senso orario."],
	["d", "plance/plancia_0", 360]]},
{"t": "Il turno", "s": [
	["p", "Si gioca uno alla volta, finché qualcuno arriva in fondo al Diario. Nel tuo turno fai [b]una sola[/b] di queste tre cose:"],
	["i", "rinnova", "[b]Piazzare un dado[/b] sulla tua plancia o su una tua Città o un tuo Porto, e fare l'azione di quello spazio."],
	["i", "recupera", "[b]Piazzare un lavoratore[/b] su una carta scoperta attorno al tabellone, e fare l'azione stampata su quel lato del tabellone."],
	["i", "riposo", "[b]Riposare[/b]: riprendi tutti i dadi e, se ne avevi al massimo uno in mano, attivi i poteri di Riposo."]],
 "d": [["h", "Alla fine del turno"],
	["p", "Le file di carte si richiudono e si riempiono dal mazzo. Le carte prese lasciano un buco: le altre scivolano verso il buco, poi si scopre la nuova carta."],
	["i", "c_abitante", "Abitanti e Terra scivolano [b]verso destra[/b]: le nuove entrano a sinistra."],
	["i", "c_acqua", "Cielo e Acqua scivolano [b]verso sinistra[/b]: le nuove entrano a destra."],
	["i", "c_ispirazione", "Le Ispirazioni scivolano [b]verso il basso[/b]."],
	["n", "Lavoratori e Influenze restano sulle carte quando scivolano."]]},
{"t": "I tag", "s": [
	["p", "Le carte, la plancia e le Migliorie rosa portano dei [b]tag[/b]. Servono per avanzare nel Diario, attivano i Panorami e danno punti."],
	["h", "Tag di Terra e Acqua"],
	["i", "citta", "[b]Città[/b] e {vista} [b]Panorama[/b]: carte Terra."],
	["i", "porto", "[b]Porto[/b] e {mare} [b]Mare aperto[/b]: carte Acqua."],
	["i", "osservatorio", "[b]Osservatorio[/b] e {biblioteca} [b]Biblioteca[/b]: tag in più su alcune Città e alcuni Porti."],
	["h", "Tag del Cielo"],
	["i", "stelle", "[b]Stelle[/b], {pianeta} [b]Pianeta[/b], {sole} [b]Sole[/b], {luna} [b]Luna[/b], {cometa} [b]Cometa[/b]."]],
 "d": [["h", "I quattro tag principali"],
	["p", "Città, Panorama, Porto e Mare aperto danno punti in due modi a fine partita:"],
	["t", [["Tag", "2", "3", "4", "5", "6", "7+"], ["Punti", "2", "3", "5", "8", "12", "16"]]],
	["p", "Ogni tipo si conta da solo: con 0 o 1 tag non si fa niente, oltre 7 non si guadagna di più."],
	["p", "In più, [b]5 punti per ogni serie[/b] completa dei quattro tag diversi."],
	["n", "La plancia conta già come una Città, un Porto, un Osservatorio, una Biblioteca e una Stella."]]},
{"t": "L'Influenza", "s": [
	["h", "Sulle carte"],
	["i", "infcarta", "Puoi mettere 1 Influenza su una carta scoperta attorno al tabellone che non ne ha già."],
	["p", "Chi vuole [b]interagire[/b] con una carta dove c'è l'Influenza di un altro (prenderla, metterci o riprenderne un lavoratore) gli paga prima [b]1 Argento o 1 Provvista[/b]. Se non può pagare, non può usare quella carta."],
	["p", "L'Influenza resta sulla carta finché qualcuno la prende: allora torna al proprietario."]],
 "d": [["h", "Nelle Gilde"],
	["i", "inf_y", "Metti 1 Influenza nella Gilda di quel colore (il minareto sul tabellone)."],
	["i", "inf_a", "Il minareto a tre colori ti fa scegliere la Gilda."],
	["i", "sposta", "Sposta 1 Influenza da una Gilda a un'altra."],
	["p", "Alcuni effetti chiedono di [b]spendere[/b] Influenza da una Gilda: torna nella tua riserva."],
	["n", "Se devi mettere Influenza e non ne hai più in riserva, puoi spostarne una da una carta o da una Gilda."]]},
{"t": "Le tre Gilde", "s": [
	["p", "Ognuna ha un potere che si paga con la sua Influenza. Ogni potere si usa [b]al massimo una volta per turno[/b]."],
	["i", "inf_k", "[b]Scienza[/b] (nera): quando avanzi nel Diario, spendi 1 nera per fare [b]un passo in più[/b]."],
	["i", "inf_y", "[b]Commercio[/b] (gialla): spendi 1 gialla per [b]alzare o abbassare di 2[/b] i dadi che hai in mano (anche di 1 su due dadi diversi)."],
	["i", "inf_b", "[b]Esplorazione[/b] (blu): spendi 1 blu per avere [b]una nave[/b] per il dado che piazzi."]],
 "d": [["h", "La maggioranza"],
	["p", "A fine partita, chi ha [b]più Influenza[/b] in una Gilda guadagna [b]3 punti[/b]. Se c'è parità nessuno li prende."],
	["n", "In questa versione il gioco ti propone da solo la gialla e la blu quando servono per piazzare un dado, e ti chiede se vuoi il passo in più dopo ogni avanzamento nel Diario."],
	["d", "carte/cielo_21", 220]]},
{"t": "Il Diario", "s": [
	["i", "diario", "Ogni volta che [b]avanzi nel Diario[/b] sposti il tuo segnalino di uno spazio verso destra."],
	["p", "Gli spazi sono i fogli di carta, collegati da [b]macchie d'inchiostro[/b]. Per passare su una macchia devi avere quello che c'è scritto: per esempio 2 Città, o 1 Pianeta. Le prime due macchie non chiedono niente."],
	["p", "Alcune macchie chiedono di [b]spendere Influenza[/b]: se non ce l'hai, non passi."],
	["p", "Quando entri in uno spazio ne prendi subito l'effetto: la tessera del Diario o quello che c'è stampato. Le tessere restano lì e premiano tutti quelli che ci arrivano."]],
 "d": [["i", "recupera", "Il primo che entra in uno dei due spazi accanto a un [b]lavoratore verde[/b] lo prende."],
	["i", "nuovodado", "Due colonne danno un [b]nuovo dado[/b] dalla riserva (obbligatorio) e un'Ispirazione."],
	["i", "u_speciale", "Due colonne danno una [b]Miglioria rosa[/b] a scelta."],
	["p", "Lo stesso spazio può ospitare più segnalini, tranne i [b]5 spazi dell'ultima colonna[/b]: uno a testa."],
	["n", "Chi entra nell'ultima colonna fa scattare la fine: si finisce il giro e ognuno, compreso lui, fa ancora un turno."]]},
{"t": "Le carte Terra", "s": [
	["p", "Vanno alla [b]sinistra[/b] della tua plancia. I due tag principali sono Città e Panorama."],
	["i", "citta", "Le [b]Città[/b] danno nuovi spazi per i dadi. Alcune hanno anche un {osservatorio} Osservatorio (lavora con il Cielo e le Migliorie) o una {biblioteca} Biblioteca (aiuta ad avanzare nel Diario)."],
	["i", "vista", "I [b]Panorami[/b] danno un vantaggio continuo: ogni volta che guadagni una carta o una Miglioria con il tag indicato (per esempio una Città), ricevi il premio."],
	["p", "Molte carte Terra hanno anche un [b]effetto immediato[/b] a sinistra, sopra la banda blu col fulmine: lo prendi appena la carta entra nel tuo panorama."]],
 "d": [["c", ["terra_06", "terra_13", "terra_29"], 260],
	["p", "La Città in mezzo vuole un cammello e un telescopio: prendi una carta Cielo e 1 Influenza nera. Il Panorama a destra: ogni Città che guadagni ti dà 1 Argento."]]},
{"t": "Le carte Acqua", "s": [
	["p", "Vanno alla [b]destra[/b] della tua plancia. I tag principali sono Porto e Mare aperto."],
	["i", "porto", "I [b]Porti[/b] danno nuovi spazi per i dadi; qualcuno ha anche una Biblioteca."],
	["i", "mare", "I [b]Mari aperti[/b] danno un premio immediato, in basso."],
	["h", "I collegamenti"],
	["p", "Ai lati delle carte Acqua ci sono 4 [b]barre di collegamento[/b]. Quando aggiungi una carta Acqua, ogni suo fulmine sul lato sinistro che combacia con un premio sul lato destro della carta precedente (o del Porto della plancia) ti dà quel premio."]],
 "d": [["c", ["acqua_17", "acqua_00"], 280],
	["p", "Esempio: il Porto ha a destra 1 Argento (seconda barra) e 1 Provvista (terza). Il Mare aperto ha i fulmini sulla prima e sulla seconda barra: prendi solo l'Argento, più i 3 Argento del suo effetto."]]},
{"t": "Le carte Cielo", "s": [
	["p", "Vanno [b]sopra[/b] una tua carta Terra o Acqua che non ne ha già una: non ne puoi avere più delle tue carte Terra e Acqua. Costano Argento secondo la posizione: [b]3, 4, 4 o 5[/b]."],
	["i", "sole", "C'è un solo [b]Sole[/b] e una sola {luna} [b]Luna[/b]: 3 punti l'uno, ma 7 l'uno se li hai entrambi."],
	["i", "pianeta", "5 [b]Pianeti[/b]: 1 punto più 1 per ogni tag Pianeta che hai, compreso il suo."],
	["i", "cometa", "8 [b]Comete[/b]: 1-3 punti (il numero in alto), ma [b]4 l'una[/b] se hai più tag Cometa di ogni altro giocatore."],
	["i", "stelle", "21 [b]Stelle[/b]: punti per condizioni diverse (tag, Migliorie, Influenza nelle Gilde)."]],
 "d": [["c", ["cielo_36", "cielo_10", "cielo_04", "cielo_24"], 210],
	["p", "Anche le carte Cielo possono avere un effetto immediato, sotto la banda blu col fulmine a destra."],
	["n", "La Stella stampata sulla plancia dà 1 punto per ogni coppia di 1 Abitante e 1 Miglioria."]]},
{"t": "Le Ispirazioni", "s": [
	["p", "Le Ispirazioni si infilano [b]sopra una carta Cielo[/b] (o sopra la Stella della plancia) che non ne ha già una. Non danno tag e non costano niente, ma prenderle è raro."],
	["p", "Ognuna è un [b]obiettivo[/b]: se a fine partita lo hai raggiunto, [b]raddoppia i punti[/b] della carta Cielo sotto cui sta. Se no, nessun danno."],
	["h", "Scartarla"],
	["p", "Se non hai posto o non ti interessa, puoi sempre [b]scartarla[/b] e prendere invece l'effetto dello spazio lavoratore accanto a cui si trovava."]],
 "d": [["c", ["ispirazione_09", "ispirazione_16", "ispirazione_00"], 260],
	["p", "Esempio: questa Stella dà 1 punto per Panorama. Con l'Ispirazione dei 4 Panorami infilata sopra, se arrivi a 4 Panorami ne dà 2 per Panorama."]]},
{"t": "Gli Abitanti", "s": [
	["p", "Gli Abitanti si infilano [b]sotto una carta Terra o Acqua[/b] (anche la Città o il Porto della plancia) che ha almeno uno dei tag indicati accanto al nome. Uno solo per carta. Costano l'Argento in alto a sinistra (0-3)."],
	["i", "cammello", "[b]Banda marrone[/b]: vale quando piazzi un dado sulla carta sopra. Dà risorse (cammello, nave, piccione, telescopio) o un premio in più."],
	["i", "vista", "[b]Banda grigia[/b]: si aggiunge al premio del Panorama sopra, ogni volta che si attiva."],
	["i", "riposo", "[b]Banda blu[/b]: potere di Riposo. Questi vanno sotto i Mari aperti."]],
 "d": [["c", ["abitanti_15", "abitanti_04", "abitanti_00"], 260],
	["p", "Puoi usare il premio dell'Abitante prima o dopo l'azione della carta: per esempio la Contadina ti dà 1 Argento che puoi spendere subito."],
	["n", "I nomi degli Abitanti sono tradotti sulle carte originali: possono essere diversi da quelli dell'edizione italiana."]]},
{"t": "Prendere le carte", "s": [
	["p", "Di solito si prende una delle [b]4 carte scoperte[/b] della fila. Terra e Acqua non hanno costo proprio: costa l'azione. Il Cielo costa secondo la posizione, gli Abitanti il loro prezzo, le Ispirazioni niente."],
	["h", "Pescare tre carte"],
	["p", "Quando prendi una carta Terra o Acqua [b]con un dado[/b], puoi invece pescarne 3 dal mazzo e tenerne una: ti serve un [b]piccione[/b] disponibile oppure [b]1 Provvista[/b]. Le altre due vanno in fondo al mazzo."],
	["i", "pesca3", "Alcuni effetti fanno pescare 3 carte e tenerne 1 senza altre condizioni."]],
 "d": [["h", "Lavoratori sulle carte"],
	["p", "Se prendi una carta con dei lavoratori sopra, li prendi anche tu."],
	["h", "Regola importante"],
	["n", "A parte gli effetti immediati, i vantaggi di una carta non si possono usare [b]nel turno in cui la prendi[/b]: un Panorama non si attiva e un Abitante non lavora finché non arriva il turno dopo."],
	["c", ["dorso_terra", "dorso_acqua"], 200]]},
{"t": "Le Migliorie", "s": [
	["p", "Le Migliorie si mettono nella [b]carovana[/b], la pergamena in alto a sinistra della plancia: 6 colonne, una per faccia del dado, e 3 righe."],
	["p", "Non si sovrappongono e non escono dalla pergamena. Si possono [b]girare[/b] (quelle gialle e blu hanno due facce) ma [b]non ruotare[/b]. Una volta messe non si spostano più."],
	["p", "Molte caselle della carovana hanno un'icona stampata: quando la copri ne prendi subito il premio."],
	["h", "Prezzi"],
	["t", [["", "Costo"], ["{u_base} verde", "2 {argento}"], ["{u_terra} gialla", "3 {argento} o 2 {inf_y}"], ["{u_acqua} blu", "3 {argento} o 2 {inf_b}"], ["{u_cielo} nera", "3 {argento} o 2 {inf_k}"], ["{u_speciale} rosa", "gratis, ma rare"]]]],
 "d": [["m", ["y2", "b1", "k1", "g2", "p3"], 110],
	["i", "argento", "Lo [b]sconto[/b] vale per tutta l'azione del dado di quella colonna: 1 Argento o 1 Provvista in meno."],
	["i", "piumeno", "Le [b]frecce[/b] cambiano la faccia del dado prima di piazzarlo."],
	["p", "Le rosa portano un tag, che conta come quello delle carte (anche per i Panorami e i punti). Le Migliorie con un numero danno quei punti a fine partita."]]},
{"t": "Piazzare un dado", "s": [
	["p", "Metti uno dei dadi che hai in mano su uno spazio libero della tua plancia o di una tua Città o Porto. Un dado per volta, uno per spazio."],
	["p", "Lo spazio può chiedere delle [b]risorse[/b]: {cammello} cammello, {telescopio} telescopio, {nave} nave, {piccione} piccione. Se ne mostra più d'una, le vuole tutte."],
	["p", "Le risorse vengono dalla [b]carovana[/b] (la colonna del valore del dado), dall'Abitante sotto la carta e dalla Gilda blu (una nave)."],
	["i", "cammello", "All'inizio l'1 ha un cammello e il 6 un telescopio."]],
 "d": [["h", "Cambiare il dado"],
	["p", "Le frecce della carovana si possono [b]concatenare[/b]: un 1 che diventa 2 può diventare 3 se la colonna del 2 ha una freccia. Ma non si sommano: due frecce nella stessa colonna non spostano di 2."],
	["n", "I dadi non girano: un 1 non diventa 6 e un 6 non diventa 1."],
	["p", "Poi fai le azioni dello spazio nell'ordine che vuoi: prima i costi (a sinistra della freccia), poi i premi. Tutto è facoltativo."]]},
{"t": "Gli spazi della plancia", "s": [
	["p", "Ogni plancia ha sei spazi di partenza:"],
	["i", "cammello", "[b]Città[/b] (cammello): spendi 2 Provviste per una carta Terra e 1 Argento."],
	["i", "telescopio", "[b]Osservatorio[/b] (telescopio): una carta Cielo, oppure una Miglioria nera."],
	["i", "piccione", "[b]Biblioteca[/b] (piccione): avanza nel Diario, oppure riprendi un lavoratore e metti 1 Influenza in una Gilda."],
	["i", "c_abitante", "[b]Bazar[/b] (qualsiasi dado): un Abitante, oppure 2 Provviste."],
	["i", "u_base", "[b]Laboratorio[/b] (qualsiasi dado): una Miglioria verde, oppure 2 Argento."],
	["i", "nave", "[b]Porto[/b] (nave): spendi 2 Provviste per una carta Acqua."]],
 "d": [["d", "plance/plancia_1", 420], ["i", "rinnova", "[b]Rinnovare un dado[/b]: riprendi un dado da uno spazio già usato, lo tiri e torna in mano (lo spazio si libera). Oppure tiri di nuovo un dado che hai in mano."]]},
{"t": "Piazzare un lavoratore", "s": [
	["p", "Metti uno dei tuoi lavoratori su una carta scoperta attorno al tabellone (non sul Cielo) e fai l'azione stampata su quel lato del tabellone, accanto alla carta."],
	["t", [["Fila", "Lavoratori"], ["Abitanti", "1 verde"], ["Terra", "1 verde e 1 giallo"], ["Acqua", "1 verde e 1 blu"], ["Ispirazione", "1 verde, 1 giallo e 1 blu"]]],
	["p", "Si può mettere un lavoratore solo se si può fare almeno una parte dell'azione."],
	["n", "Una volta piazzati, i lavoratori sono di tutti: chiunque li può riprendere. Ma non puoi riprendere nello stesso turno il lavoratore che hai appena messo."]],
 "d": [["h", "Le azioni"],
	["p", "[b]Abitanti[/b]: Diario e 1 Provvista · Miglioria verde gratis · 1 Influenza in ogni Gilda · carta Cielo con 1 Argento di sconto."],
	["p", "[b]Terra[/b]: 3 Provviste per pescare 3 Terra e tenerne 1 · Miglioria gialla · 2 Argento e 1 gialla · Abitante e cambia un dado di 1."],
	["p", "[b]Acqua[/b]: rinnova un dado e cambia due volte un dado di 1 · 2 Provviste e 1 blu · Miglioria blu · 3 Provviste per pescare 3 Acqua e tenerne 1."],
	["p", "[b]Ispirazione[/b]: 2 Argento · 1 Argento e rinnova un dado · 1 Provvista e 1 Influenza a scelta · 2 Provviste."]]},
{"t": "Riposare", "s": [
	["p", "Se non puoi o non vuoi piazzare un dado o un lavoratore, riposi. Prima conta i dadi che hai in mano:"],
	["i", "riposo", "Con [b]nessun dado o uno solo[/b] attivi tutti i tuoi poteri di Riposo."],
	["p", "Con 2 o più dadi in mano non si attiva niente."],
	["p", "Poi riprendi tutti i dadi dal tuo panorama e li tiri; puoi tirare di nuovo anche quelli che avevi in mano."]],
 "d": [["p", "I poteri di Riposo sono quelli degli Abitanti con la banda blu. Ognuno ha quello sotto la plancia: [b]avanza nel Diario e prendi 1 Argento[/b]."],
	["c", ["abitanti_19", "abitanti_05"], 250],
	["n", "Riposando spesso con un dado solo in mano avanzi nel Diario quasi ogni volta."]]},
{"t": "Fine della partita e punti", "s": [
	["p", "Quando qualcuno raggiunge l'ultima colonna del Diario, si finisce il giro e ognuno, compreso chi l'ha raggiunta, fa un ultimo turno. Poi si contano i punti:"],
	["i", "1", "[b]Tag principali[/b] (Città, Panorama, Porto, Mare aperto), contando anche le Migliorie, più 5 punti per ogni serie dei quattro."],
	["i", "2", "[b]Carte Cielo[/b] e Ispirazioni raggiunte (che raddoppiano)."],
	["i", "3", "[b]Carovana[/b]: i punti stampati sulle Migliorie."],
	["i", "4", "[b]Gilde[/b]: 3 punti a chi ha la maggioranza in ognuna."]],
 "d": [["h", "Parità"],
	["p", "A parità vince chi ha più Influenza nella Gilda della Scienza; poi del Commercio; poi dell'Esplorazione. Se ancora pari, si divide la vittoria."],
	["n", "Il pulsante Punti in alto mostra in ogni momento quanto varrebbe la partita se finisse adesso."]]},
{"t": "Il solitario: l'Automa", "s": [
	["p", "Nel menu, contro [b]un solo avversario[/b], puoi scegliere [b]Automa del solitario[/b]: è l'avversario delle regole ufficiali, l'[b]IA Spaziale[/b], che gioca con le carte Piano e la sua plancia. Tu giochi esattamente come al solito."],
	["i", "1", "L'Automa gioca [b]sempre per secondo[/b]. Non ha dadi, Argento né Provviste; parte con un lavoratore giallo e uno blu e con 1 Influenza nella Gilda gialla e 1 in quella blu. La sua Influenza non finisce mai."],
	["i", "2", "Nel suo turno [b]scopre una carta Piano[/b]: sposta il segnalino sul suo tracciato di tanti spazi quanto l'Argento della carta, poi fa la [b]prima azione[/b] se può (ha l'Influenza da spendere o il lavoratore giusto), altrimenti la [b]seconda[/b]."],
	["i", "3", "Quando ha davanti [b]3 Piani rossi o 3 blu[/b], al turno dopo [b]riposa[/b]: Cometa se l'ultima carta la mostra, poi una carta Cielo (il suo Focus), poi Diario. Infine rimescola i Piani."],
	["n", "Ignora tutti i costi e i requisiti del Diario, e non usa le icone delle carte e delle Migliorie che prende."]],
 "d": [["d", "automa", 330],
	["c", ["piani_00", "piani_03"], 150],
	["p", "In alto sulla plancia: dove tu avresti un nuovo dado prende una Miglioria, dove rinnoveresti un dado riprende un lavoratore, dove alzeresti o abbasseresti un dado mette Influenza su una carta, e ogni Argento o Provvista sposta di uno il suo segnalino."]]},
{"t": "Le scelte dell'Automa", "s": [
	["h", "Colore e valore"],
	["p", "Lo spazio del segnalino dà un [b]colore[/b]: verde (Abitanti), nero (Cielo), blu (Acqua), giallo (Terra). Se quel colore non gli serve, passa al successivo in senso orario."],
	["p", "La somma dell'Argento delle [b]ultime 2 carte Piano[/b] dà un [b]valore[/b] da 0 a 4: con 0 o 1 sceglie la carta più vicina al centro del tabellone, poi sempre più verso l'esterno (con 3 e 4 torna verso il centro, se la carta non c'è)."],
	["p", "Per l'Ispirazione guarda la riga del segnalino: in alto la 2ª carta, al centro la 3ª, in basso la 4ª."],
	["h", "La tua Influenza"],
	["p", "Se l'Automa vuole una carta con la tua Influenza, il gioco ti chiede: [b]lasciar fare[/b] e prendere 1 Argento o 1 Provvista, oppure [b]negargliela[/b] pagando 1 Argento o 1 Provvista (va alla carta successiva). Se tu prendi una carta con la sua Influenza, paghi come sempre e il suo segnalino avanza di uno."]],
 "d": [["h", "Diario"],
	["p", "Se i suoi Piani scoperti sono in maggioranza blu prende la strada più in alto, se rossi la più in basso (a parità decide l'ultimo). Nell'ultima colonna non prende mai quella di mezzo e in fondo prende una Miglioria rosa."],
	["p", "Prima di avanzare guarda dove sei tu: se è indietro spende 1 Influenza nera per un passo in più, se è alla pari 2, se è avanti 3."],
	["h", "Punti dell'Automa"],
	["t", [["Carte", "PV"], ["Abitante", "1"], ["Terra o Acqua", "2"], ["Cielo", "3"], ["Ispirazione", "4"]]],
	["p", "Più i punti delle Migliorie della sua carovana (verde 1, gialla e blu 2, nera 3, rosa 4) e le maggioranze nelle Gilde. Le sue Comete contano solo per la tua maggioranza."]]},
{"t": "Le icone", "s": [
	["i", "argento", "Argento"], ["i", "provviste", "Provviste"], ["i", "diario", "Avanza nel Diario"], ["i", "rinnova", "Rinnova un dado"], ["i", "piumeno", "Alza o abbassa un dado di 1"],
	["i", "nuovodado", "Un nuovo dado dalla riserva"], ["i", "recupera", "Riprendi un lavoratore da una carta"], ["i", "infcarta", "Influenza su una carta"], ["i", "sposta", "Sposta 1 Influenza fra le Gilde"]],
 "d": [["i", "c_abitante", "Prendi un Abitante (con la X rossa: gratis)"], ["i", "c_terra", "Prendi una carta Terra"], ["i", "c_acqua", "Prendi una carta Acqua"], ["i", "c_cielo", "Prendi una carta Cielo"],
	["i", "c_ispirazione", "Prendi un'Ispirazione"], ["i", "pesca3", "Pesca 3 carte, tienine 1"], ["i", "u_tutte", "Una Miglioria qualsiasi"], ["i", "u_speciale", "Una Miglioria rosa"], ["i", "riposo", "Potere di Riposo (con 0 o 1 dado in mano)"]]},
{"t": "Questa versione", "s": [
	["h", "Modi di gioco"],
	["p", "[b]Nuova partita[/b]: ci sono già tutti e quattro i posti. Per ognuno scegli [b]Giocatore[/b] (con il suo nome), [b]IA[/b] (Facile, Esperto o Maestro), [b]Automa[/b] (il solitario ufficiale, solo contro di te) o [b]Nessuno[/b]."],
	["p", "Se ci sono altri giocatori scegli dove giocano: [b]qui, a turno[/b] sullo stesso schermo, [b]sulla TV[/b] (lo schermo fa da tavolo e tutti usano il telefono con il codice QR) oppure [b]online da casa[/b] (ognuno con il gioco completo e un codice di 4 lettere)."],
	["p", "Il pulsante sopra il panorama ingrandisce il tabellone o il panorama; il gioco lo fa anche da solo, secondo dove devi toccare."],
	["p", "La partita contro l'IA si salva da sola: dal menu si riprende con Riprendi la partita."]],
 "d": [["h", "Scelte e limiti"],
	["n", "Delle quattro plance dell'Automa c'era solo l'IA Spaziale (ricavata dal regolamento): le altre tre (Migliorie, Abitanti, Diario) non sono disponibili."],
	["p", "Il tabellone usa sempre lo stesso lato di ogni sezione. Le Ispirazioni infilate nel Cielo si scelgono, le carte Cielo si mettono da sole sopra le carte Terra e Acqua."],
	["p", "La Gilda gialla si usa sul dado che piazzi. Il mazzo vuoto non si rimescola."],
	["p", "Wayfarers of the South Tigris è di Shem Phillips e S J Macdonald, illustrato da Mihajlo Dimitrievski, edito da Garphill Games (in Italia da Fever Games come Viandanti a Sud del Tigri). Versione amatoriale e non ufficiale."]]},
]

static var _alte := {}

static func apri(main: Control, strato: Control, dim: Vector2, pag: int, vai: Callable, chiudi: Callable) -> void:
	UI.svuota(strato)
	var c := ColorRect.new()
	c.color = Color(0, 0, 0, .6)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	strato.add_child(c)
	var W := dim.x
	var H := dim.y
	var f := Panel.new()
	f.add_theme_stylebox_override("panel", UI.foglio(18, 0))
	UI.metti(c, f, Rect2(16, 12, W - 32, H - 24))
	pag = clampi(pag, 0, PAGINE.size() - 1)
	var iw := 360.0
	var h := (H - 70) / PAGINE.size()
	for q in PAGINE.size():
		var b := UI.bottone_carta(PAGINE[q].t, func(): vai.call(q), iw - 20, int(clampf(h * .5, 15, 22)), q == pag)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.add_theme_font_override("font", UI.font_testo)
		b.add_theme_stylebox_override("normal", UI.riquadro(UI.TURCHESE if q == pag else Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 8, 6))
		b.add_theme_stylebox_override("hover", UI.riquadro(UI.TURCHESE if q == pag else Color(UI.TERRACOTTA, .18), Color(0, 0, 0, 0), 0, 8, 6))
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size.y = h - 3
		UI.metti(f, b, Rect2(20, 22 + q * h, iw - 20, h - 3))
	var x := iw + 40
	var w := W - 32 - x - 36
	var pg: Dictionary = PAGINE[pag]
	var tit := UI.titolo(pg.t, 52, UI.TERRACOTTA)
	tit.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	UI.metti(f, tit, Rect2(x, 16, w - 220, 72))
	UI.metti(f, UI.bottone("Chiudi", chiudi, 180, 26), Rect2(x + w - 180, 22, 180, 60))
	var cw := (w - 44) / 2
	var hd := H - 24 - 112 - 92
	# testo il più grande possibile, uguale nelle due colonne: la pagina sta tutta nello schermo
	var px := 34
	var sc := 1.4
	while px > 15 and maxf(misura(pg.s, cw, px, sc), misura(pg.d, cw, px, sc)) > hd:
		if sc > .7 and sc * 24 > px - 4:
			sc -= .06
		else:
			px -= 1
	misura(pg.s, cw, px, sc, f, Vector2(x, 104))
	misura(pg.d, cw, px, sc, f, Vector2(x + cw + 44, 104))
	var by := H - 24 - 80
	if pag > 0:
		UI.metti(f, UI.bottone_carta("Indietro", func(): vai.call(pag - 1), 190, 24), Rect2(x, by, 190, 60))
	var np := UI.testo("%d di %d" % [pag + 1, PAGINE.size()], 24, UI.GRIGIO)
	np.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.metti(f, np, Rect2(x + w / 2 - 100, by, 200, 60))
	if pag < PAGINE.size() - 1:
		UI.metti(f, UI.bottone_carta("Avanti", func(): vai.call(pag + 1), 190, 24), Rect2(x + w - 190, by, 190, 60))

static func misura(blocchi: Array, w: float, px: int, sc: float, p: Control = null, o := Vector2.ZERO) -> float:
	var y := 0.0
	for b in blocchi:
		match b[0]:
			"h":
				if p:
					var t := UI.titolo(b[1], int(px * 1.2), UI.TERRACOTTA.darkened(.05))
					t.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
					UI.metti(p, t, Rect2(o.x, o.y + y, w, px * 1.6))
				y += px * 1.7
			"p", "n":
				var mg := 16.0 if b[0] == "n" else 0.0
				var h := alto(b[1], w - mg * 2, px)
				if p:
					if b[0] == "n":
						var q := Panel.new()
						q.mouse_filter = Control.MOUSE_FILTER_IGNORE
						q.add_theme_stylebox_override("panel", UI.riquadro(Color(UI.TURCHESE, .12), Color(UI.TURCHESE, .55), 2, 12, 0))
						UI.metti(p, q, Rect2(o.x, o.y + y, w, h + 18))
					UI.metti(p, UI.ricco(b[1], w - mg * 2, px, UI.INCHIOSTRO, UI.font_lettura), Rect2(o.x + mg, o.y + y + (9 if b[0] == "n" else 0), w - mg * 2, h))
				y += h + (30 if b[0] == "n" else 10)
			"i":
				var ic := px * 1.7
				var h := maxf(alto(b[2], w - ic - 14, px), ic)
				if p:
					if b[1].is_valid_int():
						var n := UI.testo(b[1], int(px * 1.1), UI.CARTA, UI.font_grasso)
						n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
						var fondo := Panel.new()
						fondo.add_theme_stylebox_override("panel", UI.riquadro(UI.TERRACOTTA, UI.ORO, 2, int(ic / 2), 0))
						UI.metti(p, fondo, Rect2(o.x, o.y + y, ic, ic))
						UI.metti(fondo, n, Rect2(0, 0, ic, ic))
					else:
						UI.metti(p, UI.quadro(UI.icona(b[1]), Vector2(ic, ic)), Rect2(o.x, o.y + y, ic, ic))
					var ht := alto(b[2], w - ic - 14, px)
					UI.metti(p, UI.ricco(b[2], w - ic - 14, px, UI.INCHIOSTRO, UI.font_lettura), Rect2(o.x + ic + 14, o.y + y + (0 if ht > ic else (ic - ht) / 2), w - ic - 14, h))
				y += h + 10
			"c", "m":
				var hc: float = b[2] * sc
				var larg := 0.0
				var tex := []
				for id in b[1]:
					var t: Texture2D
					if b[0] == "m":
						t = UI.tessera(id)
					else:
						t = UI.dorso(id.substr(6)) if id.begins_with("dorso_") else UI.carta(id)
					tex.append(t)
					larg += hc * t.get_width() / t.get_height() + 12
				if larg - 12 > w:
					hc *= w / (larg - 12)
				if p:
					var x := 0.0
					for t in tex:
						var cw: float = hc * t.get_width() / t.get_height()
						var q := UI.quadro(t, Vector2(cw, hc))
						q.position = o + Vector2(x, y)
						p.add_child(q)
						x += cw + 12
				y += hc + 14
			"t":
				var rh := px * 1.6
				if p:
					for q in b[1].size():
						var L: Array = b[1][q]
						var lw := w / L.size()
						var fo := Panel.new()
						fo.mouse_filter = Control.MOUSE_FILTER_IGNORE
						fo.add_theme_stylebox_override("panel", UI.riquadro(Color(UI.SABBIA, .35 if q % 2 == 0 else .12), Color(0, 0, 0, 0), 0, 4, 0))
						UI.metti(p, fo, Rect2(o.x, o.y + y + q * rh, w, rh))
						for z in L.size():
							UI.metti(p, UI.ricco("[center]" + (("[b]" + L[z] + "[/b]") if q == 0 else L[z]) + "[/center]", lw, px, UI.INCHIOSTRO, UI.font_lettura), Rect2(o.x + z * lw, o.y + y + q * rh + px * .12, lw, rh))
				y += rh * b[1].size() + 12
			"d":
				var t := UI.img("%s.webp" % b[1])
				var hd: float = b[2] * sc
				if t and t.get_width() * hd / t.get_height() > w:
					hd = w * t.get_height() / t.get_width()
				if p:
					UI.metti(p, UI.quadro(t, Vector2(w, hd)), Rect2(o.x, o.y + y, w, hd))
				y += hd + 12
	return y

static func alto(t: String, w: float, px: int) -> float:
	var k := "%s|%d|%d" % [t, w, px]
	if not _alte.has(k):
		var s := t.replace("[b]", "").replace("[/b]", "").replace("[i]", "").replace("[/i]", "")
		var re := RegEx.new()
		re.compile("\\{[a-z_0-9]+\\}")
		s = re.sub(s, "MMM", true)
		UI.prepara()
		_alte[k] = UI.font_lettura.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, w * .94, px).y * 1.05 + 2
	return _alte[k]
