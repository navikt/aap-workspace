# Meldekort: utfylling og behandling

Meldekort brukes til å gi opplysninger om arbeid og aktivitet for en meldeperiode. `aap-meldekort` viser og sender inn elektroniske kort; `aap-meldekort-backend` holder perioder, utkast og registrerte opplysninger. Journalposter som skal behandles i Kelvin, går videre via postmottak til `aap-behandlingsflyt`. Arena/fellesløsningen er et eget løp og må ikke tegnes som Kelvins innsending.

Beskrivelsen bygger på kode i de lokale AAP-repoene. Den dekker ikke hele den felles meldekortløsningen eller alle regler for utbetaling. [Postmottak](postmottak.md) forklarer dokumentflyten etter at journalposten er opprettet.

## Hvilken løsning vises

Forsiden i `aap-meldekort` bruker `GET /api/v2/ansvarlig-system`. Backend finner en Kelvin-sak som gjelder nå, og gjør Arena-oppslag når Kelvin-sak mangler eller perioden starter etter grensen som er satt i koden, 17. november 2026. Svaret kan vise Kelvin, Arena, begge eller ingen. Når svaret bare viser Arena, videresender frontend til felles meldekortside; ved begge vises Kelvin-løpet med egen lenke til Arena. Hvis v2-oppslaget feiler, viser frontend Kelvin i stedet. Dette er visningslogikk, ikke bevis på at en Kelvin-sak finnes. Se [frontendruten](https://github.com/navikt/aap-meldekort/blob/main/app/%5Blocale%5D/page.tsx), [v2-rutingen](https://github.com/navikt/aap-meldekort-backend/blob/main/app/src/main/kotlin/no/nav/aap/meldekort/ansvarligSystemApi.kt) og [oversikten](https://github.com/navikt/aap-meldekort/blob/main/components/sider/oversikt/Oversikt.tsx).

```mermaid
flowchart LR
    innbygger["Innbygger"] --> frontend["aap-meldekort<br/>Forside"]
    frontend -->|"GET /api/v2/ansvarlig-system"| backend["aap-meldekort-backend"]
    backend --> kelvin["Kelvin-sakregister"]
    backend -->|"Når aktuelt"| arena["Arena-oppslag"]
    frontend -->|"Kun Arena"| felles["Felles meldekortløsning"]
    frontend -->|"Kelvin eller begge"| utfylling["Kelvin: utfylling av meldekort"]
    frontend -.->|"Begge: lenke til Arena"| felles
```

De eldre rutene `/api/ansvarlig-system` og `/api/ansvarlig-system-felles` har andre oppslag. Ikke bruk dem som forklaring på v2-valget. Arena-kortdata hentes via en egen integrasjon til den generelle meldekorttjenesten. Se [ansvarligSystemApi](https://github.com/navikt/aap-meldekort-backend/blob/main/app/src/main/kotlin/no/nav/aap/meldekort/ansvarligSystemApi.kt) og [ArenaoppslagGatewayImpl](https://github.com/navikt/aap-meldekort-backend/blob/main/gateways/src/main/kotlin/no/nav/aap/meldekort/saker/ArenaoppslagGatewayImpl.kt).

## Perioder og krav om opplysninger

Behandlingsflyt sender saksstatus og perioder til meldekort-backend. Kontrakten skiller mellom `meldeperioder`, `meldeplikt`, `opplysningsbehov` og `fritak`. Før vedtak kan behandlingsflyt sende rettighetsperioden som opplysningsbehov uten å sende meldeplikt. Etter vedtak beregnes meldeplikt og fritak separat. Derfor er «kan gi opplysninger» ikke alltid det samme som «må sende meldekort». Se [periodekontrakten](https://github.com/navikt/aap-meldekort-backend/blob/main/kontrakt/src/main/kotlin/no/nav/aap/meldekort/kontrakt/sak/Sak.kt) og [MeldeperiodeTilMeldekortBackendJobbUtfører](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/prosessering/MeldeperiodeTilMeldekortBackendJobbUtfører.kt).

Backend avgrenser meldeperioder til dager med opplysningsbehov og utleder innsendingsvindu fra perioden. Perioder som er fullt dekket av fritak, telles ikke som perioder brukeren må svare på; et delvis fritak har ikke samme effekt. Utkast kan startes før innsending er åpen, men bekreftelsessteget tillater først innsending når tidligste tidspunkt er nådd. Se [KelvinSakService](https://github.com/navikt/aap-meldekort-backend/blob/main/meldekortdomene/src/main/kotlin/no/nav/aap/kelvin/KelvinSakService.kt), [KelvinUtfyllingflate](https://github.com/navikt/aap-meldekort-backend/blob/main/meldekortdomene/src/main/kotlin/no/nav/aap/kelvin/KelvinUtfyllingflate.kt) og [UtfyllingSteg](https://github.com/navikt/aap-meldekort-backend/blob/main/meldekortdomene/src/main/kotlin/no/nav/aap/utfylling/UtfyllingSteg.kt).

## Fylle ut og korrigere i Kelvin

Frontendens serverruter kaller backend med brukerens kontekst. Frontenden validerer innkommende token og ber om token for backendens audience; backend legger bruker-API-et under TokenX-autentisering og henter brukerident fra tokenet. Koden beskriver ikke alle detaljene i bibliotekets tokenvalidering. Se [tokenhåndtering](https://github.com/navikt/aap-meldekort/blob/main/lib/services/token.ts), [proxykall](https://github.com/navikt/aap-meldekort/blob/main/lib/services/fetchProxy.ts) og [httpFlate](https://github.com/navikt/aap-meldekort-backend/blob/main/app/src/main/kotlin/no/nav/aap/meldekort/httpFlate.kt).

`POST /api/start-innsending` starter eller gjenbruker et åpent utkast for perioden. Korrigering starter fra tidligere registrerte opplysninger og kan også gjenbruke et åpent utkast. Backend lagrer svar ved `POST /api/utfylling/{referanse}/lagre` og går videre ved `/lagre-neste`. Lesing og sletting av utkast bruker samme utfyllingsreferanse; oppslaget i repositoryet knytter utfyllingsreferansen til brukerident. Se [UtfyllingApi](https://github.com/navikt/aap-meldekort-backend/blob/main/app/src/main/kotlin/no/nav/aap/meldekort/UtfyllingApi.kt), [KelvinUtfyllingflate](https://github.com/navikt/aap-meldekort-backend/blob/main/meldekortdomene/src/main/kotlin/no/nav/aap/kelvin/KelvinUtfyllingflate.kt) og [UtfyllingRepositoryPostgres](https://github.com/navikt/aap-meldekort-backend/blob/main/repositories/src/main/kotlin/no/nav/aap/utfylling/UtfyllingRepositoryPostgres.kt).

```mermaid
flowchart LR
    start["Start utfylling eller korrigering"] --> utkast["Utkast per ident og periode"]
    utkast --> sporsmal["Spørsmål om arbeid"]
    sporsmal --> timer["Timer per dag i perioden"]
    timer --> bekreft["Bekreft opplysninger<br/>Innsendingsvindu må være åpnet"]
    bekreft --> lagre["Lagre aktivitetsopplysninger"]
    lagre --> jobb["Legg journalføringsjobb i kø"]
    jobb --> joark["Dokarkiv<br/>PDF og JSON-original"]
    joark -.-> post["Postmottak ved AAP-journalpost"]
```

Flytdefinisjonen har også tekniske steg for å inaktivere varsel og vise kvittering. Det finnes egne V2-varianter med fraværsspørsmål. Vanlig innsending velger `AAP_FLYT` i koden, mens korrigering velger V1 i prod og V2 utenfor prod. En V2-integrasjonstest er ignorert med en kommentar om at V2 er deaktivert; aktiv bruk kan derfor ikke fastslås bare fra denne koden. Se [UtfyllingFlyt](https://github.com/navikt/aap-meldekort-backend/blob/main/meldekortdomene/src/main/kotlin/no/nav/aap/utfylling/UtfyllingFlyt.kt), [KelvinUtfyllingflate](https://github.com/navikt/aap-meldekort-backend/blob/main/meldekortdomene/src/main/kotlin/no/nav/aap/kelvin/KelvinUtfyllingflate.kt) og [UtfyllingFlytV2Test](https://github.com/navikt/aap-meldekort-backend/blob/main/app/src/test/kotlin/no/nav/aap/meldekort/UtfyllingFlytV2Test.kt).

Journalføringsjobben lager et meldekortdokument som PDF og en strukturert `MeldekortV0` som JSON-original. Journalposten opprettes gjennom dokarkiv. Koden velger ulik håndtering av Arena- og Kelvin-fagsak ved arkivering; ikke anta at de har samme journalføringsløp. Se [JournalføringService](https://github.com/navikt/aap-meldekort-backend/blob/main/meldekortdomene/src/main/kotlin/no/nav/aap/journalføring/JournalføringService.kt).

## Videre fra postmottak til behandlingsflyt

Postmottak kjenner igjen vanlige og korrigerte meldekort på brevkode. Et digitalt meldekort har en strukturert JSON-original. Postmottak kan digitalisere dette automatisk og sende en hendelse med `MeldekortV0` til behandlingsflyt. Et meldekort uten strukturert dokument vurderes derimot til ikke å skulle overleveres, fordi opplysningene kan være registrert manuelt i Kelvin. Se [Brevkoder](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/journalpostogbehandling/journalpost/Brevkoder.kt), [Journalpost](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/journalpostogbehandling/journalpost/Journalpost.kt), [digitalisering](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/steg/dokumentflyt/DigitaliserDokumentSteg.kt) og [overlevering](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/steg/dokumentflyt/OverleverTilFagsystemSteg.kt).

En journalpost på AAP-tema må først fordeles i postmottak. Bare Kelvin-grenen kan gi en innsending til behandlingsflyt; Arena-grenen følger en annen dokumentflyt. Se [fordelingssteget](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/steg/fordeling/FordelingVideresendSteg.kt).

Behandlingsflyt tolker en mottatt meldekorthendelse som vurderingsbehovet `MOTTATT_MELDEKORT`. Hvis en førstegangsbehandling er åpen, kan behovet legges til der. Hvis forrige ytelsesbehandling er avsluttet, kan en atomær revurdering opprettes. Ved en åpen revurdering kan en atomær behandling opprettes foran den. Finnes det ingen tidligere ytelsesbehandling, opprettes en ordinær førstegangsbehandling; andre vurderingsbehov kan også endre valget. Informasjonskravet henter ubehandlede meldekort, legger dem i meldekortgrunnlaget og markerer dokumentene behandlet. Digitaliserte eller manuelt registrerte timer kan synkroniseres tilbake til meldekort-backend gjennom en egen M2M-rute. Se [MottattHendelseUtleder](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/hendelse/mottak/MottattHendelseUtleder.kt), [BehandlingService](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/sakogbehandling/behandling/BehandlingService.kt), [MeldekortInformasjonskrav](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/dokument/arbeid/MeldekortInformasjonskrav.kt) og [behandlingsflyt-API](https://github.com/navikt/aap-meldekort-backend/blob/main/app/src/main/kotlin/no/nav/aap/meldekort/behandlingsflytApi.kt).

```mermaid
flowchart LR
    joark["Joark: mottatt AAP-journalpost om meldekort"] --> post["Postmottak: mottak og fordeling"]
    post -->|"Arena-valg"| arena["Arena-løpet"]
    post -->|"Kelvin-valg"| dokument["Journalføring og dokumenthåndtering"]
    dokument -->|"Strukturert JSON"| hendelse["Innsendingshendelse til behandlingsflyt"]
    dokument -->|"Ingen strukturert melding"| stopp["Ikke overlever automatisk"]
    hendelse --> behov["MOTTATT_MELDEKORT"]
    behov -->|"Åpen førstegangsbehandling"| forste["Legg behov til åpen behandling"]
    behov -->|"Avsluttet ytelsesbehandling eller åpen revurdering"| atomar["Atomær revurdering / foran åpen behandling"]
    behov -->|"Ingen tidligere ytelsesbehandling"| ny["Ordinær førstegangsbehandling"]
    forste --> grunnlag["Meldekortgrunnlag"]
    atomar --> grunnlag
    ny --> grunnlag
```

Et nytt meldekort betyr ikke automatisk én ny utbetaling. Behandlingsflyt kan bruke periodene og aktivitetsopplysningene når tilkjent ytelse og utbetalingsmelding utledes. Arena/fellesløsningen er ikke beskrevet som en del av denne Kelvin-ruten. Se [iverksetting](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/IverksettVedtakSteg.kt) og [UtbetalingService](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/utbetaling/UtbetalingService.kt).

## Data som lagres

| Data | Ansvar og form |
|---|---|
| Kelvin-sak og meldeperioder | Meldekort-backend får saks- og periodedata fra behandlingsflyt. Periodene for opplysningsbehov og fritak holdes atskilt fra meldeplikt. |
| Utfylling | Backend lagrer utkast og svar som JSONB med ident, periode, aktivt steg og avslutningsstatus. Repositoryet setter inn en ny rad ved ny lagring, men en delvis unik indeks tillater maksimalt én rad med `avsluttet = true` per utfyllingsreferanse. |
| Aktivitetsinformasjon | Backend lagrer registrerte timer og datoer separat fra utkast. |
| Journalpost | Dokarkiv lagrer PDF og JSON-original; behandlingsflyt får journalpostreferanse og strukturert melding via postmottak. |
| Meldekortgrunnlag | Behandlingsflyt knytter mottatte meldekort til behandling og lagrer arbeidsperioder og mottatt tidspunkt i sin egen database. |

Se [utfyllingsrepositoryet](https://github.com/navikt/aap-meldekort-backend/blob/main/repositories/src/main/kotlin/no/nav/aap/utfylling/UtfyllingRepositoryPostgres.kt), [aktivitetsrepositoryet](https://github.com/navikt/aap-meldekort-backend/blob/main/repositories/src/main/kotlin/no/nav/aap/opplysningsplikt/AktivitetsInformasjonRepositoryPostgres.kt), [Flyway-tabellen for utkast](https://github.com/navikt/aap-meldekort-backend/blob/main/repositories/src/main/resources/flyway/V1.10__utfylling_tabell.sql) og [behandlingsflyts meldekortgrunnlag](https://github.com/navikt/aap-behandlingsflyt/blob/main/repository/src/main/resources/flyway/V1.96__meldekort_tabell.sql). Backend sletter uavsluttede utkast som er eldre enn 31 dager med en planlagt jobb; dette sier ikke noe om lagringstiden for innsendte meldekort eller arkivdokumenter. Se [slettejobben](https://github.com/navikt/aap-meldekort-backend/blob/main/meldekortdomene/src/main/kotlin/no/nav/aap/utfylling/SlettGamleUtfyllingJobbUtfører.kt).

## Databasemodell

Diagrammene viser alle 16 tabellene og 113 kolonnene i `docs/meldekort.sql`, inkludert alle ni deklarerte fremmednøkler. Linjene viser bare FK-er som finnes i SQL-uttrekket. Koblingene fra utfylling til aktivitetsinformasjon og Kelvin-sak, og fra aktivitetsinformasjon til Kelvin-sak, er logiske koblinger, ikke FK-er. De er derfor ikke tegnet. Diagramtypene er forenklet; se SQL-uttrekket for eksakte typer, presisjon, standardverdier og `NULL`-krav.

`PK`, `FK` og `UK` angir primærnøkkel, fremmednøkkel og unik enkeltkolonne. `UK` brukes bare når hele kolonnen er globalt unik. `IDX` ved en kolonne betyr at den inngår som nøkkel i minst én indeks, også indekser som opprettes for `PK`. `INCLUDE` ville markert en kolonne som er med i en indeks uten å være søkenøkkel; ingen av indeksene i dette uttrekket har `INCLUDE`-kolonner. Kolonner som bare brukes i et delindeksvilkår, merkes ikke `IDX`. Sammensatte indekser gir `IDX` på hver nøkkelkolonne, men merkingen betyr ikke at kolonnen har en egen indeks.

```mermaid
erDiagram
    UTFYLLING {
        bigint ID PK "IDX"
        text IDENT "IDX"
        uuid REFERANSE "IDX"
        daterange PERIODE
        timestamp OPPRETTET
        timestamp SIST_ENDRET "IDX"
        boolean AVSLUTTET
        text FLYT
        text AKTIVT_STEG
        jsonb SVAR
        text FAGSAKNUMMER "IDX"
        text FAGSYSTEM
        boolean ER_DIGITALISERT
    }
    AKTIVITETSINFORMASJON {
        bigint ID PK "IDX"
        text IDENT "IDX"
        text FAGSAK_SYSTEM "IDX"
        text FAGSAK_NUMMER "IDX"
        uuid UTFYLLING_REFERANSE
        timestamp REGISTRERINGSTIDSPUNKT "IDX"
        date DATO "IDX"
        numeric TIMER_ARBEIDET
        text FRAVAER
    }
    VARSEL {
        bigint ID PK "IDX"
        uuid VARSEL_ID UK "IDX"
        text TYPE_VARSEL
        text TYPE_VARSEL_OM "IDX"
        text SAKSNUMMER FK "IDX"
        timestamp SENDINGSTIDSPUNKT "IDX"
        text STATUS "IDX"
        daterange FOR_PERIODE "IDX"
        timestamp OPPRETTET
        timestamp SIST_ENDRET "IDX"
    }
    KELVIN_SAK {
        bigint ID PK "IDX"
        text SAKSNUMMER UK "IDX"
        timestamp OPPRETTET
        timestamp OPPDATERT
        daterange SAKEN_GJELDER_FOR "IDX"
        text STATUS
    }
    VARSEL }o--|| KELVIN_SAK : "SAKSNUMMER (FK)"
```

```mermaid
erDiagram
    KELVIN_SAK ||--o{ KELVIN_FASTSATT_PERIODE : "SAK_ID (FK)"
    KELVIN_SAK ||--o{ KELVIN_FRITAK_MELDEPLIKT : "SAK_ID (FK)"
    KELVIN_SAK ||--o{ KELVIN_MELDEPERIODE : "SAK_ID (FK)"
    KELVIN_SAK ||--o{ KELVIN_OPPLYSNINGSBEHOV : "SAK_ID (FK)"
    KELVIN_SAK ||--o| KELVIN_PERSON : "SAK_ID (FK)"
    KELVIN_PERSON ||--o{ KELVIN_PERSON_IDENT : "PERSON_ID (FK)"

    KELVIN_FASTSATT_PERIODE {
        bigint ID PK "IDX"
        bigint SAK_ID FK "IDX"
        daterange PERIODE "IDX"
        timestamp OPPRETTET
        timestamp OPPDATERT
    }
    KELVIN_FRITAK_MELDEPLIKT {
        bigint ID PK "IDX"
        bigint SAK_ID FK "IDX"
        daterange PERIODE "IDX"
        timestamp OPPRETTET
        timestamp OPPDATERT
    }
    KELVIN_MELDEPERIODE {
        bigint ID PK "IDX"
        bigint SAK_ID FK "IDX"
        daterange PERIODE "IDX"
        timestamp OPPRETTET
        timestamp OPPDATERT
    }
    KELVIN_OPPLYSNINGSBEHOV {
        bigint ID PK "IDX"
        bigint SAK_ID FK "IDX"
        daterange PERIODE "IDX"
        timestamp OPPRETTET
        timestamp OPPDATERT
    }
    KELVIN_PERSON {
        bigint ID PK "IDX"
        timestamp OPPRETTET
        bigint SAK_ID FK "IDX"
        timestamp OPPDATERT
    }
    KELVIN_PERSON_IDENT {
        bigint ID PK "IDX"
        bigint PERSON_ID FK "IDX"
        text IDENT "IDX"
        timestamp OPPRETTET
        timestamp OPPDATERT
        boolean AKTIV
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
        timestamp NESTE_KJORING "IDX"
        timestamp OPPRETTET_TID
        text PARAMETERS
        text PAYLOAD
        bigint SAK_ID "IDX"
        bigint BEHANDLING_ID "IDX"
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

`varsel.saksnummer` har en deklarert FK til `kelvin_sak.saksnummer`. Periode- og persontabellene har egne FK-er til `kelvin_sak.id`, mens `utfylling` og `aktivitetsinformasjon` ikke har det. Den delvise unike indeksen på `utfylling.referanse` gjelder bare rader med `avsluttet = true`, så den begrenser antallet avsluttede rader per referanse til én, men gjør ikke kolonnen globalt unik. Den delvise unike indeksen på `(varsel.saksnummer, varsel.type_varsel_om, varsel.for_periode)` gjelder bare rader med `status = 'PLANLAGT'`.

### Indekser i uttrekket

Oversikten omfatter alle 34 `CREATE INDEX`-indeksene i `docs/meldekort.sql` og de 16 indeksene som PostgreSQL oppretter for primærnøklene. `WHERE` angir et delindeksvilkår.

#### Indekser fra `CREATE INDEX`

| Indeks | Tabell | Nøkler og vilkår |
|---|---|---|
| `flyway_schema_history_s_idx` | `flyway_schema_history` | Btree på `(success)`. |
| `idx_aktivitetsinformasjon_fagsak_dato` | `aktivitetsinformasjon` | Btree på `(fagsak_system, fagsak_nummer, dato, registreringstidspunkt DESC)`. |
| `idx_jobb_behandling` | `jobb` | Btree på `(behandling_id)`. |
| `idx_jobb_historikk_jobb_id_status` | `jobb_historikk` | Btree på `(jobb_id, status)`. |
| `idx_jobb_historikk_status` | `jobb_historikk` | Btree på `(status)`. |
| `idx_jobb_historikk_tid` | `jobb_historikk` | Btree på `(opprettet_tid)`. |
| `idx_jobb_kommentar_jobb_id` | `jobb_kommentar` | Btree på `(jobb_id)`. |
| `idx_jobb_neste_kjoring` | `jobb` | Btree på `(neste_kjoring)`. |
| `idx_jobb_neste_kjoring_sak_behandling` | `jobb` | Btree på `(sak_id, behandling_id, neste_kjoring)`. |
| `idx_jobb_plukkbar_prioritet` | `jobb` | Btree på `(prioritet, neste_kjoring)`; `WHERE status = 'KLAR' AND kjorbar`. |
| `idx_jobb_sak` | `jobb` | Btree på `(sak_id)`. |
| `idx_jobb_sak_behandling` | `jobb` | Btree på `(sak_id, behandling_id)`. |
| `idx_jobb_status` | `jobb` | Btree på `(status, sak_id, behandling_id, neste_kjoring)`. |
| `idx_jobb_status_neste_kjoring` | `jobb` | Btree på `(status, neste_kjoring)`. |
| `idx_jobb_type` | `jobb` | Btree på `(type)`. |
| `idx_kelvin_person_ident_ident` | `kelvin_person_ident` | Btree på `(ident)`. |
| `idx_kelvin_sak_gjelder_for` | `kelvin_sak` | GiST på `(saken_gjelder_for)`. |
| `idx_utfylling_avsluttet_sist_endret` | `utfylling` | Btree på `(sist_endret DESC)`; `WHERE avsluttet = true`. |
| `idx_varsel_saksnummer` | `varsel` | Btree på `(saksnummer, type_varsel_om, status)`. |
| `idx_varsel_status_sist_endret` | `varsel` | Btree på `(status, sist_endret)`. |
| `idx_varsel_utsending` | `varsel` | Btree på `(sendingstidspunkt, status)`. |
| `timer_arbeidet_uthenting` | `aktivitetsinformasjon` | Btree på `(ident, fagsak_system, fagsak_nummer, dato)`. |
| `uidx_kelvin_fastsatt_periode` | `kelvin_fastsatt_periode` | Unik btree på `(sak_id, periode)`. |
| `uidx_kelvin_fritak_meldeplikt` | `kelvin_fritak_meldeplikt` | Unik btree på `(sak_id, periode)`. |
| `uidx_kelvin_meldeperiode` | `kelvin_meldeperiode` | Unik btree på `(sak_id, periode)`. |
| `uidx_kelvin_opplysningsbehov` | `kelvin_opplysningsbehov` | Unik btree på `(sak_id, periode)`. |
| `uidx_kelvin_person` | `kelvin_person` | Unik btree på `(sak_id)`. |
| `uidx_kelvin_person_ident` | `kelvin_person_ident` | Unik btree på `(person_id, ident)`. |
| `uidx_kelvin_sak_saknummer` | `kelvin_sak` | Unik btree på `(saksnummer)`. |
| `uidx_utfylling_avsluttet` | `utfylling` | Unik btree på `(referanse)`; `WHERE avsluttet = true`. |
| `uidx_varsel_planlagt_periode` | `varsel` | Unik btree på `(saksnummer, type_varsel_om, for_periode)`; `WHERE status = 'PLANLAGT'`. |
| `uidx_varsel_referanse` | `varsel` | Unik btree på `(varsel_id)`. |
| `utfylling_fagsaknummer` | `utfylling` | Btree på `(fagsaknummer)`. |
| `utfylling_ident_referanse_sist_endret` | `utfylling` | Btree på `(ident, referanse, sist_endret)`. |

#### Indekser fra PK-constraints

PostgreSQL oppretter følgende indeks for hver primærnøkkel. De står separat fra de 34 eksplisitte `CREATE INDEX`-indeksene.

| Constraint-indeks | Tabell | Kolonner |
|---|---|---|
| `flyway_schema_history_pk` | `flyway_schema_history` | PK `(installed_rank)`. |
| `jobb_arkiv_pkey` | `jobb_arkiv` | PK `(id)`. |
| `jobb_historikk_arkiv_pkey` | `jobb_historikk_arkiv` | PK `(id)`. |
| `jobb_historikk_pkey` | `jobb_historikk` | PK `(id)`. |
| `jobb_kommentar_pkey` | `jobb_kommentar` | PK `(id)`. |
| `jobb_pkey` | `jobb` | PK `(id)`. |
| `kelvin_fastsatt_periode_pkey` | `kelvin_fastsatt_periode` | PK `(id)`. |
| `kelvin_fritak_meldeplikt_pkey` | `kelvin_fritak_meldeplikt` | PK `(id)`. |
| `kelvin_meldeperiode_pkey` | `kelvin_meldeperiode` | PK `(id)`. |
| `kelvin_opplysningsbehov_pkey` | `kelvin_opplysningsbehov` | PK `(id)`. |
| `kelvin_person_ident_pkey` | `kelvin_person_ident` | PK `(id)`. |
| `kelvin_person_pkey` | `kelvin_person` | PK `(id)`. |
| `kelvin_sak_pkey` | `kelvin_sak` | PK `(id)`. |
| `timer_arbeidet_pkey` | `aktivitetsinformasjon` | PK `(id)`. |
| `utfylling_pkey` | `utfylling` | PK `(id)`. |
| `varsel_pkey` | `varsel` | PK `(id)`. |

De sammensatte og delvise unike indeksene er ikke `UK` på enkeltkolonnene. `uidx_kelvin_sak_saknummer` og `uidx_varsel_referanse` gjør henholdsvis `kelvin_sak.saksnummer` og `varsel.varsel_id` globalt unike. Uttrekket inneholder også Flyways metadatatabell `flyway_schema_history`; sekvenser er ikke tabeller.

Etter nye SQL-migrasjoner i Flyway kan du lage et nytt uttrekk fra workspace-roten:

```bash
./docs/export-oppgave-schema.sh aap-meldekort-backend docs/meldekort.sql
```

Skriptet dekker bare SQL-migrasjoner. Kontroller uttrekket og oppdater tabell-, FK- og indeksoversiktene manuelt etterpå. Dette eksempelet er kun en oppskrift; Docker er ikke kjørt for denne dokumentasjonsendringen.

## Drift og kontroll

Backend har `/actuator/live`, `/actuator/ready` og `/actuator/metrics`. Koden publiserer blant annet tellere for mottatte meldekort og varsler. Disse kan brukes til å undersøke flyten, men kildekoden alene bekrefter ikke at noen alarmer er satt opp. Se [httpFlate](https://github.com/navikt/aap-meldekort-backend/blob/main/app/src/main/kotlin/no/nav/aap/meldekort/httpFlate.kt) og [PubliserMetrikkerJobbUtfører](https://github.com/navikt/aap-meldekort-backend/blob/main/meldekortdomene/src/main/kotlin/no/nav/aap/statistikk/PubliserMetrikkerJobbUtfører.kt).

Rutingen, perioder og førstegangsbehandling har egne tester: [AnsvarligSystemIntegrasjonsTest](https://github.com/navikt/aap-meldekort-backend/blob/main/app/src/test/kotlin/no/nav/aap/meldekort/AnsvarligSystemIntegrasjonsTest.kt), [KelvinMeldeperiodeFlateTest](https://github.com/navikt/aap-meldekort-backend/blob/main/meldekortdomene/src/test/kotlin/no/nav/aap/kelvin/KelvinMeldeperiodeFlateTest.kt) og [FasttrackMeldekortFlytTest](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/flyt/FasttrackMeldekortFlytTest.kt). Testene er ikke kjørt som en del av arbeidet med denne dokumentasjonen.

Opplysningene om arbeid og personident er personopplysninger. Diagrammene viser kategorier, ikke faktiske identifikatorer eller eksempelsaker. Koden er fasit hvis eldre systemdokumentasjon er uenig. Lenker går til `main`, som kan ha endret seg etter denne gjennomgangen. Kildekontroll: 8. desember 2026.
