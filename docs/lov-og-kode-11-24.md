# § 11-24 Reduksjon på grunn av ytelser fra arbeidsgiver: lov og kode

**Lovtekst:** [Folketrygdloven § 11-24 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-24). Lokal kopi: `lovinfo/folketrygdloven-kapittel-11-11-24.md`.

**Rundskriv:** [Navs rundskriv R11-00, § 11-24](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_27). Lokal kopi: `lovinfo/r11-00-11-24.md`. Kildene ble hentet 8. desember 2026.

## Kort om rundskrivet

Pensjonsgivende og andre økonomiske ytelser fra nåværende eller tidligere arbeidsgiver kan redusere AAP når de gis i forbindelse med overgang til AAP, oppsigelse, fratreden eller redusert arbeidstid. Rundskrivet beskriver hvordan sluttkompensasjon vurderes og periodiseres, blant annet ut fra tidligere månedslønn.

Erstatning etter skadeserstatningsloven § 3-1 eller yrkesskadeforsikringsloven § 13 reduserer ikke AAP. Ved erstatning for bestridt oppsigelse må eventuell erstatning for tapt arbeidsinntekt skilles fra erstatning for ikke-økonomisk skade. Feriepenger reduserer ikke AAP. Sammendraget dekker ikke alle vurderinger eller dokumentasjonskrav.

## Kodekobling

**Manuell vurdering og beregning av utbetaling.** Koden har et eget steg for samordning av ytelser fra arbeidsgiver. Saksbehandlerens vurdering lagres som perioder og begrunnelse. Beregningen av tilkjent ytelse bruker disse periodene som en reduksjon på 100 prosent for dagene de gjelder. Det er en konkret operativ kobling til periodene i vurderingen, men ikke bevis for at koden klassifiserer utbetalingen som lønn, erstatning eller feriepenger eller beregner beløpet etter lovens regler.

**Kilde til kode:** [`SamordningArbeidsgiverSteg.kt`, linje 22–50](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/SamordningArbeidsgiverSteg.kt#L22-L50), [`SamordningArbeidsgiverVurdering.kt`, linje 17–37](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/delvurdering/samordning/arbeidsgiver/SamordningArbeidsgiverVurdering.kt#L17-L37) og [`BeregnTilkjentYtelse.kt`, linje 166–183](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/tilkjentytelse/BeregnTilkjentYtelse.kt#L166-L183). Testen `sluttpakke fra arbeidsgiver reduserer tilkjent endelig utbetalingsgrad` viser at en registrert periode gir null utbetalingsgrad i perioden. [`BeregnTilkjentYtelseTest.kt`, linje 1251–1307](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/tilkjentytelse/BeregnTilkjentYtelseTest.kt#L1251-L1307).

## Ikke fastslått

De undersøkte ankrene viser ikke automatisk vurdering av ytelsens art, tilknytning til arbeidsforholdets opphør, periodisering mot månedslønn eller unntak for lovbestemt erstatning og feriepenger. Slike klassifiseringer må ikke forstås som implementert bare fordi systemet har en manuell vurdering og perioder for samordning. Testen er lest, ikke kjørt, og bekrefter bare beregning med et allerede registrert grunnlag. Dette er ikke en påstand om full dekning.

Kildekontroll: 8. desember 2026. Kodelenkene følger `main` og kan vise nyere kode. [Tilbake til oversikten](lov-og-kode.md).
