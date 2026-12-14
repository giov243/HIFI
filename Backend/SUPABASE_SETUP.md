# Configurazione Database Gratuito con Supabase (5 minuti)

Questa guida spiega come collegare **HIFI** al piano **100% gratuito di Supabase (PostgreSQL)** per avere:
- **Guide, step, fonti ufficiali e luoghi della Mappa sempre aggiornabili da browser** senza ripubblicare l'app.
- **Community reale condivisa tra tutti gli studenti** (post, risposte, voti "Utile" e segnalazioni moderazione).
- **Funzionamento 100% Offline-First**: i dati vengono salvati in cache locale sull'iPhone, mentre Wallet e documenti personali restano **sempre e solo cifrati sul dispositivo** (massima privacy / GDPR).

---

## Perché Supabase Free Tier (invece di Firebase Spark)?
- **500 MB** di vero database relazionale PostgreSQL (perfetto per `Procedure → Step → Fonti → Luoghi` e `Post → Risposte`).
- **Richieste API illimitate** e fino a **50.000 utenti attivi/mese** sul piano gratuito (nessuna carta di credito richiesta).
- **Supabase Studio**: interfaccia tabellare tipo foglio di calcolo per aggiornare uno step o aggiungere una guida in pochi secondi senza scrivere codice.
- **Zero dipendenze esterne in Xcode**: l'app comunica direttamente con la REST API di Supabase usando `URLSession` nativo di iOS.

---

## Procedura di attivazione

### Passo 1 — Crea il progetto gratuito su Supabase
1. Vai su [supabase.com](https://supabase.com) e crea un account gratuito (con GitHub o email).
2. Clicca **New Project**, scegli un nome (es. `hifi-app`), una password per il database e la regione **Europe (Frankfurt / Milan / Paris)**.
3. Attendi ~1 minuto che il progetto sia pronto.

### Passo 2 — Crea le tabelle e le regole di sicurezza (RLS)
1. Nel menu laterale di Supabase apri **SQL Editor** → **New query**.
2. Copia e incolla l'intero contenuto di [supabase_schema.sql](supabase_schema.sql) e clicca **Run**.
3. Apri una nuova query, copia e incolla [supabase_seed.sql](supabase_seed.sql) e clicca **Run**.

### Passo 3 — Collega l'app iOS
1. In Supabase apri **Project Settings** → **API**.
2. Copia:
   - **Project URL** (es. `https://xyzcompany.supabase.co`)
   - **anon / public key** (chiave pubblica sicura da usare sul client grazie alle policy RLS).
3. Puoi inserirle in **due modi**:
   - **Per tutto il team / build definitiva**: incolla URL e chiave in `XcodeProject/HIFI/Services/BackendConfig.swift` nelle costanti `defaultSupabaseURL` e `defaultSupabaseAnonKey`.
   - **Per test rapidi senza ricompilare**: apri l'app → **Home** → icona **Ingranaggio (Profile & Settings)** → sezione **Cloud Sync (Supabase)** → inserisci URL e Anon Key → tocca **Save & Sync Now**.

---

## Come aggiornare guide, step e luoghi in tempo reale
1. Apri **Table Editor** in Supabase Studio.
2. Modifica una riga in `procedures`, `procedure_steps`, `official_sources` o `places` (oppure aggiungi una nuova procedura).
3. Il trigger SQL `bump_catalog_version()` incrementa automaticamente il numero di versione in `catalog_metadata`.
4. Alla prossima apertura dell'app (o al pull-to-refresh in Guides / Map / Settings), tutti gli iPhone scaricano automaticamente i nuovi dati e aggiornano la cache offline **senza toccare i progressi già completati dagli studenti**!

> **Regola d'oro**: quando modifichi uno step esistente in `procedure_steps`, **non cambiare il suo `id`** (es. `tax-code-1`), così gli studenti che lo hanno già completato mantengono la spunta verde.

---

## Nota per il rilascio sull'App Store
Prima della pubblicazione pubblica su App Store, abilita **Sign in with Apple** in **Supabase → Authentication → Providers** e aggiorna le policy RLS di `community_posts` e `community_replies` per richiedere `auth.role() = 'authenticated'`. La tabella `community_reports` e il pulsante **Report / Hide** nell'app sono già pronti per la App Store Guideline 1.2.
