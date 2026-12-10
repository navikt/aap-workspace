# Søknad til postmottak

Denne modellen viser hva som skjer fra innbyggeren fyller ut søknaden om arbeidsavklaringspenger til postmottak har vurdert journalposten og fordelt den til Kelvin eller Arena. Diagrammene følger C4-nivåene systemkontekst, containere og komponenter. Informasjonsmodellen under diagrammene skiller mellom dataene i dialogen, innsendingen og arkivet.

Modellen stopper ved postmottakets fordelingsutfall. Kelvin-grenen oppretter en journalføringsbehandling i postmottak; Arena-grenen starter videre arbeid mot Arena, med mulighet for manuell journalføring. Selve journalføringen og overlevering til fagsystem er ikke tegnet. Diagrammene beskriver kildekoden, ikke en kontroll av hva som er deployet i produksjon. Ingen personopplysninger eller dokumentinnhold er gjengitt.

## C4: systemkontekst

«AAP-søknadsflyt» er systemet som beskrives. Joark tar imot arkivdokumenter, og postmottak reagerer på journalposthendelser fra Joark. Postmottak får ikke søknaden gjennom et direkte kall fra søknadsdialogen eller innsendingstjenesten. En journalpost som kan fordeles, får Kelvin eller Arena som fordelingsutfall; andre journalposter kan bli ignorert eller gi oppgave i Gosys.

```mermaid
flowchart LR
    innbygger["Innbygger"]
    flyt["AAP-søknadsflyt<br/>Dialog, innsending og arkivering"]
    joark["Joark<br/>Journalpost og dokumenter"]
    postmottak["AAP-postmottak<br/>Mottar, vurderer og fordeler journalposter"]
    utfall["Fordelingsutfall i postmottak<br/>Kelvin eller Arena"]
    gosys["Gosys<br/>Oppgave ved behov"]
    innbygger -->|"Fyller ut og sender søknad"| flyt
    flyt -->|"Oppretter journalpost med søknad og vedlegg"| joark
    joark -->|"Journalposthendelse via Kafka"| postmottak
    postmottak -->|"Henter journalpost fra SAF"| joark
    postmottak -->|"Automatisk vurdering"| utfall
    postmottak -.->|"Oppgave når automatisk behandling ikke er mulig"| gosys
```

SAF er lesegrensesnittet for arkiverte journalposter og vises som egen avhengighet på containernivå. Fordelingsutfallet registreres i postmottak; det er ikke et direkte kall til Kelvin ved fordeling. Kilder: [søknadsrute](https://github.com/navikt/aap-soknad/blob/main/pages/api/innsending/soknadinnsending.ts), [arkivering](https://github.com/navikt/aap-innsending/blob/main/app/main/innsending/jobb/arkivering/ArkiveringService.kt), [Joark-konsument](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/mottak/KafkaStreams.kt) og [fordelingssteget](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/steg/fordeling/FordelingVideresendSteg.kt).

## C4: containere

Redis og PostgreSQL her tilhører innsendingstjenesten. Utkast og midlertidige vedlegg ligger i Redis. Ved innsending lagrer tjenesten dokumentinnhold og en arkiveringsjobb i PostgreSQL før jobben sender dokumentene til Joark. SAF brukes av postmottak til oppslag; Kafka-hendelsen inneholder en journalpostreferanse, ikke søknadsdokumentet.

```mermaid
flowchart LR
    innbygger["Innbygger"]
    soknad["aap-soknad<br/>Next.js-dialog og API-ruter"]
    innsending["aap-innsending<br/>Ktor-API og arkiveringsjobb"]
    redis[("Redis<br/>Utkast og vedlegg")]
    postgres[("PostgreSQL<br/>Innsending og jobb")]
    joark["Joark / Dokarkiv<br/>Journalpost og dokumenter"]
    kafka["Kafka<br/>Journalposthendelser fra Joark"]
    saf["SAF<br/>Lesegrensesnitt for journalpost"]
    postmottak["aap-postmottak-backend<br/>Mottak, vurdering og fordeling"]
    utfall["Fordelingsutfall i postmottak<br/>Kelvin eller Arena"]
    gosys["Gosys<br/>Manuelle oppgaver ved behov"]

    innbygger -->|"Søknadsdialog, ID-porten / Wonderwall"| soknad
    soknad -->|"Mellomlagring, filopplasting og POST /innsending; TokenX med brukerkontekst"| innsending
    innsending -->|"Lagrer og henter utkast og filinnhold"| redis
    innsending -->|"Lagrer innsending og arkiveringsjobb"| postgres
    innsending -->|"Oppretter journalpost; tjenestetoken"| joark
    joark -.->|"Journalposthendelse, publisering ikke verifisert her"| kafka
    kafka -->|"Mottatt journalpost på AAP-tema"| postmottak
    postmottak -->|"Henter journalpost"| saf
    saf -.->|"Leser arkiverte dokumenter"| joark
    postmottak -->|"Velger videre løp"| utfall
    postmottak -.->|"Oppretter oppgave ved behov"| gosys
```

Innloggings- og tokenflyten bygger på [søknadsappens Nais-oppsett](https://github.com/navikt/aap-soknad/blob/main/.nais/nais.yaml), [TokenX-proxyen](https://github.com/navikt/aap-soknad/blob/main/lib/utils/api/simpleTokenXProxy.ts), [rutingen i innsending](https://github.com/navikt/aap-innsending/blob/main/app/main/innsending/App.kt) og [Joark-klienten](https://github.com/navikt/aap-innsending/blob/main/app/main/innsending/jobb/arkivering/JoarkClient.kt). Bibliotekenes interne tokenvalidering er ikke gjennomgått. Joarks publiseringsmekanisme og leveringsgarantier er heller ikke verifisert; den stiplede pilen markerer denne grensen.

## C4: komponenter

Dette diagrammet viser komponentene i tjenestene som behandler innsendingen. Søknadsappens API-rute validerer dialogdata og setter sammen forespørselen. Postmottak vurderer journalposten før en automatisk fordelingsbehandling velger Kelvin eller Arena.

```mermaid
flowchart LR
    dialog["aap-soknad: dialog"]
    api["aap-soknad: soknadinnsending API-rute"]
    mellom["aap-innsending: MellomlagringRoute"]
    route["aap-innsending: InnsendingRoute"]
    db[("PostgreSQL: innsending og jobb")]
    redis[("Redis: utkast og filer")]
    arkiver["aap-innsending: ArkiverInnsendingJobbUtfører"]
    service["aap-innsending: ArkiveringService / JoarkClient"]
    joark["Joark"]
    hendelse["Joark-hendelse via Kafka"]
    konsument["postmottak: KafkaStreams"]
    vurder["postmottak: VurderRelevantDokumentForAAPJobbUtfører"]
    saf["SAF"]
    status[("postmottak: innkommende journalpost")]
    fordeling["postmottak: AvklarFordelingSteg<br/>Regler og eventuell kant-til-kant-vurdering"]
    videresend["postmottak: FordelingVideresendSteg"]
    kelvin["Kelvin-valg<br/>Opprett Journalføring i postmottak"]
    arena["Arena-valg<br/>ArenaVideresender"]
    gosys["Gosys FDR<br/>Ved manglende brukerident eller organisasjon"]

    dialog -->|"Utkast og vedlegg"| mellom
    mellom <--> redis
    dialog -->|"Send søknad"| api
    api -->|"Søknad, kvitteringsdata, filreferanser"| route
    route -->|"Henter vedlegg"| redis
    route -->|"Lagrer innsending og setter jobb i kø"| db
    db -->|"Jobb og innhold"| arkiver
    arkiver --> service
    service -->|"PDF, original JSON og vedlegg"| joark
    joark -.-> hendelse
    hendelse --> konsument
    konsument -->|"Setter vurderingsjobb i kø"| vurder
    vurder -->|"Henter journalpost"| saf
    vurder -->|"Registrerer EVALUERT eller IGNORERT"| status
    vurder -.->|"GOSYS_FDR ved manglende brukerident eller organisasjon"| gosys
    status -->|"Bare EVALUERT starter Fordeling"| fordeling
    fordeling -->|"Lagrer automatisk fordelingsvurdering"| videresend
    videresend -->|"KELVIN"| kelvin
    videresend -->|"ARENA"| arena
```

`InnsendingRoute` bruker vedleggsreferansene til å hente filer fra Redis og lagrer innsending og jobb i én databasetransaksjon. `ArkiverInnsendingJobbUtfører` kaller arkiveringstjenesten og registrerer journalpostreferansen etter svaret. Postmottak filtrerer Joark-hendelser, bruker SAF og starter Fordeling bare for journalposter med status `EVALUERT`. `AvklarFordelingSteg` lagrer valget; `FordelingVideresendSteg` starter Journalføring ved Kelvin-valg eller `ArenaVideresender` ved Arena-valg. Kilder: [innsendingsrute](https://github.com/navikt/aap-innsending/blob/main/app/main/innsending/routes/InnsendingRoute.kt), [arkiveringsjobb](https://github.com/navikt/aap-innsending/blob/main/app/main/innsending/jobb/ArkiverInnsendingJobbUtfører.kt), [KafkaStreams](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/mottak/KafkaStreams.kt), [vurderingsjobb](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/mottak/VurderRelevantDokumentForAAPJobbUtfører.kt), [regelsteget](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/steg/fordeling/AvklarFordelingSteg.kt) og [videresendingen](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/steg/fordeling/FordelingVideresendSteg.kt).

## Informasjonsmodell

Diagrammet viser logiske informasjonsobjekter, ikke en felles databasemodell. «Søknad i dialog» og «original søknad» er ulike representasjoner: API-ruten legger blant annet til versjon og etterspurt dokumentasjon før innsending. Postmottak bygger sin egen journalpostmodell fra SAF-data.

```mermaid
flowchart LR
    utkast["Søknad i dialog<br/>Svar, barn, vedlegg og tilleggsopplysninger"]
    filer["Filreferanser<br/>ID og tittel"]
    innsend["Innsending<br/>Søknad, kvitteringsdata og filreferanser"]
    lagret["Mottatt innsending<br/>Innhold og arkiveringsjobb"]
    journal["Journalpost i Joark<br/>Brukertilknytning og dokumenter"]
    original["Søknadsdokument<br/>PDF og original JSON"]
    vedlegg["Vedleggsdokumenter"]
    hendelse["Journalposthendelse<br/>Journalpostreferanse og status"]
    vurdering["Innkommende journalpost i postmottak<br/>Status, brevkode og journalpostreferanse"]
    fordeling["Fordelingsvurdering<br/>Valgt system og vurderingstidspunkt"]
    destinasjon["Fordelingsutfall<br/>Kelvin eller Arena"]

    utkast -->|"API-ruten utvider søknadsdata"| innsend
    utkast -->|"Viser til opplastede filer"| filer
    filer -->|"Sendes som metadata"| innsend
    innsend -->|"Lagres med filinnhold hentet fra Redis"| lagret
    lagret -->|"Arkiveres som"| journal
    journal -->|"Har hoveddokument"| original
    journal -->|"Kan ha"| vedlegg
    journal -.->|"Gir opphav til hendelse; publisering ikke verifisert"| hendelse
    hendelse -->|"Starter vurdering av journalpost"| vurdering
    vurdering -->|"EVALUERT: oppretter Fordeling-behandling"| fordeling
    fordeling -->|"Velger ett videre løp"| destinasjon
```

| Objekt | Hva koden viser | Kilde |
|---|---|---|
| Søknad i dialog | Felter for blant annet sykepenger, yrkesskade, medlemskap, behandlere, barn, ferie og vedlegg. Dette er frontendens type, ikke hele arkivkontrakten. | [`Soknad`](https://github.com/navikt/aap-soknad/blob/main/types/Soknad.ts) |
| Innsending | API-ruten bygger `soknad` fra dialogdata, legger til `version` og `etterspurtDokumentasjon` og kan lage `oppgitteBarn`. Den sender `kvittering` og `filer` separat. | [`soknadinnsending.ts`](https://github.com/navikt/aap-soknad/blob/main/pages/api/innsending/soknadinnsending.ts) |
| Filreferanse | `FilMetadata` har `id` og `tittel`. Selve filinnholdet hentes fra Redis ved innsending. | [`InnsendingDto.kt`](https://github.com/navikt/aap-innsending/blob/main/app/main/innsending/dto/InnsendingDto.kt), [`InnsendingRoute.kt`](https://github.com/navikt/aap-innsending/blob/main/app/main/innsending/routes/InnsendingRoute.kt) |
| Mottatt innsending | Søknad, kvitteringsdata, filinnhold og jobb lagres før arkivering. Etter arkiveringssvaret lagres journalpostreferansen, mens innholdsfeltene settes til `NULL`; metadata blir stående. | [`InnsendingRoute.kt`](https://github.com/navikt/aap-innsending/blob/main/app/main/innsending/routes/InnsendingRoute.kt), [`InnsendingRepo.kt`](https://github.com/navikt/aap-innsending/blob/main/app/main/innsending/db/InnsendingRepo.kt) |
| Journalpost | Hoveddokumentet har PDF og original JSON som varianter. Vedlegg blir egne dokumenter i samme journalpost. | [`ArkiveringService.kt`](https://github.com/navikt/aap-innsending/blob/main/app/main/innsending/jobb/arkivering/ArkiveringService.kt) |
| Innkommende journalpost | Postmottak henter journalposten fra SAF, vurderer status og registrerer resultatet. En digital søknad kjennes igjen ved søknadsbrevkode og original JSON-variant. | [`VurderRelevantDokumentForAAPJobbUtfører.kt`](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/mottak/VurderRelevantDokumentForAAPJobbUtfører.kt), [`Journalpost.kt`](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/journalpostogbehandling/journalpost/Journalpost.kt) |
| Fordelingsvurdering | For journalposter som er vurdert som `EVALUERT`, lagrer postmottak en vurdering per behandling med valgt system (`KELVIN` eller `ARENA` i normalflyten), tidspunkt og hvem som vurderte. Regelresultatet på innkommende journalpost er ikke det samme som den endelige vurderingen; søknader kan også påvirkes av kant-til-kant-vurderingen. | [`AvklarFordelingVurdering.kt`](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/fordeler/arena/AvklarFordelingVurdering.kt), [`AvklarFordelingSteg.kt`](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/steg/fordeling/AvklarFordelingSteg.kt) |

Innsendingstjenesten skiller søknad fra ettersending ut fra om `soknad` er satt. Den krever at `kvittering` følger med søknaden:

```kotlin
if ((soknad == null && kvittering != null) || (soknad != null && kvittering == null)) {
    throw IllegalArgumentException("Kvittering og søknad må være satt samtidig")
}
type = if (soknad == null) {
    InnsendingType.ETTERSENDING
} else {
    InnsendingType.SOKNAD
}
```

Utdrag fra [`InnsendingDto.kt`](https://github.com/navikt/aap-innsending/blob/main/app/main/innsending/dto/InnsendingDto.kt#L25-L34). Dette er en klassifisering i innsendingstjenesten, ikke en garanti for at JSON-innholdet passer alle senere kontrakter.

## Avgrensninger og kontroll

- Diagrammene følger bare den digitale søknadsveien og fordelingsutfallet. Andre kallere til innsending, ettersending, Min side-varsler og behandlingen etter fordelingen inngår ikke. Allerede journalførte eller utgåtte poster kan ignoreres; manglende brukerident eller organisasjon kan gi Gosys-oppgave før Fordeling. Se [vurderingsjobben](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/mottak/VurderRelevantDokumentForAAPJobbUtfører.kt).
- Redis-nøkler for utkast og opplastede filer får ett døgns levetid i koden. Faktisk retensjon for arkiv, database og backup er ikke kontrollert. Se [`MellomlagringRoute.kt`](https://github.com/navikt/aap-innsending/blob/main/app/main/innsending/routes/MellomlagringRoute.kt).
- Søknads-JSON i innsending er et generelt map-objekt. Koden forsøker å deserialisere det mot søknadskontrakten, men avviser ikke innsending ved feil. Diagrammet viser derfor ikke om alle feltene passer kontrakten som postmottak eller behandlingsflyt senere bruker. Se [`InnsendingRoute.kt`](https://github.com/navikt/aap-innsending/blob/main/app/main/innsending/routes/InnsendingRoute.kt).
- Søknadsdata og vedlegg kan inneholde personopplysninger. Dataklassifisering og behandlingsgrunnlag er ikke fastslått i denne modellen. Ikke legg inn eksempelverdier fra faktiske saker når diagrammene vedlikeholdes.

Kildekontroll: 7. desember 2026. Lenker følger `main`, og koden der kan ha endret seg etter kontrollen. Sammenlign med nyere kode når modellen oppdateres.
