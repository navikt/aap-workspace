# § 11-1 Formål: lov og kode

**Kilder:** [Lovtekst hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-1) og [Navs rundskriv R11-00, § 11-1](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_2). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-1.md` og `lovinfo/r11-00-11-1.md`. Rundskrivet beskriver Navs forståelse av formålet; det er ikke selve lovteksten.

## Kort om rundskrivet

[Rundskrivet til § 11-1 hos Lovdata](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_2) beskriver formålet som støtte til livsopphold når arbeidsevnen er nedsatt på grunn av sykdom, skade eller lyte. Det nevner aktiv behandling, arbeidsrettede tiltak og annen oppfølging med sikte på arbeid. Behandlingen, tiltaket eller oppfølgingen trenger ikke å være påbegynt: rundskrivet omtaler også **behovet for** dette. Det viser videre til vilkårene i [§ 11-5](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-5) og [§ 11-6](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-6). Behovet alene gir ikke grunnlag for å slå fast at alle vilkårene for ytelsen er oppfylt. Dette er Navs omtale av formålet, ikke en kontroll av kode.

**Kodekobling: hjemmelstekst med forbehold i kodekommentaren, ikke bekreftet operativ regel.** I gjennomgangen fant vi én direkte henvisning til § 11-1 i `aap-behandlingsflyt`, i [`Avslagsårsak.MANGLENDE_DOKUMENTASJON`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/delvurdering/vilkårsresultat/Avslagsårsak.kt#L11-L13). Hjemmelsteksten oppgir både § 21-3 og § 11-1, men kodekommentaren sier: «Dette er neppe rett med 11-1». Denne henvisningen må derfor **ikke** brukes som bevis for at formålsbestemmelsen er implementert eller som bekreftet hjemmel for avslag.

**Kilde til kodeblokken:** [`aap-behandlingsflyt/.../Avslagsårsak.kt`, linje 13](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/delvurdering/vilkårsresultat/Avslagsårsak.kt#L13). Den viser hjemmelstekst med kodekommentarens forbehold, ikke en operativ § 11-1-vurdering.

```kotlin
MANGLENDE_DOKUMENTASJON(kode = "21-3", hjemmel = "§ 21-3, § 11-1", Avslagstype.UKJENT), // FIXME: Dette er neppe rett med 11-1,
```

Utdraget viser hvorfor hjemmelsteksten er merket som usikker. Det beskriver ikke en egen vurdering av formålet i § 11-1.

| Kontrollpunkt | Status |
|---|---|
| Direkte paragrafhenvisning i kode | Funnet i `Avslagsårsak`, med forbehold i koden. |
| Operativ regel for § 11-1 | Ikke kartlagt. |
| Dekning av lovtekst og rundskriv i koden | Ikke vurdert. |

Bruk oppdatert lovtekst og rundskriv ved faglig eller juridisk vurdering. Kildekontroll av de lokale lov- og rundskrivsfilene og kodeankeret for § 11-1: 8. desember 2026. Kodelenker følger `main` og kan vise nyere kode enn den som ble gjennomgått. [Tilbake til oversikten](lov-og-kode.md).
