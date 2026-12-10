# § 11-10 Meldeplikt: lov og kode

**Kilder:** [Folketrygdloven § 11-10 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-10) og [Navs rundskriv R11-00, § 11-10](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_12). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-10.md` og `lovinfo/r11-00-11-10.md`. Meldeplikten her er ikke dagsatsreduksjonen for aktivitetspliktbrudd i [§ 11-9](lov-og-kode-11-9.md).

## Kort om rundskrivet

[Rundskrivet](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_12) beskriver melding hver fjortende dag og opplysninger som har betydning for ytelsen. Det omtaler fast meldedag, frist og virkningen av for sen eller manglende innsending. Ved rimelig grunn kan etterbetaling være aktuelt; årsaken skal vurderes konkret. Rundskrivet beskriver helt eller delvis fritak fra **selv å sende meldekort** når plikten er unødig tyngende. Fritaket opphever ikke den alminnelige opplysningsplikten: opplysninger må fortsatt gis etter avtalt løsning eller når forhold endres. Nav skal også vurdere fritak på eget initiativ, og ved gjentatte brudd vurdere retten til ytelsen på nytt.

## Kodekobling

**Operativ håndtering av meldedato og perioder.** [`MeldepliktRegel`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/meldeplikt/MeldepliktRegel.kt) har eksplisitt henvisning til § 11-10. Kommer et meldekort etter fristen, deler regelen perioden ved innsendingsdatoen. Den skiller også mellom registrert fritak, overstyring for rimelig grunn og meldt seg. Se [MeldepliktRegel, vurderingene](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/meldeplikt/MeldepliktRegel.kt#L197-L259) og [FritakMeldepliktSteg](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/meldeplikt/FritakMeldepliktSteg.kt).

**Kilde til kodeblokken:** [`aap-behandlingsflyt/.../MeldepliktRegel.kt`, linje 248–255](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/meldeplikt/MeldepliktRegel.kt#L248-L255). Utdraget viser hvordan tidslinjen deles etter sen innsending, ikke om det foreligger rimelig grunn eller rett til etterbetaling.

```kotlin
                        Segment(
                            Periode(meldeperiode.fom, førsteDokument.fom().minusDays(1)),
                            MeldepliktVurdering.IkkeMeldtSeg,
                        ),
                        Segment(
                            Periode(førsteDokument.fom(), meldeperiode.tom),
                            førsteDokument.verdi,
                        )
```

[`UnderveisService`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/underveis/UnderveisService.kt#L134-L140) setter meldepliktgradering per underveisperiode ut fra meldepliktutfallet. [`aap-meldekort-backend`](https://github.com/navikt/aap-meldekort-backend/blob/main/meldekortdomene/src/main/kotlin/no/nav/aap/kelvin/KelvinSakService.kt#L92-L118) viser perioder og håndterer fullt fritak i brukerflyten. Dette er støtte for innsending, ikke en selvstendig juridisk vurdering av rimelig grunn. [MeldepliktRegelTest](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/meldeplikt/MeldepliktRegelTest.kt) og [BeregnTilkjentYtelseTest](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/tilkjentytelse/BeregnTilkjentYtelseTest.kt) er testankre; testene er lest, ikke kjørt.

## Ikke fastslått

Kodeankrene bekrefter ikke at alle rundskrivets kriterier for rimelig grunn, dokumentasjon, klage eller etterbetaling håndheves i samme løp. Det er heller ikke bekreftet at fritak oppdages på eget initiativ i alle aktuelle tilfeller, eller at gjentatte brudd automatisk utløser en samlet vurdering av fortsatt rett. Vi har ikke kontrollert hvordan den alminnelige opplysningsplikten ivaretas i perioder med fullt fritak fra å sende meldekort. Verken faktisk postering i utbetalingstjenesten eller alle frist- og helligdagsunntak er gjennomgått. Dette er ikke en etterlevelsesvurdering.

Kildekontroll: 8. desember 2026. Kodelenker følger `main` og kan vise nyere kode. [Tilbake til oversikten](lov-og-kode.md).
