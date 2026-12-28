# Riavviare solo i server della versione precedente

Dopo la pubblicazione, il creatore dell'esperienza personale può scegliere **Owner → Server → Update Old Servers → Confirm**. Il comando usa il place corrente e la versione più recente pubblicata. Non pubblica il progetto. Controllare il risultato nel pannello e in Server Management prima di ripetere una richiesta incerta.

## Configurazione una tantum

1. Creare una chiave Open Cloud dedicata, limitata a questa esperienza, con il permesso universe:write richiesto da [LaunchRestart](https://create.roblox.com/docs/cloud/reference/features/observability#Restarts_LaunchRestart). Tenerla separata dalla chiave di pubblicazione.
2. In Creator Hub, nelle impostazioni dell'esperienza, aggiungere il segreto ROBLOX_RESTART_KEY per il dominio apis.roblox.com. Abilitare Allow HTTP Requests nelle impostazioni di sicurezza. Non copiare la chiave nel codice, in chat o nei log.
3. Senza chiave, usare [Server Management](https://create.roblox.com/docs/projects/update-games) nel Creator Hub. Selezionare il place, Restart Servers, solo versioni obsolete e ritardo di un minuto. Evitare il riavvio immediato per ricevere la notifica programmata.

## Prova in beta privata al prossimo rilascio autorizzato

- La prima migrazione da v37 usa il comportamento della v37. Per verificare il nuovo avviso servono due versioni successive, con la prima già dotata del gestore. Studio blocca intenzionalmente la richiesta.
- Mantenere aperto un server vecchio e uno aggiornato. Solo quello vecchio deve ricevere il conto alla rovescia. Controllare anche un eventuale ingresso tardivo.
- Annotare denaro, forza, ritrovamenti, scie, Rebirth e ricompense. Lanciare e allenarsi durante il minuto. Verificare sulla nuova versione e dopo un secondo accesso che gli accrediti risultino una sola volta. Controllare i log per eventuali scritture ritardate.
- Nei 20 secondi finali si possono annullare gli scambi ma non avviarne di nuovi. A circa 6 secondi si conclude il lancio, si arresta l'allenamento e si richiede un salvataggio aggiuntivo. Restano attivi il salvataggio all'uscita e quello alla chiusura di ProfileStore. Lo stato temporaneo della scena viene ricreato.
- La [notifica Roblox](https://devforum.roblox.com/t/introducing-restart-notifications/4690885) può mancare e il trasferimento può iniziare dopo lo zero. I blocchi scadono dopo 15 secondi di ritardo. Il server non può rinviare la migrazione in attesa del DataStore.
