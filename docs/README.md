# Dokumentasjon for AAP-workspace

Her finner du oversikter over AAP-tjenestene, flytene mellom dem og koblingen mellom folketrygdloven kapittel 11 og kildekoden. Dokumentene beskriver undersøkt kode og kilder, ikke nødvendigvis oppførselen i produksjon.

## Les dokumentene

Åpne Markdown-filene direkte på GitHub, eller start den lokale dokumentvisningen fra roten av workspacet (krever Node.js):

```sh
./docs/start.sh
```

Åpne deretter <http://127.0.0.1:5000/>. Første visning krever nett for Markdown- og Mermaid-bibliotekene. Stopp serveren med `./docs/stop.sh`.

## Innhold

- [Søknad til postmottak](soknad-informasjonsmodell.md) viser informasjonsmodellen og veien inn i systemet.
- [Postmottak](postmottak.md) beskriver mottak, fordeling og overlevering.
- [Meldekort](meldekort.md) beskriver utfylling og behandling.
- [Oppgaver og arbeidsliste](oppgave.md) beskriver `aap-oppgave`.
- [Saksbehandling](saksbehandling.md) viser et C4-containerdiagram for `aap-saksbehandling`.
- [Behandlingsflyt](behandlingsflyt.md) beskriver sak, vedtak og utbetaling.
- [Lov og kode](lov-og-kode.md) er inngangen til kartleggingen av folketrygdloven kapittel 11, med lenker til hver paragraf.

Ved faglige eller juridiske vurderinger må du kontrollere gjeldende lovtekst og rundskriv. Kodehenvisningene alene fastslår ikke hvordan bestemmelsene skal tolkes.
