# § 11-20 Arbeidsavklaringspengenes størrelse og vilkår om barnetillegg

**Kilder:** [Folketrygdloven § 11-20 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-20) og [Navs rundskriv R11-00, kapittel 23](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_23). Lokale kopier: [lovtekst](../lovinfo/folketrygdloven-kapittel-11-11-20.md) og [rundskriv](../lovinfo/r11-00-11-20.md). Kildene er hentet 8. desember 2026.

## Kort om rundskrivet

Første ledd fastsetter ytelsen til 66 prosent av beregningsgrunnlaget, med en minste årlig ytelse på 2,041 G. For medlem under 25 år er minsteytelsen to tredeler av dette. Andre ledd fastsetter fem stønadsdager i uken og dagsats som årsytelsen delt på 260.

Tredje til femte ledd regulerer barnetillegg, hvem som regnes som barn, forsørgelse og krav til barnets bosted og opphold. Rundskrivet omtaler unntak knyttet til EØS og trygdeavtaler, utenlandsopphold, overgang mellom ytelser og medlemskap. Sjette ledd setter et tak på samlet ytelse med barnetillegg på 90 prosent av beregningsgrunnlaget. Vilkårene må vurderes konkret; denne oppsummeringen dekker ikke alle særtilfeller.

## Kodekobling

**Operativ beregning av dagsats og barnetilleggsbeløp.** `BeregnTilkjentYtelse` beregner 66 prosent av grunnlagsfaktoren, sammenholder beløpet med aldersjustert minstesats og deler årsytelsen på 260. Beregningen av barnetilleggsbeløpet bruker antallet barn som er lagret med rett og den gjeldende satsen. `BarnetilleggService` lager en tidslinje fra registeropplysninger og lagrede manuelle vurderinger. Disse beregningene viser ikke at alle rettslige vilkår for barnetillegg er automatisk kontrollert.

Kilde: [`BeregnTilkjentYtelse.kt`, linje 205–230 og 232–252](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/tilkjentytelse/BeregnTilkjentYtelse.kt#L205-L252), [`BarnetilleggService.kt`, linje 24–40](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/barnetillegg/BarnetilleggService.kt#L24-L40) og [linje 92–118](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/barnetillegg/BarnetilleggService.kt#L92-L118). Testene [`BeregnTilkjentYtelseTest.kt`, linje 65–133](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/tilkjentytelse/BeregnTilkjentYtelseTest.kt#L65-L133) og [linje 135–196](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/tilkjentytelse/BeregnTilkjentYtelseTest.kt#L135-L196) dekker 66 prosent, dagsats og barnetillegg. [`MinsteÅrligYtelseAlderTidslinjeTest.kt`, linje 48–101](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/tilkjentytelse/MinsteÅrligYtelseAlderTidslinjeTest.kt#L48-L101) dekker minstesats etter alder. [`BarnetilleggServiceTest.kt`, linje 41–97](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/barnetillegg/BarnetilleggServiceTest.kt#L41-L97) og [linje 208–279](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/barnetillegg/BarnetilleggServiceTest.kt#L208-L279) dekker blant annet aldersavgrensning og manuell avklaring.

## Ikke fastslått

I de undersøkte beregningsankrene fant jeg ikke en bekreftet implementasjon av 90-prosentgrensen for samlet ytelse med barnetillegg. Koden bekrefter heller ikke alle regler om forsørgelse, fosterbarn, bosted, lovlig opphold, EØS, trygdeavtaler eller utenlandsopphold. Barnetillegg bygger på en egen rettighetsvurdering og kan kreve manuell behandling. Det er ikke grunnlag for å hevde full dekning av § 11-20.

Ingen kodeutdrag er gjengitt. Kodelenkene peker til `main` og kan vise nyere kode.

**Testsituasjon:** Testkildene er lest, ikke kjørt. Kildekontroll utført 8. desember 2026.

**Tilbake til oversikten:** [Lov og kode](lov-og-kode.md).
