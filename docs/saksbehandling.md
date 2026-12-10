# aap-saksbehandling: flyt og C4-containerdiagram

`aap-saksbehandling` er saksbehandlerens Next.js-app. Her finner saksbehandleren oppgaver og arbeider i behandlingene. `aap-oppgave` har oppgavelister og plukking av oppgaver; `aap-behandlingsflyt` eier behandlingen, stegene og avklaringsbehovene. Diagrammet nedenfor viser **direkte relasjoner fra frontenden**, ikke trafikken mellom backendtjenestene.

## Fra oppgave til behandling

1. [Oppgavesiden](https://github.com/navikt/aap-saksbehandling/blob/main/app/oppgave/page.tsx) henter enheter og viser oppgavelisten. Listen har fanene «Ledige oppgaver», «Mine oppgaver», «Alle oppgaver» og «Gosys-oppgaver» i [`OppgaveListe`](https://github.com/navikt/aap-saksbehandling/blob/main/components/oppgaveliste/OppgaveListe.tsx).
2. Når saksbehandleren velger «Behandle», sjekker [`LedigeOppgaverMeny`](https://github.com/navikt/aap-saksbehandling/blob/main/components/oppgaveliste/ledigeoppgaver/ledigeoppgavermeny/LedigeOppgaverMeny.tsx#L35-L64) om oppgaven allerede er tildelt. Deretter forsøker den å plukke oppgaven og navigerer til behandlingen ved vellykket svar. [Serverruten for plukking](https://github.com/navikt/aap-saksbehandling/blob/main/app/oppgave/api/oppgave/plukk-oppgave/route.ts) kaller oppgavetjenesten. Hvis oppgaven ikke kan plukkes, viser grensesnittet en melding eller dialog i stedet for å gå videre.
3. [Behandlingssiden](https://github.com/navikt/aap-saksbehandling/blob/main/app/saksbehandling/sak/%5Bsaksnummer%5D/%5Bbehandlingsreferanse%5D/%5BaktivGruppe%5D/page.tsx) henter behandlingen. Når behandlingsflyten må forberedes, venter [`ForberedBehandling`](https://github.com/navikt/aap-saksbehandling/blob/main/components/behandling/ForberedBehandling.tsx) på prosessering før den viser siden. Ved feil i prosesseringen vises et varsel. En prosessering som fortsatt jobber, kan føre til at siden vises i lesemodus.
4. [`BehandlingPage`](https://github.com/navikt/aap-saksbehandling/blob/main/components/behandling/BehandlingPage.tsx) henter flyten og sender valgt steggruppe til [`OppgaveKolonne`](https://github.com/navikt/aap-saksbehandling/blob/main/components/oppgavekolonne/OppgaveKolonne.tsx), som velger riktig grensesnitt for steget. Hvis steget ennå ikke er vurdert, vises dette i stedet for et skjema.
5. Når saksbehandleren svarer på et avklaringsbehov, sender [serverruten for å løse behov](https://github.com/navikt/aap-saksbehandling/blob/main/app/saksbehandling/api/behandling/los-behov/route.ts) svaret videre til `aap-behandlingsflyt`. Diagrammet viser ikke beslutningsreglene eller hvordan flyten fortsetter etter svaret. Se [behandlingsflyt](behandlingsflyt.md) for backendens egne steg og jobbmotor.

## Containerdiagram

Appen består av både brukergrensesnitt, serverkomponenter og serverruter i **én Next.js-container**. BFF-rutene er ikke en egen deployet tjeneste. Pilene ut fra appen viser kall som er identifisert i frontendens tjenesteklienter.

```mermaid
flowchart LR
    bruker["Saksbehandler<br/>Nettleser"]
    entra["Entra ID<br/>Innlogging"]
    sidecar["Nais Azure-sidecar<br/>Autentisering"]
    app["aap-saksbehandling<br/>Next.js: grensesnitt og serverruter"]

    oppgave["aap-oppgave<br/>Oppgaver og reservasjon"]
    flyt["aap-behandlingsflyt<br/>Sak, behandling og avklaringsbehov"]
    tilgang["aap-tilgang<br/>Tilgangssjekk"]
    dokument["aap-dokumentinnhenting<br/>Saksdokumenter"]
    post["aap-postmottak-backend<br/>Postmottak"]
    gosys["Gosys oppgave-API<br/>Oppgaver"]
    kodeverk["Kodeverk API<br/>Kodeverk"]
    apiintern["aap-api-intern<br/>Arena-oppslag"]
    endringslogg["Endringslogg<br/>Endringshistorikk"]
    ainnt["Arbeid og inntekt<br/>Oppslag for viderekobling"]

    bruker -->|"HTTPS"| sidecar
    sidecar <-->|"Innlogging"| entra
    sidecar -->|"Autentisert trafikk"| app

    app -->|"Henter og plukker oppgaver"| oppgave
    app -->|"Henter flyt og sender svar"| flyt
    app -->|"Sjekker tilgang"| tilgang
    app -->|"Henter dokumenter"| dokument
    app -->|"Viser og behandler post"| post
    app -->|"Henter oppgaver"| gosys
    app -->|"Henter kodeverk"| kodeverk
    app -->|"Henter Arena-opplysninger"| apiintern
    app -->|"Henter endringslogg"| endringslogg
    app -->|"Henter adresse for viderekobling"| ainnt
```

## Innlogging og tilgang

[Produksjonsmanifestet](https://github.com/navikt/aap-saksbehandling/blob/main/.nais/prod-gcp.yaml#L37-L59) aktiverer Entra ID og en Azure-sidecar med automatisk innlogging. Manifestet navngir ikke sidecaren Wonderwall. Frontendens [`proxy.ts`](https://github.com/navikt/aap-saksbehandling/blob/main/proxy.ts) sender nettlesertrafikk uten token til innlogging og returnerer 401 for API-kall uten token. [Tokenklienten](https://github.com/navikt/aap-saksbehandling/blob/main/lib/services/token.ts#L35-L55) validerer innkommende token og ber om Entra OBO-token ved backend-kall med brukerkontekst.

Innlogging er ikke det samme som tilgang til en bestemt behandling. Frontenden har et [kall til `aap-tilgang`](https://github.com/navikt/aap-saksbehandling/blob/main/lib/services/tilgangservice/tilgangsService.ts#L15-L27) som sender behandlingsreferanse, avklaringsbehovskode og operasjonen `SAKSBEHANDLE`. Diagrammet viser dette kallet, men gir ikke alene grunnlag for å beskrive alle tilgangskontroller i backendtjenestene.

## Hva integrasjonene brukes til

| Tjeneste | Direkte bruk i frontenden |
| --- | --- |
| [`aap-oppgave`](https://github.com/navikt/aap-saksbehandling/blob/main/lib/services/oppgaveservice/oppgaveservice.ts) | Henter oppgaver og enheter, plukker eller tildeler oppgaver. |
| [`aap-behandlingsflyt`](https://github.com/navikt/aap-saksbehandling/blob/main/lib/services/saksbehandlingservice/saksbehandlingService.ts) | Henter sak og behandlingsflyt, forbereder behandling og mottar svar på avklaringsbehov. |
| [`aap-tilgang`](https://github.com/navikt/aap-saksbehandling/blob/main/lib/services/tilgangservice/tilgangsService.ts) | Sjekker saksbehandlers tilgang til behandling. |
| [`aap-dokumentinnhenting`](https://github.com/navikt/aap-saksbehandling/blob/main/lib/services/dokumentinnhentingservice/dokumentinnhentingservice.ts) | Henter dokumenter knyttet til saken. |
| [`aap-postmottak-backend`](https://github.com/navikt/aap-saksbehandling/blob/main/lib/services/postmottakservice/postmottakservice.ts) | Gir postmottaksflaten data og sender handlinger fra den. |
| [Gosys oppgave-API](https://github.com/navikt/aap-saksbehandling/blob/main/lib/services/gosysservice/gosysService.ts) | Henter Gosys-oppgaver for egen fane i oppgavelisten. |
| [Kodeverk API](https://github.com/navikt/aap-saksbehandling/blob/main/lib/services/kodeverkservice/kodeverkService.ts) | Henter blant annet postnummer og landkoder. |
| [`aap-api-intern`](https://github.com/navikt/aap-saksbehandling/blob/main/lib/services/apiinternservice/apiInternService.ts) | Slår opp Arena-saker og vedtak. |
| [Endringslogg](https://github.com/navikt/aap-saksbehandling/blob/main/lib/services/endringsloggservice/endringsloggService.ts) | Henter endringshistorikk. |
| [Arbeid og inntekt](https://github.com/navikt/aap-saksbehandling/blob/main/app/saksbehandling/api/ainntekt/route.ts) | Returnerer en adresse som saksbehandleren kan viderekobles til. Ruten slår opp personident fra saken før den ber om adressen; den henter ikke inntektsdata direkte. |

## Hva diagrammet ikke viser

Dette er et C4-inspirert containerdiagram i Mermaid. Det er ikke en oversikt over alle kall i en bestemt behandling. Trafikk **mellom** backendtjenestene og deres datalagring er utelatt. Appen har ingen direkte databasekobling i den undersøkte [Nais-konfigurasjonen](https://github.com/navikt/aap-saksbehandling/blob/main/.nais/prod-gcp.yaml). Nais-policy viser tillatte forbindelser; klientkoden ovenfor viser hvilke kall som finnes. Produksjonstrafikk er ikke kontrollert.

For et større bilde av hvordan vedtak, brev og utbetaling håndteres etter behandling, se [behandlingsflyt](behandlingsflyt.md). For innkommende dokumenter, se [postmottak](postmottak.md).
