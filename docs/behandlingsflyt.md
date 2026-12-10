# Behandlingsflyt: sak, vedtak og utbetaling

`aap-behandlingsflyt` tar imot dokumenthendelser fra postmottak, knytter dokumentene til en sak og kjører behandlinger gjennom steg som vurderer grunnlag og avklaringsbehov. En behandling kan føre til vedtak og brev. Hvis det finnes tilkjent ytelse, kan en egen jobb sende utbetalingsgrunnlaget videre. [Søknaden](soknad-informasjonsmodell.md), [postmottak](postmottak.md) og [meldekort](meldekort.md) beskriver veiene inn.

Dette er en oversikt over Kelvin-løpet. Arena, detaljerte vilkårsvurderinger, egne klageflyter og utbetalingstjenestens interne behandling ligger utenfor. Beskrivelsen gjelder lokal kildekode, ikke verifisert produksjonsoppførsel.

## C4: systemkontekst

Systemet «Behandlingsflyt» omfatter sak og behandling, HTTP-API-er, mottak av Kafka-hendelser og behandlingens jobbmotor. Saksbehandlere arbeider via `aap-saksbehandling`. Innbyggerens søknad og meldekort kommer inn i behandlingsflyten som dokumenter via postmottak. Diagrammet viser systemgrenser, ikke at alle integrasjonene brukes i hver behandling.

```mermaid
flowchart LR
    innbygger["Innbygger"] -->|"Søknad og meldekort"| inn["Søknads- og meldekortløsningene"]
    inn -->|"Dokument i Joark"| post["AAP-postmottak"]
    saksbehandler["Saksbehandler"] --> saksfrontend["aap-saksbehandling"]
    post -->|"Sakskall og innsending via REST"| behandlingsflyt["aap-behandlingsflyt<br/>Sak og behandling i Kelvin"]
    dokument["aap-dokumentinnhenting"] -->|"Dokumenthendelse og andre API-kall"| behandlingsflyt
    saksfrontend -->|"Saksbehandling via API"| behandlingsflyt
    eksterne["Eksterne hendelseskilder<br/>PDL, Kabal og øvrige topics"] -->|"Kafka-hendelser"| behandlingsflyt
    behandlingsflyt -->|"Tilgangssjekk"| tilgang["aap-tilgang"]
    tilgang -->|"PIP-oppslag"| behandlingsflyt
    behandlingsflyt -->|"Oppdater oppgaver og gjør oppslag"| oppgave["aap-oppgave"]
    oppgave -->|"PIP-oppslag"| behandlingsflyt
    behandlingsflyt -->|"Bestill brev"| brev["aap-brev"]
    brev -->|"API-kall ved brevbehandling"| behandlingsflyt
    behandlingsflyt -->|"Oppdater perioder og timer"| meldekort["aap-meldekort-backend"]
    behandlingsflyt -->|"Tilkjent ytelse når aktuelt"| utbetal["aap-utbetal"]
    behandlingsflyt -->|"Behandlingsstatistikk"| statistikk["aap-statistikk"]
    behandlingsflyt -->|"Data til andre flater"| apiintern["aap-api-intern"]
    apiintern -->|"Leser behandlingsdata via API"| behandlingsflyt
    paw["paw-patrol"] -->|"Drifts-API"| behandlingsflyt
    behandlingsflyt -->|"Personoppslag"| pdl["PDL"]
```

`aap-utbetal` er et eget system. Behandlingsflyt overfører utbetalingsgrunnlag via REST, ikke en direkte databasekobling. Flere tjenester kaller også behandlingsflyt: `aap-tilgang` og `aap-oppgave` bruker PIP-API-et, mens brev, datadeling og drift bruker andre API-er. Kafka-boksen viser grupper av hendelser behandlingsflyt konsumerer; den navngir ikke produsenten for hvert topic. Kilder: [oppstart og konsumenter](https://github.com/navikt/aap-behandlingsflyt/blob/main/app/src/main/kotlin/no/nav/aap/behandlingsflyt/App.kt), [postmottaks klient](https://github.com/navikt/aap-postmottak-backend/blob/main/klienter/src/main/kotlin/no/nav/aap/postmottak/klient/behandlingsflyt/BehandlingsflytKlient.kt), [Nais-policy](https://github.com/navikt/aap-behandlingsflyt/blob/main/.nais/prod.yaml), [gatewayregistrering](https://github.com/navikt/aap-behandlingsflyt/blob/main/repository/src/main/kotlin/no/nav/aap/behandlingsflyt/integrasjon/DefaultGatewayProvider.kt) og [utbetalingsgateway](https://github.com/navikt/aap-behandlingsflyt/blob/main/repository/src/main/kotlin/no/nav/aap/behandlingsflyt/integrasjon/utbetaling/UtbetalingGatewayImpl.kt).

## C4: containere

Behandlingsflyt er **én kjørende Ktor-applikasjon** med HTTP-ruter, Kafka-konsumenter og jobbmotor. Appen bruker samme PostgreSQL-database gjennom tre tilkoblingspooler: `felles` for API/Kafka, migrering og oppstartsarbeid, `motor` for jobbmotoren og `pip` for tilgangsoppslag inn mot PIP-API-et. Jobbene er ikke en egen tjeneste. Kafka er en transport inn til appen. Diagrammet viser runtime-grensene, ikke Gradle-modulene.

```mermaid
flowchart LR
    post["aap-postmottak-backend"] -->|"REST: sakssøk, opprettelse og dokumenthendelse"| app["Behandlingsflyt<br/>Ktor-applikasjon: API, domene, motor og Kafka-konsumenter"]
    dokument["aap-dokumentinnhenting"] -->|"REST: dokumenthendelse og øvrige API-kall"| app
    frontend["aap-saksbehandling"] -->|"REST: saksbehandler-API"| app
    andre["Brev, api-intern og driftsklienter"] -->|"Andre HTTP-API-er"| app
    kafka["Kafka<br/>Innkommende domenetema"] -->|"Hendelser fra PDL, Kabal, tilbakekreving m.m."| app
    app <-->|"Sak, behandling, grunnlag, vedtak og jobber"| database[("PostgreSQL<br/>behandlingsflyt")]
    app -->|"Tilgangssjekk med brukerkontekst"| tilgang["aap-tilgang"]
    tilgang -->|"PIP-API"| app
    app -->|"REST med tjenestetoken"| oppgave["aap-oppgave"]
    oppgave -->|"PIP-API"| app
    app -->|"REST med tjenestetoken"| brev["aap-brev"]
    app -->|"REST med tjenestetoken"| meldekort["aap-meldekort-backend"]
    app -->|"REST med tjenestetoken"| utbetal["aap-utbetal"]
    app -->|"REST med tjenestetoken"| statistikk["aap-statistikk"]
    app -->|"REST med tjenestetoken"| apiintern["aap-api-intern"]
    app -->|"GraphQL over HTTP"| pdl["PDL"]
```

Appen legger API-rutene under Entra ID-autentisering; `/actuator` ligger utenfor denne rutegruppen. Dokumentmottaket `POST /api/hendelse/send` har en `azp`-allowlist for postmottak og dokumentinnhenting, ikke en app-rolle. Den separate ruten `POST /api/hendelse/sak/{saksnummer}/send` har ingen M2M-begrensning eller særskilt rolle i rutekonfigurasjonen. Den bruker brukertilgang, og koden har en TODO om en tilgangsbug. Denne ruten er ikke vist som en dokumentinngang i diagrammene. De undersøkte klientene i postmottak og dokumentinnhenting er ikke bekreftet som kallere. Hva brukertilgangen tillater her, er ikke verifisert. Ruten bør vurderes sikret eller fjernet i en egen kodeendring.

Postmottak kaller `POST /api/sak/ekstern/finn` med rollen `finn-sak` og `POST /api/sak/finnEllerOpprett` med rollen `opprett-sak`. Saksbehandler-API-ene bruker egne tilgangssjekker.

Nais tillater også `saksbehandling`, `paw-patrol` og `api-intern` som inbound uten app-roller; hva de kan gjøre avgjøres av rutene og tilgangskontrollen. Database, Kafka og Entra ID er vist som konfigurasjon i [appens oppstart](https://github.com/navikt/aap-behandlingsflyt/blob/main/app/src/main/kotlin/no/nav/aap/behandlingsflyt/App.kt), [mottaksrutene](https://github.com/navikt/aap-behandlingsflyt/blob/main/api/src/main/kotlin/no/nav/aap/behandlingsflyt/hendelse/MottattHendelseApi.kt), [saksrutene](https://github.com/navikt/aap-behandlingsflyt/blob/main/api/src/main/kotlin/no/nav/aap/behandlingsflyt/sakogbehandling/sak/flate/SaksApi.kt) og [Nais-manifestet](https://github.com/navikt/aap-behandlingsflyt/blob/main/.nais/prod.yaml). Dette er ikke kontroll av deployert tilgang eller intern tokenvalidering i bibliotekene.

## C4: komponenter

Gradle-modulene `app`, `api`, `behandlingsflyt` og `repository` kjører sammen i app-containeren. `kontrakt` inneholder datatyper og hendelses-DTO-er som også publiseres som bibliotek; den er ingen egen tjeneste. Diagrammet viser de interne komponentene som bærer hovedløpet. Det er ikke en opplisting av hver rute, hvert steg eller hver gateway.

```mermaid
flowchart LR
    post["Postmottak"] -->|"POST /api/hendelse/send"| rute["api: MottattHendelseApi"]
    frontend["Saksbehandling"] -->|"REST"| api["api: sak, flyt og avklaringsbehov"]
    post -->|"Finn / opprett sak, andre sakskall"| api
    pipklient["aap-tilgang / aap-oppgave"] -->|"PIP-kall"| pip["api: behandlingsflytPipApi"]
    kafka["Kafka"] --> konsument["api: Kafka-konsumenter"]
    rute --> mottak["behandlingsflyt: MottattHendelseService"]
    mottak -->|"Køer jobb"| jobber["behandlingsflyt: jobbutførere / motor"]
    konsument -->|"Registrerer hendelser / feilhåndtering"| mottak
    jobber --> sak["behandlingsflyt: sak og behandling"]
    sak --> flyt["behandlingsflyt: FlytOrkestrator / StegOrkestrator"]
    api --> flyt
    api --> auth["Tilgang-plugin: saks- og behandlingstilgang"]
    auth --> eksttilgang["aap-tilgang"]
    pip --> piprepo["repository: PIP-databasetilgang"]
    piprepo --> db
    flyt --> avklaring["behandlingsflyt: avklaringsbehov og grunnlag"]
    avklaring --> flyt
    flyt -->|"Fatte vedtak / brev / iverksette"| utled["behandlingsflyt: vedtak, brev- og utbetalingstjenester"]
    sak --> repo["repository: Postgres-implementasjoner"]
    avklaring --> repo
    jobber --> repo
    utled --> repo
    repo <--> db[("PostgreSQL: sak, behandling, jobb og grunnlag")]
    api -.->|"Enkelte API-er"| tilgang["repository: TilgangGatewayImpl"]
    tilgang --> eksttilgang
    jobber --> gateway["repository: integrasjonsgatewayer"]
    utled --> gateway
    gateway --> eksternt["Oppgave, brev, meldekort, utbetal, statistikk, PDL m.fl."]
```

Mottaksruten åpner databasetransaksjon, kaller domenetjenesten og svarer `202 Accepted`. Kafka-konsumentene registrerer også mottatte hendelser gjennom domenetjenestene; feil kan legges i en egen feiljobb. Motoren kjører stegene og sender stoppet behandling videre til egne jobber, blant annet for oppgave og statistikk. Oppgave-gatewayen har også synkrone oppslag fra API og domenet. Vedtak og brev er betingede steg i ulike flyter. Utbetaling sendes via en egen jobb når det finnes tilkjent ytelse; diagrammet betyr ikke at alle behandlinger gir utbetaling. Se [MottattHendelseApi](https://github.com/navikt/aap-behandlingsflyt/blob/main/api/src/main/kotlin/no/nav/aap/behandlingsflyt/hendelse/MottattHendelseApi.kt), [KabalKafkaKonsument](https://github.com/navikt/aap-behandlingsflyt/blob/main/api/src/main/kotlin/no/nav/aap/behandlingsflyt/hendelse/kafka/klage/KabalKafkaKonsument.kt), [FlytOrkestrator](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/flyt/FlytOrkestrator.kt), [BehandlingHendelseServiceImpl](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/hendelse/avløp/BehandlingHendelseServiceImpl.kt) og [PostgresRepositoryRegistry](https://github.com/navikt/aap-behandlingsflyt/blob/main/repository/src/main/kotlin/no/nav/aap/behandlingsflyt/repository/PostgresRepositoryRegistry.kt).

### Andre bekreftede grensesnitt

| Grense | Kodebevis | Avgrensning |
|---|---|---|
| Saksbehandler og andre HTTP-klienter | [Ruter i App.kt](https://github.com/navikt/aap-behandlingsflyt/blob/main/app/src/main/kotlin/no/nav/aap/behandlingsflyt/App.kt), [SaksApi](https://github.com/navikt/aap-behandlingsflyt/blob/main/api/src/main/kotlin/no/nav/aap/behandlingsflyt/sakogbehandling/sak/flate/SaksApi.kt), [Nais-policy](https://github.com/navikt/aap-behandlingsflyt/blob/main/.nais/prod.yaml) | Sakssøk/-opprettelse for postmottak med egne M2M-roller, saksbehandlerflyt og PIP-oppslag fra tilgang/oppgave. Brev, api-intern, dokumentinnhenting og drift kan også kalle API-et. |
| Kafka-hendelser inn | [Konsumentregistrering](https://github.com/navikt/aap-behandlingsflyt/blob/main/app/src/main/kotlin/no/nav/aap/behandlingsflyt/App.kt) | PDL, Kabal, tilbakekreving, sykepengevedtak, institusjonsopphold, uførevedtak og foreldrepenger. Konsumentene starter ikke lokalt. Produsentene bak alle temaene er ikke kontrollert. |
| Oppgaver og statistikk ut | [Oppgavegateway](https://github.com/navikt/aap-behandlingsflyt/blob/main/repository/src/main/kotlin/no/nav/aap/behandlingsflyt/integrasjon/oppgave/OppgavestyringGatewayImpl.kt), [statistikkgateway](https://github.com/navikt/aap-behandlingsflyt/blob/main/repository/src/main/kotlin/no/nav/aap/behandlingsflyt/integrasjon/statistikk/StatistikkGatewayImpl.kt) | REST fra jobber ved stopp og andre hendelser. Oppgavegatewayen har også synkrone oppslag for enhet, signatur og historikk. |
| Brev og utbetal | [BrevGateway](https://github.com/navikt/aap-behandlingsflyt/blob/main/repository/src/main/kotlin/no/nav/aap/behandlingsflyt/integrasjon/brev/BrevGateway.kt), [UtbetalingGatewayImpl](https://github.com/navikt/aap-behandlingsflyt/blob/main/repository/src/main/kotlin/no/nav/aap/behandlingsflyt/integrasjon/utbetaling/UtbetalingGatewayImpl.kt) | Separate tjenester: brevbestilling og overføring av tilkjent ytelse via REST. |
| Meldekort og datadeling | [MeldekortGatewayImpl](https://github.com/navikt/aap-behandlingsflyt/blob/main/repository/src/main/kotlin/no/nav/aap/behandlingsflyt/integrasjon/meldekort/MeldekortGatewayImpl.kt), [ApiInternGatewayImpl](https://github.com/navikt/aap-behandlingsflyt/blob/main/repository/src/main/kotlin/no/nav/aap/behandlingsflyt/integrasjon/datadeling/ApiInternGatewayImpl.kt) | REST til egne apper, blant annet for perioder, timer og saksopplysninger. |
| Personopplysninger og øvrige oppslag | [PdlGateway](https://github.com/navikt/aap-behandlingsflyt/blob/main/repository/src/main/kotlin/no/nav/aap/behandlingsflyt/integrasjon/pdl/PdlGateway.kt), [gatewayregistrering](https://github.com/navikt/aap-behandlingsflyt/blob/main/repository/src/main/kotlin/no/nav/aap/behandlingsflyt/integrasjon/DefaultGatewayProvider.kt) | PDL og blant annet Arena, dokarkiv, NORG, NOM og MEDL. Registrering av gateway betyr ikke at den kalles i hvert løp. |

## Fra dokument til behandling

```mermaid
flowchart LR
    post["Postmottak<br/>Fordelt til Kelvin"] --> hendelse["aap-behandlingsflyt<br/>Mottatt hendelse"]
    hendelse --> jobb["Håndter mottatt dokument<br/>Jobb"]
    jobb --> sak["Sak<br/>Saksnummer, person og rettighetsperiode"]
    jobb --> behov["Utled årsak og vurderingsbehov"]
    behov --> behandling["Finn eller opprett behandling"]
    behandling --> motor["Flytmotor<br/>Steg og faktagrunnlag"]
    motor --> avklaring["Avklaringsbehov<br/>Saksbehandler ved behov"]
    avklaring --> motor
    motor -->|"Ytelsesbehandling"| fatte["Fatte vedtak<br/>Lagrer vedtak når det skal fattes"]
    fatte --> iverksett["Iverksett vedtak<br/>Hopper over trukket / avbrutt"]
    iverksett -.->|"Tilkjent ytelse"| utbetaling["Utbetalingsjobb"]
    iverksett --> brev["Brevbehov og bestilling"]
    motor -.->|"Andre flyter kan ha brev uten ytelsesvedtak"| brev
```

Postmottak sender en innsending med saksnummer, journalpostreferanse, type, mottattid og eventuell strukturert melding. Behandlingsflyt kontrollerer om referansen allerede er håndtert og legger mottaket i jobbkø. Søknad blir til vurderingsbehovet `MOTTATT_SØKNAD`, meldekort til `MOTTATT_MELDEKORT`. Det betyr ikke at søknader og meldekort får samme behandlingstype. Se [MottattHendelseService](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/hendelse/mottak/MottattHendelseService.kt), [MottattHendelseUtleder](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/hendelse/mottak/MottattHendelseUtleder.kt) og [hendelsen fra postmottak](https://github.com/navikt/aap-postmottak-backend/blob/main/klienter/src/main/kotlin/no/nav/aap/postmottak/klient/behandlingsflyt/BehandlingsflytKlient.kt).

Mottaksjobben knytter dokumentet til en behandling og oppdaterer sakens rettighetsperiode når det er relevant. `BehandlingService.finnEllerOpprettBehandling` velger blant annet mellom førstegangsbehandling, ordinær revurdering og atomær revurdering. Den kan også legge nye vurderingsbehov til en åpen behandling. Meldekort kan behandles atomært eller legges til en åpen førstegangsbehandling; se [meldekortsiden](meldekort.md). Se [HåndterMottattDokumentService](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/hendelse/mottak/HåndterMottattDokumentService.kt), [BehandlingService](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/sakogbehandling/behandling/BehandlingService.kt) og [ProsesserBehandlingService](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/prosessering/ProsesserBehandlingService.kt).

## Sak, behandling og flytmotor

`Sak` knytter saksnummer til person og rettighetsperiode. Hver `Behandling` har egen referanse, type, status, vurderingsbehov og aktivt steg, og kan peke på forrige behandling. En ny revurdering kan kopiere relevante grunnlag fra forrige behandling; grunnlagene er derfor ikke det samme som én løpende oppdaterbar rad per sak. Se [Sak](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/sakogbehandling/sak/Sak.kt), [Behandling](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/sakogbehandling/behandling/Behandling.kt) og [BehandlingService](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/sakogbehandling/behandling/BehandlingService.kt).

Motoren forbereder behandlingen, oppdaterer faktagrunnlag og kjører steg i behandlingsflytens rekkefølge. Nye opplysninger kan tilbakeføre behandlingen til et tidligere steg. Der et avklaringsbehov må løses, stopper motoren og sender hendelse om behandlingen. Etter løsning kan den fortsette. Ordinære behandlinger legges i jobbkø; atomære behandlinger kjøres samlet før en eventuell åpen behandling gjenopptas. Se [FlytOrkestrator](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/flyt/FlytOrkestrator.kt), [StegOrkestrator](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/flyt/steg/StegOrkestrator.kt) og [ProsesserBehandlingService](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/prosessering/ProsesserBehandlingService.kt).

Behandlingsstatus er `OPPRETTET`, `UTREDES`, `IVERKSETTES` eller `AVSLUTTET`. Kodefunksjonen `erAvsluttet()` regner også `IVERKSETTES` som avsluttet for sine formål, men det er ikke den samme enum-verdien som `AVSLUTTET`. Sakens eldre statusfelt finnes i databasen, men sakstatus i kontrakten er utfaset. Avklaringsbehov har egne statuser og er ikke det samme som behandlingsstatus. Se [behandlingsstatus](https://github.com/navikt/aap-behandlingsflyt/blob/main/kontrakt/src/main/kotlin/no/nav/aap/behandlingsflyt/kontrakt/behandling/Status.kt), [utfaset sakstatus](https://github.com/navikt/aap-behandlingsflyt/blob/main/kontrakt/src/main/kotlin/no/nav/aap/behandlingsflyt/kontrakt/sak/Status.kt) og [AvklaringsbehovService](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/avklaringsbehov/AvklaringsbehovService.kt).

## Vedtak, brev og utbetaling

`FatteVedtakSteg` avstemmer behovet `FATTE_VEDTAK`. Steget lagrer et vedtak når vurderingen er tilstrekkelig og behandlingstypen tilsier et ytelsesvedtak. Trukket søknad og avbrutt revurdering gir ikke slikt vedtak; noen andre behandlingstyper lagrer heller ikke ytelsesvedtak. Totrinnskontroll kan kreve at et avklaringsbehov løses først. Se [FatteVedtakSteg](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/FatteVedtakSteg.kt) og [Vedtak](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vedtak/Vedtak.kt).

`MeldingOmVedtakBrevSteg` finner brevbehov og bestiller vedtaksbrev når betingelsene er oppfylt. Brevbestillingen har egen referanse og status; manuelle brev kan kreve forhåndsvisning og ferdigstilling. Brevsteget finnes også i flyter uten lagret ytelsesvedtak. Trukket klage og avbrutt aktivitetspliktbehandling hindrer bestilling her, og migrering fra Arena skal ikke sende vedtaksbrev fra steget. Se [MeldingOmVedtakBrevSteg](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/MeldingOmVedtakBrevSteg.kt) og [BrevbestillingService](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/brev/bestilling/BrevbestillingService.kt).

I ytelsesflyter med dette steget hopper `IverksettVedtakSteg` over trukket søknad og avbrutt revurdering. For behandlinger som går videre, forventer steget et vedtak. Hvis steget kan utlede tilkjent ytelse, legger det en egen jobb for utbetaling i kø. Jobben er knyttet til saken, og velger siste behandling med fattet vedtak når den kjører. Et vedtak fører derfor ikke nødvendigvis til at en utbetalingsmelding sendes. Selve utbetalingstjenestens interne flyt er ikke vist her. Se [IverksettVedtakSteg](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/IverksettVedtakSteg.kt), [IverksettUtbetalingJobbUtfører](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/prosessering/IverksettUtbetalingJobbUtfører.kt) og [UtbetalingService](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/utbetaling/UtbetalingService.kt).

## Informasjonsmodell

Denne modellen beskriver informasjonen behandlingsflyt bruker, ikke ruter, steg eller databasetabeller. Den skiller opplysninger som utløser en vurdering fra avklaringer som må gjøres, og et beregnet ytelsesgrunnlag fra en faktisk utbetaling. [Tabellutvalget nedenfor](#databasen-bak-hovedflyten) viser i stedet fysiske fremmednøkler.

```mermaid
flowchart LR
    person["Person<br/>Identiteter"] -->|"Kan ha 0..n"| sak["Sak<br/>Saksnummer og rettighetsperiode"]
    sak -->|"Har 0..n"| behandling["Behandling<br/>Referanse, type og status"]
    behandling -.->|"Kan bygge på forrige behandling"| behandling
    sak -->|"Har 0..n"| dokument["Mottatt dokument<br/>Referanse, type og tidspunkt for mottak"]
    dokument -.->|"Kan knyttes til en behandling"| behandling
    behandling -->|"Har 0..n"| vurderingsbehov["Vurderingsbehov<br/>Hva som må vurderes"]
    behandling -->|"Har 0..n"| avklaringsbehov["Avklaringsbehov<br/>Hva som må avklares"]
    avklaringsbehov -->|"Har 0..n"| endring["Endring<br/>Status og historikk"]
    behandling -->|"Bruker aktive versjoner av"| grunnlag["Faktagrunnlag og vurderinger<br/>Flere grunnlagsfamilier"]
    grunnlag -.->|"Brukes til å utlede"| ytelse["Tilkjent ytelse<br/>Aktivt periodegrunnlag"]
    behandling -->|"Kan ha 0..1"| vedtak["Vedtak<br/>Tidspunkt og virkningstidspunkt"]
    behandling -->|"Kan ha 0..n"| brev["Brevbestilling<br/>Type, referanse og status"]
    behandling -->|"Kan ha 0..1 aktivt grunnlag"| ytelse
    ytelse -->|"Omfatter perioder"| perioder["Tilkjente perioder<br/>Dagsats, gradering og utbetalingsdato"]
    ytelse -.->|"Kan danne grunnlag for melding"| utbetal["aap-utbetal<br/>Eget system"]
```

Heltrukne linjer viser tilhørighet eller innhold. Stiplede linjer viser valgfrie koblinger og utledning, **ikke nødvendigvis fremmednøkler**. `Faktagrunnlag og vurderinger` er en samling av ulike domeneobjekter, ikke én tabell. Hver behandling kan bruke aktive grunnlag som peker mot tidligere vurderinger; en revurdering trenger ikke opprette nye kopier av alle vurderingsradene. Pilen til `aap-utbetal` viser overføring av grunnlag, ikke at en utbetaling er gjennomført. Se [GrunnlagKopierer](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/GrunnlagKopierer.kt), [FatteVedtakSteg](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/FatteVedtakSteg.kt) og [UtbetalingService](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/utbetaling/UtbetalingService.kt).

| Begrep | Betydning og grense |
|---|---|
| Person og sak | En sak gjelder én person og har saksnummer og rettighetsperiode. En person kan ha flere saker. Identiteter er egne data, ikke saksnummer. Se [Sak](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/sakogbehandling/sak/Sak.kt) og [personens identiteter i skjemaet](behandlingsflyt.sql). |
| Behandling | Én gjennomføring av en flyt på en sak. Behandlingen har referanse, status og eventuelt en forrige behandling; «én åpen ytelsesbehandling per sak» er en tjenesteregel, ikke en generell databasebegrensning. Se [Behandling](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/sakogbehandling/behandling/Behandling.kt) og [BehandlingService](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/sakogbehandling/behandling/BehandlingService.kt). |
| Mottatt dokument | Registrering på en sak med referanse og dokumenttype. Det kan knyttes til en behandling når mottaksjobben velger riktig behandling; et dokument er ikke selve journalpostfilen. Se [HåndterMottattDokumentService](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/hendelse/mottak/HåndterMottattDokumentService.kt). |
| Vurderingsbehov | Hva behandlingen skal vurdere, for eksempel mottatt søknad eller meldekort. En behandlingsårsak kan være knyttet til behovet, men er et eget begrep. Se [MottattHendelseUtleder](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/hendelse/mottak/MottattHendelseUtleder.kt). |
| Avklaringsbehov og endring | Avklaringsbehovet er oppgaven som må løses i et steg. Endringene er historikken for det samme behovet, ikke nye behov. Se [AvklaringsbehovService](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/avklaringsbehov/AvklaringsbehovService.kt). |
| Faktagrunnlag og vurderinger | Flere familier med egne aktive grunnlag og vurderinger. Et aktivt grunnlag i ny behandling er ikke nødvendigvis en ny vurdering gjort der; historiske versjoner kan ligge igjen. Se [GrunnlagKopierer](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/GrunnlagKopierer.kt). |
| Vedtak og brevbestilling | En behandling kan ha høyst ett lagret vedtak og flere brevbestillinger. Brevbestillingen er ikke brevet. Brev kan bestilles også i en flyt uten lagret ytelsesvedtak. Se [Vedtak](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vedtak/Vedtak.kt) og [Brevbestilling](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/brev/bestilling/Brevbestilling.kt). |
| Tilkjent ytelse | Beregnet periodegrunnlag: høyst ett **aktivt** snapshot per behandling, mens tidligere inaktive versjoner kan finnes. Vedtak uten aktivt, ikke-tomt ytelsesgrunnlag gir ikke automatisk utbetalingsjobb. Koden lagrer ikke en egen utbetalingsreferanse for dette kallet; tjenesten sender data videre til `aap-utbetal`. Se [IverksettVedtakSteg](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/IverksettVedtakSteg.kt) og [UtbetalingGatewayImpl](https://github.com/navikt/aap-behandlingsflyt/blob/main/repository/src/main/kotlin/no/nav/aap/behandlingsflyt/integrasjon/utbetaling/UtbetalingGatewayImpl.kt). |

`docs/behandlingsflyt.sql` er et lokalt skjemauttrekk. Det underbygger blant annet fremmednøklene `sak.person_id`, `behandling.sak_id` og `mottatt_dokument.sak_id`, en unik indeks på `vedtak.behandling_id` og en delvis unik indeks for aktiv `tilkjent_ytelse` per behandling. Dette er **databasebegrensninger**. Pilen fra vurderinger til ytelse er derimot en beregning i kode, ikke en generell fremmednøkkel mellom begrepene. Eksempelverdier for ident, helseopplysninger eller utbetalingsbeløp er ikke tatt med.

## Databasen bak hovedflyten

`docs/behandlingsflyt.sql` er et skjemauttrekk med tabeller og begrensninger fra Flyway-migrasjonene. Skjemaet har også grunnlag for vilkårsvurderinger, historikk og motorjobber. Diagrammet nedenfor er avgrenset til kjernen for mottak, sak, behandling, avklaringsbehov, vedtak, brev og utbetaling. Det skal ikke leses som et diagram over alle tabellene eller alle fremmednøklene til tabellene som vises. Relasjonene som er tegnet, er deklarerte fremmednøkler; opplysninger som bare er koblet i applikasjonskode, er ikke tegnet som FK.

```mermaid
erDiagram
    person ||--o{ sak : "sak_person_id_fkey"
    sak ||--o{ behandling : "behandling_sak_id_fkey"
    behandling ||--o{ vurderingsbehov : "aarsak_til_behandling_behandling_id_fkey"
    behandling ||--o{ avklaringsbehov : "avklaringsbehov_behandling_id_fkey"
    avklaringsbehov ||--o{ avklaringsbehov_endring : "avklaringsbehov_endring_avklaringsbehov_id_fkey"
    sak ||--o{ mottatt_dokument : "mottatt_dokument_sak_id_fkey"
    behandling |o--o{ mottatt_dokument : "mottatt_dokument_behandling_id_fkey"
    behandling ||--o| vedtak : "vedtak_behandling_id_fkey"
    behandling ||--o{ brevbestilling : "brevbestilling_behandling_id_fkey"
    behandling ||--o{ tilkjent_ytelse : "tilkjent_ytelse_behandling_id_fkey"
    person { bigint id PK }
    sak { bigint id PK
          varchar saksnummer
          bigint person_id FK
          daterange rettighetsperiode
          varchar status }
    behandling { bigint id PK
                 bigint sak_id FK
                 uuid referanse UK
                 varchar status
                 varchar type
                 bigint forrige_id FK }
    vurderingsbehov { bigint id PK
                      bigint behandling_id FK
                      bigint behandling_aarsak_id FK
                      varchar aarsak }
    avklaringsbehov { bigint id PK
                     bigint behandling_id FK
                     varchar definisjon }
    avklaringsbehov_endring { bigint id PK
                             bigint avklaringsbehov_id FK
                             varchar status }
    mottatt_dokument { bigint id PK
                       bigint sak_id FK
                       bigint behandling_id FK
                       varchar type
                       text referanse }
    vedtak { bigint id PK
             bigint behandling_id FK,UK
             timestamp vedtakstidspunkt }
    brevbestilling { bigint id PK
                     bigint behandling_id FK
                     varchar type_brev
                     varchar status }
    tilkjent_ytelse { bigint id PK
                      bigint behandling_id FK
                      boolean aktiv }
```

Dette er et **utvalg av kolonnene**. `behandling.forrige_id` er også en fremmednøkkel til `behandling.id`, men selvsammenhengen er ikke tegnet for å holde oversikten lesbar. `vurderingsbehov.behandling_aarsak_id` peker på den utelatte tabellen `behandling_aarsak`; derfor er kolonnen merket `FK` uten relasjonslinje. `jobb` er utelatt fra dette diagrammet selv om jobber styrer prosessering og utbetaling; tabellen har FK-ene `oppgave_sak_id_fkey` og `oppgave_behandling_id_fkey`. Eksakte typer, øvrige FK-er og indeksdefinisjoner står i `docs/behandlingsflyt.sql`. [Den komplette SQL-eksporten](behandlingsflyt.sql) inneholder feltnavn for personopplysninger, men ingen saksverdier.

For et annet utvalg kan du generere et Mermaid-diagram fra samme dump, uten å endre SQL-filen:

```bash
python3 docs/sql-to-mermaid.py docs/behandlingsflyt.sql \
  --include person,sak,behandling,vedtak \
  --output docs/behandlingsflyt-utvalg.md
```

Skriptet tar også med indekser for de valgte tabellene. Ekskluderte tabeller får ingen relasjonslinjer, men FK-kolonner kan fortsatt være merket `FK`. Store utvalg gir store diagrammer; bruk SQL-filen for fullstendig skjema og kontroller resultatet i forhåndsvisningen.

## Kontroll og forbehold

- Denne siden beskriver Kelvin-grenen etter postmottak. Ikke alle mottatte dokumenter gir vedtak, brev eller utbetalingsjobb.
- Behandlingsreglene er mer detaljerte enn hoveddiagrammet. Saksbehandlerens vurderinger og egne flyter for klage, utenlandsopphold og andre hendelser er ikke tegnet.
- Kildekoden viser ikke hvilke toggles og integrasjoner som faktisk er aktive i prod. Ikke bruk faktiske identifikatorer, navn eller saksopplysninger som eksempler i diagrammer eller logger.
- Testene [MottattHendelseUtlederTest](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/hendelse/mottak/MottattHendelseUtlederTest.kt), [FatteVedtakStegTest](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/FatteVedtakStegTest.kt) og [MeldingOmVedtakBrevStegTest](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/MeldingOmVedtakBrevStegTest.kt) er kildeankre, ikke tester som er kjørt her.

Kildekontroll: 8. desember 2026. Lenker går til `main`, som kan ha endret seg etter gjennomgangen. Den lokale SQL-eksporten er et øyeblikksbilde; en lokal endring i den første Flyway-migrasjonen i `aap-behandlingsflyt` ble observert, men er ikke gjort som del av denne dokumentasjonen.
