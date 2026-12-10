# § 11-30 Unntak fra melding om vedtak og forhåndsvarsel: lov og kode

**Kilder:** [Folketrygdloven § 11-30 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-30) og [Navs rundskriv R11-00, § 11-30](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_33). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-30.md` og `lovinfo/r11-00-11-30.md`. Kildene ble hentet 8. desember 2026.

## Kort om rundskrivet

Første ledd gir et avgrenset unntak fra å sende melding om vedtak om **stans** i utbetaling av AAP. Grunnen må åpenbart være kjent for medlemmet, Nav må ha gitt forhåndsvarsel, og stansen må skyldes ett av de uttømmende forholdene i bokstav a–h. Listen omfatter blant annet fravær, manglende melding, arbeid i full stilling, utenlandsopphold, verneplikt, straffegjennomføring og full sykepenge- eller uføreytelse. Rundskrivet presiserer at unntaket gjelder stans, ikke opphør. Ved opphør skal Nav sende melding om vedtak.

Andre ledd gjelder unntak fra forhåndsvarsel etter forvaltningsloven § 16 ved reduksjon av AAP etter § 11-9. Medlemmet må på forhånd være tilstrekkelig orientert om konsekvensene av pliktbruddet. Unntaket fra varsel er ikke beskrevet som et generelt unntak for andre vedtak.

## Kodekobling

**Ikke kartlagt.** Søk i `aap-behandlingsflyt` etter § 11-30 og begrepene stans, opphør, melding om vedtak og forhåndsvarsel fant ikke en implementasjon eller test som bekrefter unntakene i bestemmelsen. Søket gir ikke grunnlag for å fastslå at behandling ikke finnes i andre systemer eller som generell brev-/vedtaksfunksjonalitet. Ingen kodelenker er derfor tatt med.

## Ikke fastslått

Det er ikke fastslått hvordan systemet skiller prosessuelt mellom stans og opphør for disse unntakene, hvordan det dokumenterer forhåndsinformasjon, eller om § 11-9-unntaket brukes i en annen del av løsningen. Ingen relevante tester ble identifisert i det gjennomgåtte repoet. Teststatus: ingen relevante tester funnet eller kjørt.

Kildekontroll: 8. desember 2026. Kildene viser at lovteksten omfatter forhåndsvarsel ved reduksjon etter § 11-9, og rundskrivet avgrenser dette unntaket til slike reduksjonsvedtak. [Tilbake til oversikten](lov-og-kode.md).
