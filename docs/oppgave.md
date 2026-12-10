# Oppgaver i aap-oppgave

`aap-oppgave` lagrer oppgaver som oppstår fra avklaringsbehov i behandlingsflyt og postmottak. Tjenesten mottar oppdateringer og gir saksbehandlere oppgavelister, plukking og reservasjon. En postmottaksoppgave her er **ikke** en Gosys-oppgave. Postmottak bruker en egen Gosys-integrasjon for fordelings- og journalføringsoppgaver. Se [aap-oppgave](https://github.com/navikt/aap-oppgave/blob/main/README.md) og [Gosys-klienten i postmottak](https://github.com/navikt/aap-postmottak-backend/blob/main/klienter/src/main/kotlin/no/nav/aap/postmottak/klient/gosysoppgave/GosysOppgaveKlient.kt).

Dette dokumentet viser hovedløpet for oppgaver fra behandlingsflyt og postmottak. Tjenesten har også ruter for blant annet tilbakekreving og påminnelser, men de er ikke beskrevet her. [Postmottaks dokumentflyt](postmottak.md) forklarer når postmottak stopper for avklaring.

## Fra behandling til arbeidsliste

```mermaid
flowchart LR
    flyt["aap-behandlingsflyt<br/>Stoppet behandling"] -->|"POST /oppdater-oppgaver"| api["aap-oppgave<br/>Oppdateringsruter"]
    mottak["aap-postmottak-backend<br/>Stoppet behandling"] -->|"POST /oppdater-postmottak-oppgaver"| api
    api --> mapping["Mapping<br/>Felles OppgaveOppdatering"]
    mapping --> service["OppdaterOppgaveService<br/>Avstem aktivt behov"]
    service -->|"Opprett, oppdater eller avslutt"| db[("Oppgavedatabase")]
    db -->|"Filtrert liste"| liste["Saksbehandlers oppgaveliste"]
    liste -->|"Plukk og reserver"| plukk["Tilgangskontroll og oppgavevalg"]
    plukk -->|"Tilgang til behandling eller journalpost"| tilgang["aap-tilgang"]
    service -.->|"Statushendelser via jobb"| statistikk["aap-statistikk"]
```

Pilene fra behandlingsflyt og postmottak viser HTTP-kall med tjenestetoken, ikke Kafka-hendelser. Endringer i oppgaver sendes videre til statistikk via egne jobber. Kilder: [oppdateringsruter](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/oppdater/OppdaterOppgaveAPI.kt), [tjenesten](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/oppdater/OppdaterOppgaveService.kt) og [statistikkjobben](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/prosessering/StatistikkHendelseJobb.kt).

## To kilder til oppgaveoppdateringer

| Avsender | Mottak i aap-oppgave | Viktigste forskjell |
|---|---|---|
| `aap-behandlingsflyt` | `POST /oppdater-oppgaver` | Sender saksnummer, behandlingsreferanse, aktivt avklaringsbehov, status og flere opplysninger om behandling og reservasjon. |
| `aap-postmottak-backend` | `POST /oppdater-postmottak-oppgaver` | Sender journalpostreferanse, personident, behandlingsreferanse, behandlingstype, status og avklaringsbehov. Sender ikke saksnummer. |

Begge rutene er applikasjonskall. De krever hver sin applikasjonsrolle og operasjonen `SAKSBEHANDLE`; rutene ligger under Entra ID-autentisering. Dette beskriver konfigurasjon i kode, ikke en kontroll av deployerte tillatelser. Se [OppdaterOppgaveAPI](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/oppdater/OppdaterOppgaveAPI.kt), [App.kt](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/server/App.kt), [behandlingsflyt-kontrakten](https://github.com/navikt/aap-behandlingsflyt/blob/main/kontrakt/src/main/kotlin/no/nav/aap/behandlingsflyt/kontrakt/hendelse/BehandlingFlytStoppetHendelse.kt) og [postmottak-kontrakten](https://github.com/navikt/aap-postmottak-backend/blob/main/kontrakt/src/main/kotlin/no/nav/aap/postmottak/kontrakt/hendelse/DokumentflytStoppetHendelse.kt).

Mappingene gjør begge kontraktene om til `OppgaveOppdatering`. I postmottak-mappingen blir `saksnummer` satt til `null`, og `journalpostId` beholdes. Ventebehov filtreres ut av oppgavens avklaringsbehov, men brukes separat til ventefrist og venteårsak. Postmottaksstatusene `IVERKSETTES` og `AVSLUTTET` regnes som avsluttet behandling i denne mappingen; behandlingsflyt-kontrakten mappes med egne statusregler. Se [PostmottakMapping](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/oppdater/hendelse/PostmottakMapping.kt) og [BehandlingsflytMapping](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/oppdater/hendelse/BehandlingsflytMapping.kt).

Det betyr ikke at enhver journalpost gir en oppgave i `aap-oppgave`. Det er oppdateringer fra behandlinger med avklaringsbehov som styrer hvilke oppgaver tjenesten oppretter og avslutter. Postmottaks Gosys-oppgaver følger et annet løp. Se [hendelsestjenesten i postmottak](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/hendelse/avløp/BehandlingHendelseServiceImpl.kt) og [Gosys-klienten](https://github.com/navikt/aap-postmottak-backend/blob/main/klienter/src/main/kotlin/no/nav/aap/postmottak/klient/gosysoppgave/GosysOppgaveKlient.kt).

## Hvordan oppgaver avstemmes

`OppdaterOppgaveService` finner eksisterende oppgaver for behandlingsreferansen. Når behandlingen er lukket, avslutter tjenesten oppgavene. For en åpen behandling avslutter tjenesten oppgaver som ikke svarer til aktivt avklaringsbehov og oppretter eller oppdaterer oppgaven for det aktive behovet:

```kotlin
// Utdrag fra oppdaterOppgaver: eksisterende oppgaver knyttes til behovskode.
avslutteOppgaver(oppgaveMap.filterKeys { it != åpentAvklaringsbehov?.avklaringsbehovKode }.values.toList())
if (åpentAvklaringsbehov != null) {
    val eksisterendeOppgave = oppgaveMap[åpentAvklaringsbehov.avklaringsbehovKode]
    if (eksisterendeOppgave == null) {
        opprettNyOppgaveForAvklaringsbehov(oppgaveOppdatering, åpentAvklaringsbehov)
    } else {
        oppdaterEksistendeOppgave(oppgaveOppdatering, eksisterendeOppgave, åpentAvklaringsbehov)
    }
}
```

Utdraget viser avstemmingen, ikke hele funksjonen. Den kontrollerer også tilstanden etter oppdateringen. Se [OppdaterOppgaveService](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/oppdater/OppdaterOppgaveService.kt#L77-L137). Ventebehov blir ikke selvstendige oppgaver, selv om et aktivt ventebehov kan sette oppgaven på vent. Oppgavens enhet og køtilknytning beregnes fra øvrige opplysninger.

## Oppgaveinformasjon

`Oppgave` lagrer personident, behandlingsreferanse, behovskode og status. Den kan også ha saksnummer, journalpostreferanse, enhet, ventefrist, reservasjon og opplysninger om skjerming. Postmottaksoppgaver kan mangle saksnummer; modellen krever da at journalpostreferansen finnes. Tjenesten kan forsøke å utlede saksnummer fra tidligere oppgaver på samme person. Se [Oppgave](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/Oppgave.kt), [OppdaterOppgaveService](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/oppdater/OppdaterOppgaveService.kt) og [databasemigreringen](https://github.com/navikt/aap-oppgave/blob/main/dbflyway/src/main/resources/flyway/V1.3__Ny_unique_index_oppgave.sql).

| Informasjon | Hvorfor den brukes |
|---|---|
| Behandlingsreferanse og avklaringsbehovskode | Knytter en oppgave til behovet som skal løses; den aktive koden styrer hvilken oppgave som fortsatt er åpen. |
| Saksnummer eller journalpostreferanse | Knytter oppgaven til en sak eller journalpost. Postmottak sender journalpostreferanse uten saksnummer. |
| Enhet og oppfølgingsenhet | Styrer hvilken kø oppgaven vises i. Oppfølgingsenhet prioriteres når den er satt. |
| Status, ventefrist og reservasjon | Styrer om oppgaven er åpen, på vent eller reservert til en saksbehandler. |
| Skjerming og fortrolig adresse | Brukes ved visning og tilgangskontroll. |

## Databasemodell for oppgaver og filtre

Diagrammene nedenfor viser alle 20 tabellene og 172 kolonnene i `docs/oppgave.sql`, inkludert jobbtabeller, `jobb_arkiv` og `flyway_schema_history`. De viser også alle åtte deklarerte fremmednøklene. Linjene viser bare deklarerte fremmednøkler; logiske koblinger er ikke tegnet. `FILTER` er ikke koblet til `OPPGAVE` med fremmednøkkel, selv om filterverdiene brukes når tjenesten søker etter oppgaver.

Merkingene `PK`, `FK` og `UK` angir primærnøkler, fremmednøkler og unike kolonner. `IDX` ved en kolonne betyr at den inngår som nøkkel eller uttrykk i minst én indeks, også indekser som PostgreSQL oppretter for `PK` og `UK`. `INCLUDE` betyr at kolonnen er inkludert i en indeks uten å være søkenøkkel. Kolonner som bare brukes i et delindeksvilkår, merkes ikke `IDX` av den grunn. En sammensatt indeks gir `IDX` på hver nøkkelkolonne, men merkingen sier ikke at de har hver sin indeks. Se indeksoversikten for navn, kolonnerekkefølge og vilkår. Diagrammene viser forenklede typer, men ikke om kolonnene tillater `NULL` eller den fulle typepresisjonen. Arrayer er vist som `text`; tidsstempler er vist som `timestamp` uten å angi presisjon eller tidssone. Se `docs/oppgave.sql` for eksakte typer og `NULL`-krav.

```mermaid
erDiagram
    OPPGAVE ||--o{ OPPGAVE_HISTORIKK : "OPPGAVE_ID (FK)"
    OPPGAVE ||--o| TILBAKEKREVING_OPPGAVE_VAR : "OPPGAVE_ID (FK)"
    FILTER ||--o{ FILTER_AVKLARINGSBEHOVTYPE : "FILTER_ID (FK)"
    FILTER ||--o{ FILTER_BEHANDLINGSTYPE : "FILTER_ID (FK)"
    FILTER ||--o{ FILTER_ENHET : "FILTER_ID (FK)"
    FILTER ||--o{ FILTER_MARKERING : "FILTER_ID (FK)"

    OPPGAVE {
        bigint ID PK "IDX"
        varchar SAKSNUMMER "IDX"
        uuid BEHANDLING_REF "IDX"
        bigint JOURNALPOST_ID "IDX"
        timestamp BEHANDLING_OPPRETTET "IDX"
        varchar PERSON_IDENT "IDX"
        varchar AVKLARINGSBEHOV_TYPE "IDX"
        varchar STATUS "IDX"
        varchar RESERVERT_AV "IDX"
        timestamp RESERVERT_TIDSPUNKT
        varchar OPPRETTET_AV
        timestamp OPPRETTET_TIDSPUNKT
        varchar ENDRET_AV
        timestamp ENDRET_TIDSPUNKT
        varchar BEHANDLINGSTYPE "IDX"
        bigint VERSJON
        varchar ENHET "IDX"
        varchar OPPFOLGINGSENHET "IDX"
        date PAA_VENT_TIL
        varchar PAA_VENT_AARSAK
        varchar VEILEDER_ARBEID
        text AARSAKER_TIL_BEHANDLING "IDX"
        text VENTE_BEGRUNNELSE
        boolean FORTROLIG_ADRESSE
        text RETUR_AARSAK
        text RETUR_BEGRUNNELSE
        text RETUR_AARSAKER
        text RETUR_RETURNERT_AV
        varchar VEILEDER_SYKDOM
        boolean ULESTE_DOKUMENTER
        text AARSAK_TIL_OPPRETTELSE
        text RESERVERT_AV_NAVN
        boolean ER_SKJERMET
        date UTLOEPT_VENTEFRIST
        text SISTE_PAA_VENT_AARSAK
        text SISTE_VENTE_BEGRUNNELSE
        text FORRIGE_KVALITETSSIKRER_IDENT
        text FORRIGE_KVALITETSSIKRER_NAVN
        boolean FORESPORSEL_SENDT_TIL_BEHANDLER
        timestamp FORESPORSEL_PAAMINNELSE_DATO
        text FORESPORSEL_PAAMINNELSE_STATUS
        boolean FORESPORSEL_PAAMINNELSE_AVBRUTT
    }
    OPPGAVE_HISTORIKK {
        bigint ID PK "IDX"
        bigint OPPGAVE_ID FK
        varchar STATUS
        varchar RESERVERT_AV
        timestamp RESERVERT_TIDSPUNKT
        varchar ENDRET_AV
        timestamp ENDRET_TIDSPUNKT
        varchar ENHET
        varchar OPPFOLGINGSENHET
        date PAA_VENT_TIL
        varchar PAA_VENT_AARSAK
        varchar VEILEDER_ARBEID
        varchar VEILEDER_SYKDOM
        text VENTE_BEGRUNNELSE
    }
    TILBAKEKREVING_OPPGAVE_VAR {
        bigint ID PK "IDX"
        bigint OPPGAVE_ID FK,UK "IDX"
        text TILBAKEKREVING_URL
        numeric BELOP
    }
    FILTER {
        bigint ID PK "IDX"
        varchar BESKRIVELSE
        boolean SLETTET
        varchar OPPRETTET_AV
        timestamp OPPRETTET_TIDSPUNKT
        varchar ENDRET_AV
        timestamp ENDRET_TIDSPUNKT
        varchar NAVN
        text TYPE
        boolean KUN_MED_GJENSTAENDE_SYKEDAGER
        date BEHANDLING_OPPRETTET_FOM
        date BEHANDLING_OPPRETTET_TOM
        boolean KUN_NY_SAK_ETTER_OPPHOR
    }
    FILTER_AVKLARINGSBEHOVTYPE {
        bigint ID PK "IDX"
        bigint FILTER_ID FK
        varchar AVKLARINGSBEHOVTYPE
    }
    FILTER_BEHANDLINGSTYPE {
        bigint ID PK "IDX"
        bigint FILTER_ID FK
        varchar BEHANDLINGSTYPE
    }
    FILTER_ENHET {
        bigint ID PK "IDX"
        bigint FILTER_ID FK "IDX"
        varchar ENHET "IDX"
        varchar FILTER_MODUS
    }
    FILTER_MARKERING {
        bigint ID PK "IDX"
        bigint FILTER_ID FK "IDX"
        text TYPE "IDX"
        text FILTERMODUS
    }
```

```mermaid
erDiagram
    JOBB ||--o{ JOBB_HISTORIKK : "JOBB_ID (FK)"
    JOBB ||--o{ JOBB_KOMMENTAR : "JOBB_ID (FK)"

    JOBB {
        bigint ID PK "IDX"
        varchar STATUS "IDX"
        varchar TYPE "IDX"
        bigint SAK_ID "IDX"
        bigint BEHANDLING_ID "IDX"
        text PARAMETERS
        text PAYLOAD
        timestamp NESTE_KJORING "IDX"
        timestamp OPPRETTET_TID
        smallint PRIORITET "IDX"
        boolean KJORBAR
    }
    JOBB_ARKIV {
        bigint ID PK "IDX"
        varchar STATUS
        varchar TYPE
        bigint SAK_ID
        bigint BEHANDLING_ID
        text PARAMETERS
        text PAYLOAD
        timestamp NESTE_KJORING
        timestamp OPPRETTET_TID
    }
    JOBB_HISTORIKK {
        bigint ID PK "IDX"
        bigint JOBB_ID FK "IDX"
        varchar STATUS "IDX"
        text FEILMELDING
        timestamp OPPRETTET_TID "IDX"
    }
    JOBB_HISTORIKK_ARKIV {
        bigint ID PK "IDX"
        bigint JOBB_ID
        varchar STATUS
        text FEILMELDING
        timestamp OPPRETTET_TID
    }
    JOBB_KOMMENTAR {
        bigint ID PK "IDX"
        bigint JOBB_ID FK "IDX"
        text SKREVET_AV
        text TEKST
        timestamp OPPRETTET_TID
    }
```

```mermaid
erDiagram
    GJENSTAENDE_SYKEDAGER {
        uuid BEHANDLING_REF PK "IDX"
        text GRUNNLAG
        integer GJENSTAENDE_DAGER
        date VURDERT_TIL_OG_MED
        date MAKSDATO
        timestamp OPPRETTET_TIDSPUNKT
        timestamp ENDRET_TIDSPUNKT
    }
    IKKE_BESLUTTER {
        uuid BEHANDLING_REF PK "IDX"
        text IDENTER
        timestamp OPPRETTET_TIDSPUNKT
        timestamp ENDRET_TIDSPUNKT
    }
    MARKERING {
        bigint ID PK "IDX"
        uuid BEHANDLING_REF "IDX"
        text MARKERING_TYPE
        text BEGRUNNELSE
        text OPPRETTET_AV
        timestamp OPPRETTET_TID
        text OPPRETTET_AV_NAVN
        text HENDELSE_TYPE
    }
    MOTTATT_DOKUMENT {
        bigint ID PK "IDX"
        text TYPE "INCLUDE"
        uuid BEHANDLING_REF "IDX"
        text REFERANSE UK "IDX"
        varchar OPPRETTET_AV
        timestamp OPPRETTET_TIDSPUNKT
        varchar REGISTRERT_LEST_AV
        timestamp REGISTRERT_LEST_TIDSPUNKT
        timestamp MOTTATT_TIDSPUNKT "IDX"
    }
    NY_SAK_ETTER_OPPHOR_ARENA {
        uuid BEHANDLING_REF PK "IDX"
        boolean ER_KANT_I_KANT
        date MAKSDATO
        date KRAV_FRADATO
        timestamp OPPRETTET_TIDSPUNKT
        timestamp ENDRET_TIDSPUNKT
    }
    UFORE_VEDTAK {
        bigint ID PK "IDX"
        uuid BEHANDLING_REF "IDX"
        date VIRKNINGSDATO "IDX"
        text STATUS "IDX"
        varchar VEDTAK_FJERNET_AV
        timestamp VEDTAK_FJERNET_TIDSPUNKT
    }
```

```mermaid
erDiagram
    FLYWAY_SCHEMA_HISTORY {
        integer INSTALLED_RANK PK "IDX"
        varchar VERSION
        varchar DESCRIPTION
        varchar TYPE
        varchar SCRIPT
        integer CHECKSUM
        varchar INSTALLED_BY
        timestamp INSTALLED_ON
        integer EXECUTION_TIME
        boolean SUCCESS "IDX"
    }
```

`IKKE_BESLUTTER.IDENTER` er en SQL-array og vises som `text` i diagrammet, på samme måte som arraykolonnene i `OPPGAVE`. Unike uttrykk og nøkler som består av flere kolonner er forklart i indeksoversikten nedenfor, ikke markert som unike enkeltkolonner i diagrammene.

`OPPGAVE_HISTORIKK.OPPGAVE_ID` peker på `OPPGAVE.ID`; triggere skriver historikk ved både opprettelse og endring av en oppgave. De fire filtertabellene peker på `FILTER.ID`. `JOBB_HISTORIKK.JOBB_ID` og `JOBB_KOMMENTAR.JOBB_ID` peker på `JOBB.ID`. `TILBAKEKREVING_OPPGAVE_VAR.OPPGAVE_ID` peker på `OPPGAVE.ID` med `ON DELETE CASCADE`. Se `oppgave.sql` under `CREATE TRIGGER` og `FOREIGN KEY`, samt [migrasjonen for historikktriggere](https://github.com/navikt/aap-oppgave/blob/main/dbflyway/src/main/resources/flyway/V1.8__Oppretter_trigger_som_oppdaterer_oppgave_historikk.sql).

`SAKSNUMMER` ble gjort valgfritt i en senere migrasjon. `BEHANDLING_REF`, `JOURNALPOST_ID` og `PERSON_IDENT` kan også være `NULL` i databaseskjemaet, selv om Kotlin-modellen krever behandlingsreferanse og personident. Applikasjonsmodellen krever at minst ett av saksnummer og journalpostreferanse finnes. Det er en regel i koden, ikke en fremmednøkkel eller en deklarert databasebegrensning. Oppgavens unike indeks omfatter saksnummer, behandlingsreferanse, journalpostreferanse og behovstype. Se [saksnummermigreringen](https://github.com/navikt/aap-oppgave/blob/main/dbflyway/src/main/resources/flyway/V1.1__Saksnummer_kan_vare_null_i_oppgave.sql), [personidentmigreringen](https://github.com/navikt/aap-oppgave/blob/main/dbflyway/src/main/resources/flyway/V1.9__Nytt_felt_person_ident_pa_oppgave.sql), [Oppgave-modellen](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/Oppgave.kt#L114-L120) og [den unike indeksen](https://github.com/navikt/aap-oppgave/blob/main/dbflyway/src/main/resources/flyway/V1.3__Ny_unique_index_oppgave.sql).

Tabeller som `MOTTATT_DOKUMENT` og `MARKERING` knyttes **logisk** til behandlinger via `BEHANDLING_REF`; SQL-en deklarerer ingen fremmednøkkel fra disse tabellene til `OPPGAVE`. `TILBAKEKREVING_OPPGAVE_VAR` er vist med deklarert fremmednøkkel til `OPPGAVE`, selv om tilbakekreving ligger utenfor hovedflyten. Jobbmotorens tabeller er også med. Se [mottatte dokumenter](https://github.com/navikt/aap-oppgave/blob/main/dbflyway/src/main/resources/flyway/V1.36__ny_tabell_mottatt_dokument.sql), [markeringer](https://github.com/navikt/aap-oppgave/blob/main/dbflyway/src/main/resources/flyway/V1.37__ny_tabell_markering.sql) og [tilbakekreving](https://github.com/navikt/aap-oppgave/blob/main/dbflyway/src/main/resources/flyway/V1.46__Tilbakekreving_oppgave_vars.sql).

### Indekser i nåværende skjema

Indeksoversikten omfatter alle 31 `CREATE INDEX`-indeksene i `docs/oppgave.sql` og indeksene som PostgreSQL oppretter for primærnøklene og `UNIQUE`-begrensningene i samme uttrekk. `WHERE` viser et delindeksvilkår. Kolonnenavn og uttrykk følger SQL-uttrekket.

### Indekser fra `CREATE INDEX`

| Indeks | Tabell | Nøkler og vilkår |
|---|---|---|
| `filter_enheter_filter_id_enhet_uindex` | `filter_enhet` | Unik btree på `(filter_id, enhet)`. |
| `filter_markering_filter_id_type_uindex` | `filter_markering` | Unik btree på `(filter_id, type)`. |
| `flyway_schema_history_s_idx` | `flyway_schema_history` | Btree på `(success)`. |
| `idx_jobb_behandling` | `jobb` | Btree på `(behandling_id)`. |
| `idx_jobb_historikk_id_status` | `jobb_historikk` | Btree på `(jobb_id, status)`. |
| `idx_jobb_historikk_jobb_id` | `jobb_historikk` | Btree på `(jobb_id)`. |
| `idx_jobb_historikk_status` | `jobb_historikk` | Btree på `(status)`. |
| `idx_jobb_historikk_tid` | `jobb_historikk` | Btree på `(opprettet_tid)`. |
| `idx_jobb_kommentar_jobb_id` | `jobb_kommentar` | Btree på `(jobb_id)`. |
| `idx_jobb_neste_kjoring` | `jobb` | Btree på `(neste_kjoring)`. |
| `idx_jobb_neste_kjoring_sak_behandling` | `jobb` | Btree på `(sak_id, behandling_id, neste_kjoring)`. |
| `idx_jobb_plukkbar_prioritet` | `jobb` | Btree på `(prioritet, neste_kjoring)`; `WHERE status = 'KLAR' AND kjorbar`. |
| `idx_jobb_sak` | `jobb` | Btree på `(sak_id)`. |
| `idx_jobb_sak_behandling` | `jobb` | Btree på `(sak_id, behandling_id)`. |
| `idx_jobb_status` | `jobb` | Btree på `(status)`. |
| `idx_jobb_status_neste_kjoring` | `jobb` | Btree på `(status, neste_kjoring)`. |
| `idx_jobb_status_sak_behandling` | `jobb` | Btree på `(status, sak_id, behandling_id, neste_kjoring)`. |
| `idx_jobb_type` | `jobb` | Btree på `(type)`. |
| `idx_markering_behandling_ref` | `markering` | Btree på `(behandling_ref)`. |
| `idx_mottatt_dokument_ulest_type` | `mottatt_dokument` | Btree på `(behandling_ref, mottatt_tidspunkt DESC)`, inkluderer `type`; `WHERE registrert_lest_av IS NULL`. |
| `idx_oppgave_aarsaker_gin` | `oppgave` | GIN på `(aarsaker_til_behandling)`; `WHERE status <> 'AVSLUTTET'`. |
| `idx_oppgave_aktiv_avklaringsbehov_opprettet` | `oppgave` | Btree på `(avklaringsbehov_type, behandling_opprettet)`; `WHERE status <> 'AVSLUTTET'`. |
| `idx_oppgave_aktiv_behandlingstype_avklaringsbehov` | `oppgave` | Btree på `(behandlingstype, avklaringsbehov_type, behandling_opprettet)`; `WHERE status <> 'AVSLUTTET'`. |
| `idx_oppgave_aktiv_reservert_av_opprettet` | `oppgave` | Btree på `(reservert_av, behandling_opprettet)`; `WHERE status <> 'AVSLUTTET'`. |
| `idx_oppgave_behandling_ref` | `oppgave` | Btree på `(behandling_ref)`. |
| `idx_oppgave_enhet` | `oppgave` | Btree på `(enhet)`. |
| `idx_oppgave_ledig_avklaringsbehov_opprettet` | `oppgave` | Btree på `(avklaringsbehov_type, behandling_opprettet)`; `WHERE status <> 'AVSLUTTET' AND reservert_av IS NULL AND paa_vent_til IS NULL`. |
| `idx_oppgave_oppfolgingsenhet` | `oppgave` | Btree på `(oppfolgingsenhet)`. |
| `idx_oppgave_person_ident` | `oppgave` | Btree på `(person_ident)`. |
| `idx_oppgave_status_behandling_opprettet` | `oppgave` | Btree på `(status, behandling_opprettet)`. |
| `oppgave_unique_index` | `oppgave` | Unik btree på `COALESCE(saksnummer, '')`, `COALESCE(behandling_ref::text, '')`, `COALESCE(journalpost_id::text, '')` og `avklaringsbehov_type`. |

### Indekser fra constraints

PostgreSQL oppretter disse indeksene for PK- og UNIQUE-constraints. De er oppført separat fra de 31 eksplisitte `CREATE INDEX`-setningene.

| Constraint-indeks | Tabell | Kolonner |
|---|---|---|
| `filter_avklaringsbehovtype_pkey` | `filter_avklaringsbehovtype` | PK `(id)`. |
| `filter_behandlingstype_pkey` | `filter_behandlingstype` | PK `(id)`. |
| `filter_enhet_pkey` | `filter_enhet` | PK `(id)`. |
| `filter_markering_pkey` | `filter_markering` | PK `(id)`. |
| `filter_pkey` | `filter` | PK `(id)`. |
| `flyway_schema_history_pk` | `flyway_schema_history` | PK `(installed_rank)`. |
| `gjenstaende_sykedager_pkey` | `gjenstaende_sykedager` | PK `(behandling_ref)`. |
| `ikke_beslutter_pkey` | `ikke_beslutter` | PK `(behandling_ref)`. |
| `jobb_arkiv_pkey` | `jobb_arkiv` | PK `(id)`. |
| `jobb_historikk_arkiv_pkey` | `jobb_historikk_arkiv` | PK `(id)`. |
| `jobb_historikk_pkey` | `jobb_historikk` | PK `(id)`. |
| `jobb_kommentar_pkey` | `jobb_kommentar` | PK `(id)`. |
| `jobb_pkey` | `jobb` | PK `(id)`. |
| `markering_pkey` | `markering` | PK `(id)`. |
| `mottatt_dokument_pkey` | `mottatt_dokument` | PK `(id)`. |
| `mottatt_dokument_referanse_key` | `mottatt_dokument` | UNIQUE `(referanse)`. |
| `ny_sak_etter_opphor_arena_pkey` | `ny_sak_etter_opphor_arena` | PK `(behandling_ref)`. |
| `oppgave_historikk_pkey` | `oppgave_historikk` | PK `(id)`. |
| `oppgave_pkey` | `oppgave` | PK `(id)`. |
| `tilbakekreving_oppgave_var_oppgave_id_key` | `tilbakekreving_oppgave_var` | UNIQUE `(oppgave_id)`. |
| `tilbakekreving_oppgave_var_pkey` | `tilbakekreving_oppgave_var` | PK `(id)`. |
| `ufore_vedtak_pkey` | `ufore_vedtak` | PK `(id)`. |
| `uq_ufore_vedtak` | `ufore_vedtak` | UNIQUE `(behandling_ref, virkningsdato, status)`. |

De to filterindeksene med `UNIQUE` og `oppgave_unique_index` er eksplisitte `CREATE INDEX`-setninger, ikke indeksene PostgreSQL oppretter for begrensninger. Sekvenser er ikke tabeller eller indekser, og uttrekket inneholder ingen views.

`oppgave.sql` inneholder skjemaet fra en PostgreSQL 16-database etter Flyway-migreringene, men ikke radene som migrasjonene eventuelt legger inn. Etter nye Flyway-migrasjoner kan du oppdatere uttrekket fra workspace-roten:

```bash
./docs/export-oppgave-schema.sh aap-oppgave docs/oppgave.sql
```

Skriptet leter nedover fra katalogen du oppgir og krever at det finnes nøyaktig én katalog med PostgreSQL Flyway SQL-migrasjoner. Hvis det finnes flere, stopper det og ber deg velge en smalere søkekatalog. Det kjører migrasjonene i en midlertidig database med Docker og erstatter utfila først når skjemaeksporten lykkes. Det kjører ikke Java-migrasjoner, appspesifikke callbacks eller migrasjoner som krever egne placeholders. Uttrekket inneholder også Flyways metadatatabell `flyway_schema_history`. Kontroller diagram og indeksoversikt på nytt etterpå.

### Spørringer sammenlignet med indeksene

Dette er kandidater for måling, ikke påviste ytelsesproblemer. Tabellen sammenholder SQL i `aap-oppgave` med indeksene i `docs/oppgave.sql`. Skjemaeksporten inneholder ikke radantall, selektivitet eller spørringsplaner.

| Prioritet for måling | Spørring og eksisterende indeks | Hva bør undersøkes |
|---|---|---|
| Høy | Oppgavelisten gjør et `LATERAL`-oppslag per kandidat på `behandling_ref`, `status = 'AVSLUTTET'` og `ORDER BY endret_tidspunkt DESC LIMIT 1`. `idx_oppgave_behandling_ref` dekker bare den første kolonnen. | Om gjentatte oppslag og sortering tar tid ved store resultatsett. Se [listespørringen](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/OppgaveRepository.kt#L540-L558). |
| Høy | Siste markering per type hentes med `DISTINCT ON (markering_type)` og `ORDER BY markering_type, opprettet_tid DESC`. `idx_markering_behandling_ref` dekker bare `behandling_ref`. | Om markeringer må sorteres gjentatte ganger ved listehenting. Se [markeringoppslaget](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/OppgaveRepository.kt#L1142-L1155) og [MarkeringRepository](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/markering/MarkeringRepository.kt#L65-L83). |
| Middels | Historikk hentes med `WHERE oppgave_id = ? ORDER BY id DESC`. `oppgave_historikk` har primærnøkkelindeks på `id`, men ingen egen indeks på `oppgave_id` i uttrekket. | Antall historikkrader og valgt plan ved oppslag. Se [OppgaveHistorikkRepository](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/historikk/OppgaveHistorikkRepository.kt#L9-L17). |
| Middels | Filterets behovstyper og behandlingstyper kobles via `filter_id`. Undertabellene har primærnøkkel på `id`, men ingen indeks på `filter_id` i uttrekket. | Om antall filterrader gjør oppslagene merkbart dyre. Se [FilterRepository](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/filter/FilterRepository.kt#L316-L387). |

Plukk og reservasjon av én oppgave bruker `OPPGAVE.ID`, som har en primærnøkkelindeks. Oppgavelisten har delvise indekser for aktive og ledige oppgaver, men om PostgreSQL velger dem, avhenger av filter og datafordeling. `COUNT(*) OVER()` i listespørringen beregner totalantall før sidebegrensningen, så en side på 50 oppgaver betyr ikke nødvendigvis at databasen behandler bare 50 rader. Se [reservasjon](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/OppgaveRepository.kt#L677-L722) og [listespørringen](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/OppgaveRepository.kt#L510-L580). Jobbmotoren har også `idx_jobb_plukkbar_prioritet`, men motorens plukkspørring er ikke gjennomgått her; indeksnavnet alene sier ikke om den brukes.

For å avgjøre om indeksene bør endres, kjør `EXPLAIN (ANALYZE, BUFFERS)` for representative spørringer i et ikke-produksjonsmiljø med passende datavolum. Undersøk faktisk tidsbruk, antall rader, sortering, bufferbruk og indeksvalg før en migrasjon foreslås. En tom database med `oppgave.sql` kan ikke svare på ytelsesspørsmål. Bruk ikke ekte personopplysninger i delte planer eller dokumentasjon.

**Eget sikkerhetsfunn utenfor indeksvurderingen:** `utvidetFilterQuery` setter verdier fra `saksbehandlere` direkte inn i SQL-tekst, mens filteret har typen `Set<String>`. Dette er en mulig SQL-injeksjonsrisiko dersom verdiene ikke begrenses tidligere i flyten; slik begrensning er ikke verifisert her. Bruk parameteriserte verdier og la eierteamet undersøke dette separat. Ikke bruk faktiske identifikatorer i en test eller spørringsplan som deles. Se [bygging av filter-SQL](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/OppgaveRepository.kt#L450-L507) og [filterkontrakten](https://github.com/navikt/aap-oppgave/blob/main/api-kontrakt/src/main/kotlin/no/nav/aap/oppgave/liste/UtvidetOppgavelisteFilter.kt#L8-L20).

## Oppgaveliste og plukking

Saksbehandlerens liste filtreres etter tilgang til fortrolig adresse og enhetene vedkommende kan arbeide med. Ved plukking krever API-et en tillatt saksbehandlerrolle og sjekker tilgang til den konkrete journalposten eller behandlingen gjennom `aap-tilgang`. En gyldig innlogging alene gir altså ikke tilgang til alle oppgaver. Se [OppgavelisteService](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/oppgaveliste/OppgavelisteService.kt#L243-L269), [PlukkAPI](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/plukk/PlukkAPI.kt) og [TilgangGateway](https://github.com/navikt/aap-oppgave/blob/main/app/src/main/kotlin/no/nav/aap/oppgave/plukk/TilgangGateway.kt). Kravet til rolle for et avklaringsbehov kommer fra riktig kontrakt: behandlingsflyt eller postmottak.

Gosys er utenfor `aap-oppgave`. En Gosys-oppgave for fordeling ved manglende ident eller en journalføringsoppgave i Arena-løpet blir opprettet av postmottak gjennom Navs Oppgave-API, ikke lagret som en vanlig oppgave her. Se [postmottaksbeskrivelsen](postmottak.md) og [GosysOppgaveKlient](https://github.com/navikt/aap-postmottak-backend/blob/main/klienter/src/main/kotlin/no/nav/aap/postmottak/klient/gosysoppgave/GosysOppgaveKlient.kt).

## Avgrensninger og kontroll

- Beskrivelsen bygger på kildekode, ikke på tilgangstester i et deployet miljø. Autentisering og tilgang er beskrevet for rutene over; beskrivelsen er ikke en full gjennomgang av alle API-endepunkter eller av intern tokenvalidering.
- Personident og andre personopplysninger finnes i oppgavemodellen. Dokumentet viser bare feltnavn og kategorier, aldri verdier fra saker. Ikke legg inn faktiske hendelser eller loggutdrag med persondata.
- Flyten for andre oppgavetyper, filtre og bakgrunnsjobber er ikke beskrevet i detalj. Om en oppgave for et avklaringsbehov vises for en bestemt saksbehandler, avhenger av oppgavens tilstand og tilgangskontroll.
- Lenker går til `main`. Kilden der kan ha endret seg etter denne gjennomgangen.

Kildekontroll: 8. desember 2026. Undersøkt lokal revisjon av `aap-oppgave`: `90213394a65ce9a82faa65e85bccd51f5c005f2a`. Dokumentet endrer ikke oppgaveflyten eller tilgangskontrollen.
