# § 11-19 Grunnlaget for beregningen av arbeidsavklaringspenger

**Kilder:** [Folketrygdloven § 11-19 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-19) og [Navs rundskriv R11-00, kapittel 22](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_22). Lokale kopier: [lovtekst](../lovinfo/folketrygdloven-kapittel-11-11-19.md) og [rundskriv](../lovinfo/r11-00-11-19.md). Kildene er hentet 8. desember 2026.

## Kort om rundskrivet

Første ledd gir to beregningsalternativer: pensjonsgivende inntekt i kalenderåret før arbeidsevnen ble nedsatt med minst halvparten, eller gjennomsnittet av de tre siste kalenderårene før dette tidspunktet. Det høyeste grunnlaget brukes. Fastsettingen av tidspunktet for nedsatt arbeidsevne bygger på en konkret, tilbakeskuende vurdering, omtalt nærmere i rundskrivet til § 11-5.

Andre ledd regulerer oppjustering av inntektene fram til søknadstidspunktet og setter en grense på seks ganger gjennomsnittlig grunnbeløp for hvert inntektsår. Tredje ledd regulerer senere oppjustering av beregningsgrunnlaget når grunnbeløpet endres. Rundskrivet omtaler også særregler, blant annet ved yrkesskade, gradert uføretrygd og EØS-forhold.

## Kodekobling

**Operativ beregning, med avgrensninger.** `GrunnlagetForBeregningen` tar inn tre sammenhengende årsinntekter, begrenser hvert år til 6 G og velger mellom nyeste års inntekt og treårsgjennomsnittet. `Beregning` velger årene fra nedsettelsesdatoen og kan deretter legge til beregningsløp for uføre eller yrkesskade. Dette er en konkret kodekobling til beregning av inntektsgrunnlag, men bekrefter ikke alle rettslige premisser for år- og datovalg.

Kilde: [`GrunnlagetForBeregningen.kt`, linje 13–56 og 95–111](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/beregning/GrunnlagetForBeregningen.kt#L13-L56), [`Beregning.kt`, linje 44–79](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/beregning/Beregning.kt#L44-L79) og [linje 198–201](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/beregning/Beregning.kt#L198-L201). Testene [`GrunnlagetForBeregningenTest.kt`, linje 253–362](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/beregning/GrunnlagetForBeregningenTest.kt#L253-L362) og [linje 364–418](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/beregning/GrunnlagetForBeregningenTest.kt#L364-L418) dekker blant annet 6 G-grensen og valg av gjennomsnitt. [`BeregningTest.kt`, linje 241–266](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/beregning/BeregningTest.kt#L241-L266) har tabelltester for 11-19-alternativene.

## Ikke fastslått

Koden som er undersøkt dokumenterer ikke om inntektene hentes fra skattemyndighetene, oppjusteringen etter grunnbeløpet fram til søknadstidspunktet, eller den årlige reguleringen etter tredje ledd. Datovalg og vurderingen etter § 11-5 krever faglig vurdering; testene av beregningsfunksjonen bekrefter ikke at disse vilkårene er avklart. Ingen kodeutdrag er gjengitt. Kodelenkene peker til `main` og kan vise nyere kode.

**Testsituasjon:** Testkildene er lest, ikke kjørt. Kildekontroll utført 8. desember 2026.

**Tilbake til oversikten:** [Lov og kode](lov-og-kode.md).
