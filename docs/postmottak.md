# Postmottak: mottak, fordeling og overlevering

`aap-postmottak-backend` tar imot journalposthendelser fra Joark for tema AAP, vurderer om journalposten skal behandles, og fordeler den til Kelvin- eller Arena-løpet. Kelvin-løpet journalfører og kan overlevere strukturerte data til `aap-behandlingsflyt`. Arena-løpet starter eget arbeid mot Arena eller en oppgave for manuell journalføring. Denne beskrivelsen følger kildekoden, ikke en kontroll av hva som er deployet.

[Søknadens vei fram til fordelingsvalget](soknad-informasjonsmodell.md) viser dialogen og innsendingstjenesten. Dette dokumentet beskriver også journalposter med AAP-tema som ikke er søknader. Diagrammet viser hovedgrenene. Teksten omtaler temaendring, under-18 og manuelle avklaringer.

## Hovedflyten

```mermaid
flowchart LR
    joark["Joark-hendelse<br/>Kafka"] --> filter["Filtrer status, kanal og tema"]
    filter --> mottak["Hent journalpost fra SAF<br/>Vurder relevans"]
    mottak -->|"Utgått eller allerede journalført"| ignorert["IGNORERT"]
    mottak -->|"Mangler personident eller er organisasjon"| gosys["Gosys<br/>Fordelingsoppgave"]
    mottak -->|"EVALUERT"| fordeling["Fordeling<br/>Automatisk vurdering"]
    fordeling -->|"ARENA"| arena["ArenaVideresender<br/>Arena-jobb eller manuell journalføring"]
    fordeling -->|"KELVIN"| journalforing["Journalføring<br/>Tema, sak og Joark"]
    journalforing -->|"AAP på Kelvin-sak"| dokument["DokumentHåndtering<br/>Digitalisering og overlevering"]
    dokument -->|"REST-hendelse"| kelvin["aap-behandlingsflyt"]
```

En fordelingsvurdering med `KELVIN` betyr ikke at journalposten overleveres direkte til behandlingsflyt. Postmottak oppretter først sin egen Journalføring-behandling. Fordeling med `ARENA` starter `ArenaVideresender` og oppretter ikke postmottakets Journalføring-behandling. Kilder: [fordelingsflyt](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/behandlingstyper/Fordelingflyt.kt), [videresending fra Fordeling](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/steg/fordeling/FordelingVideresendSteg.kt).

## Mottak fra Joark

`KafkaStreams` leser journalposthendelser fra `teamdokumenthandtering.aapen-dok-journalfoering`. Koden filtrerer på status `MOTTATT`, fjerner kanalen `EESSI` og behandler hendelser der tema er AAP eller er endret fra AAP. Ved vanlig ny AAP-hendelse legges jobben `VurderRelevantDokumentForAAPJobbUtfører` i kø. En åpen Journalføring-behandling kan i stedet gjenopptas. En journalpost som kommer tilbake til AAP etter en avsluttet Journalføring på et annet tema, kan starte ny Journalføring direkte, uten Fordeling. Se [KafkaStreams](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/mottak/KafkaStreams.kt).

Vurderingsjobben henter journalposten fra SAF. Hvis den allerede er registrert som innkommende journalpost, avsluttes jobben. Ellers registreres et utfall:

| Tilstand hentet fra SAF | Status i postmottak | Neste steg |
|---|---|---|
| Allerede journalført eller utgått | `IGNORERT` | Ingen Fordeling |
| Mangler brukerident eller bruker er organisasjon | `GOSYS_FDR` | Fordelingsoppgave i Gosys |
| Journalpost med identifisert person | `EVALUERT` | Ny Fordeling-behandling |

En journalpost med status `EVALUERT` får registrert blant annet journalpostreferanse, brevkode og enhet. `IGNORERT` her er mottaksstatus og må ikke forveksles med `AapSystem.IGNORERT` i en fordelingsvurdering for eldre data. Kilder: [vurderingsjobben](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/mottak/VurderRelevantDokumentForAAPJobbUtfører.kt), [innkommende journalpost](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/fordeler/InnkommendeJournalpost.kt).

## Fordeling mellom Kelvin og Arena

Fordeling er en egen behandling med stegene start, `AVKLAR_FORDELING`, `AVKLAR_FORDELING_VIDERESEND` og avslutt. `AvklarFordelingSteg` vurderer eller gjenbruker regelresultatet og lagrer deretter en fordelingsvurdering per behandling. Dette steget er automatisk; det utgåtte *manuelle avklaringsbehovet* med samme navn betyr ikke at steget er fjernet. Se [flytdefinisjonen](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/behandlingstyper/Fordelingflyt.kt) og [regelsteget](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/steg/fordeling/AvklarFordelingSteg.kt).

`Regelresultat.skalTilKelvin()` tar hensyn til overstyring til Arena, eksisterende Kelvin-sak og øvrige relevante regler. For søknader sjekker steget også om en rettighet i Arena er brukt opp. Sjekken kan føre til at søknaden fordeles til Kelvin selv om hovedregelsettet ikke gjør det, **bare når** `KantTilKantV1` er aktiv. Reglenes aktivering varierer mellom miljøer: alders- og søknadsregler som er aktive i prod, er ikke aktive i dev/test. Derfor beskriver ikke et testresultat alene hvilket system som får en bestemt sak i prod. Se [FordelerRegelService](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/fordeler/FordelerRegelService.kt), [AvklarFordelingSteg](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/steg/fordeling/AvklarFordelingSteg.kt) og [Aldersregel](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/fordeler/regler/Aldersregel.kt).

`FordelingVideresendSteg` følger den **lagrede fordelingsvurderingen**, ikke bare resultatet fra ett regelsett:

```kotlin
AapSystem.ARENA -> routeTilArena(kontekst.journalpostId)
AapSystem.KELVIN -> routeTilKelvin(kontekst.journalpostId)
```

Dette er de to rutene fra `when`-uttrykket i [koden for videresending](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/steg/fordeling/FordelingVideresendSteg.kt#L69-L79). `BEGGE` og `else` er utelatt fra kodeutdraget, men beskrives nedenfor. Hjelpemetodene avgjør hva som skjer etter valget:

- `KELVIN` oppretter Journalføring-behandling i postmottak og legger prosessering i kø.
- `ARENA` kaller `ArenaVideresender`. For en søknad legges en Arena-jobb i kø. Hvis det mangler enhet, kan den gå til manuell journalføring.
- `IGNORERT` eller manglende vurdering går ikke videre. `BEGGE` finnes som enum-verdi, men koden feiler hvis den brukes til videresending.

Se [FordelingVideresendSteg](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/steg/fordeling/FordelingVideresendSteg.kt) og [ArenaVideresender](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/fordeler/arena/ArenaVideresender.kt). Arena-grenen er ikke samme løp som postmottakets Journalføring og DokumentHåndtering. Gosys kan også brukes ved manuelle oppgaver i begge løp.

## Kelvin-løpet i postmottak

Journalføring avklarer tema og sak, setter fagsak i Joark, ferdigstiller journalposten og avgjør om det skal startes DokumentHåndtering. Digitale søknader kan få automatisk tema- og saksavklaring; andre dokumenter eller avvik kan kreve saksbehandler. Journalføring på generell sak eller annet fagsystem oppretter normalt ikke DokumentHåndtering, men under-18 har en egen gren. Se [Journalføringsflyt](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/behandlingstyper/Journalføringsflyt.kt), [AvklarTemaSteg](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/steg/journalføring/AvklarTemaSteg.kt), [AvklarSakSteg](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/steg/journalføring/AvklarSakSteg.kt) og [VideresendSteg](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/steg/journalføring/VideresendSteg.kt).

Når steget `VideresendSteg` oppretter DokumentHåndtering, overfører det vurderingsgrunnlag fra Journalføring og legger til en ny prosesseringsjobb. DokumentHåndtering har stegene `DIGITALISER_DOKUMENT` og `OVERLEVER_TIL_FAGSYSTEM`. For en digital søknad henter digitaliseringssteget originaldokumentet fra SAF og forsøker å tolke JSON som strukturert melding. En tolkningsfeil kan gi avklaringsbehov for manuell digitalisering. Se [Dokumentflyt](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/behandlingstyper/Dokumentflyt.kt) og [DigitaliserDokumentSteg](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/steg/dokumentflyt/DigitaliserDokumentSteg.kt).

Overleveringssteget kan automatisk avgjøre at blant annet søknad, meldekort og klage skal overleveres når vilkårene er oppfylt. Andre tilfeller kan kreve manuell vurdering; meldekort uten strukturert dokument sendes ikke. Når vurderingen sier ja, sender `BehandlingsflytKlient` en REST-forespørsel til `/api/hendelse/send`. Den inneholder saksnummer, journalpostreferanse, type, mottattid og eventuell strukturert melding. Selve dokumentfilene er ikke en del av dette kallet. Se [OverleverTilFagsystemSteg](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/forretningsflyt/steg/dokumentflyt/OverleverTilFagsystemSteg.kt), [DokumentOverleveringService](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/faktagrunnlag/saksbehandler/dokument/overlever/DokumentOverleveringService.kt) og [BehandlingsflytKlient](https://github.com/navikt/aap-postmottak-backend/blob/main/klienter/src/main/kotlin/no/nav/aap/postmottak/klient/behandlingsflyt/BehandlingsflytKlient.kt).

## Informasjon og integrasjoner

| Informasjon i postmottak | Bruk og skille |
|---|---|
| Innkommende journalpost | Mottaksstatus, årsak, brevkode, journalpostreferanse og eventuell regelvurdering. `EVALUERT` åpner for Fordeling; statusen er ikke et valg av fagsystem. |
| Journalpostgrunnlag | SAF-data om journalpost og dokumentvarianter brukes videre i behandlingene. Original JSON hentes fra SAF ved digitalisering; Kafka-hendelsen bærer ikke søknadsdokumentet. |
| Behandling | Fordeling, Journalføring og DokumentHåndtering er egne behandlinger med egne steg og jobber. Ikke alle journalposter går gjennom alle tre. |
| Fordelingsvurdering | `AvklarFordelingVurdering` lagrer systemvalg per behandling. Regelresultatet på journalposten beskriver utfallet fra hovedreglene. Det endelige valget kan i tillegg ta hensyn til kant-til-kant-vurderingen. |
| Øvrige vurderinger | Tema, sak, digitalisering og overlevering lagres for de relevante behandlingene. Grunnlag kan kopieres når Journalføring starter DokumentHåndtering. |

Se [innkommende journalpost](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/fordeler/InnkommendeJournalpost.kt), [fordelingsvurdering](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/fordeler/arena/AvklarFordelingVurdering.kt) og [SAF-mapping](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/faktagrunnlag/saksbehandler/dokument/JournalpostService.kt).

Postmottak **leser** journalposter og dokumenter via SAF, **oppdaterer** journalposter via dokarkiv, bruker person- og enhetsoppslag ved behov og kaller Arena- og behandlingsflyt-integrasjoner i de respektive løpene. Saksbehandler-API og tilgangskontroll er egne grensesnitt. Dette dokumentet er en flytbeskrivelse, ikke en full oversikt over alle eksterne kall eller tillatelser.

## Forbehold ved bruk av modellen

- Kafka-konsumentens kildekode er gjennomgått. Hvordan Joark publiserer hendelsene, og om Kafka-offset og databasejobber inngår i samme transaksjon, er ikke fastslått her.
- `AvklarFordelingSteg` er aktivt, mens det gamle *manuelle avklaringsbehovet* med samme navn er utfaset. Ikke tolk «AVKLAR_FORDELING er deprecated» som at automatisk Fordeling ikke kjører.
- Hoveddokument og dokumentet med originalvariant velges på ulike måter i kode. Beskriv dem ikke som samme dokument i alle tilfeller; se [Journalpost](https://github.com/navikt/aap-postmottak-backend/blob/main/flyt/src/main/kotlin/no/nav/aap/postmottak/journalpostogbehandling/journalpost/Journalpost.kt).
- Søknader og dokumenter kan inneholde personopplysninger. Verken faktisk dataklassifisering, lagringstid eller deployerte feature toggle-verdier er verifisert her. Bruk ikke saksdata i diagrammene.

Kildekontroll: 8. desember 2026. Lenker følger `main`, og koden der kan ha endret seg etter kontrollen. Kontroller nyere kode og faktisk deploykonfigurasjon før du bruker modellen til å beslutte ruting for en konkret sak.
