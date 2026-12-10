# § 11-22 Arbeidsavklaringspenger ved yrkesskade

**Kilder:** [Folketrygdloven § 11-22 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-22) og [Navs rundskriv R11-00, kapittel 25](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_25). Lokale kopier: [lovtekst](../lovinfo/folketrygdloven-kapittel-11-11-22.md) og [rundskriv](../lovinfo/r11-00-11-22.md). Kildene er hentet 8. desember 2026.

## Kort om rundskrivet

Særreglene forutsetter at arbeidsevnen er nedsatt på grunn av godkjent yrkesskade eller yrkessykdom. Rundskrivet beskriver at årsakssammenhengen må vurderes konkret, og at medisinsk dokumentasjon eller rådgivende lege kan være aktuelt ved tvil.

Første ledd gjør unntak fra kravet om forutgående medlemskap og åpner for AAP når arbeidsevnen er nedsatt med minst 30 prosent. Andre ledd gir en særskilt beregningsregel med utgangspunkt i antatt årlig arbeidsinntekt på skadetidspunktet, justert for grunnbeløpsendringer. Når nedsettelsen også skyldes andre forhold, beskriver rundskrivet en fordeling mellom særskilt og ordinært beregningsgrunnlag. Tredje ledd gir et unntak fra denne fordelingen når den ikke-yrkesbetingede delen er under 30 prosent.

## Kodekobling

**Operativ beregning når yrkesskadevurdering og nødvendige opplysninger foreligger.** `Beregning` går videre fra ordinært beregningsgrunnlag til yrkesskadeberegning når registrert yrkesskade, relevante saker, yrkesskadeandel og beløpsvurderinger foreligger. Beregningen sammenholder § 11-19-grunnlaget med inntekt på skadetidspunktet og begrenser inntekten til 6 G. [`beregnGrunnlagYrkesskade`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/beregning/beregnGrunnlagYrkesskade.kt#L18-L37) løfter yrkesskadeandelen til 100 prosent når den er **over** 70 prosent, slik at øvrige årsaker utgjør under 30 prosent. Ved nøyaktig 70 prosent brukes fordelingen. Det er en avgrenset operativ kobling til tredje ledd, ikke automatisk avgjørelse av godkjenning eller årsakssammenheng.

Kilde: [`Beregning.kt`, linje 44–71](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/beregning/Beregning.kt#L44-L71) og [linje 91–105](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/beregning/Beregning.kt#L91-L105), [`beregnGrunnlagYrkesskade.kt`, linje 13–53](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/beregning/beregnGrunnlagYrkesskade.kt#L13-L53). `ForutgåendeMedlemskapvilkåret` setter medlemskapsvilkåret oppfylt når yrkesskadesammenheng er lagt til grunn: [`ForutgåendeMedlemskapvilkåret.kt`, linje 73–85](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/medlemskap/ForutgåendeMedlemskapvilkåret.kt#L73-L85). Testene [`BeregnGrunnlagYrkesskadeTest.kt`, linje 17–123](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/beregning/BeregnGrunnlagYrkesskadeTest.kt#L17-L123) dekker blant annet inntektsgrunnlag og 70-prosentterskel. [`BeregningTest.kt`, linje 104–199](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/beregning/BeregningTest.kt#L104-L199) dekker beregninger med yrkesskade, også sammen med uføre. [`YrkesskadeFlytTest.kt`, linje 89–141](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/flyt/YrkesskadeFlytTest.kt#L89-L141) og [linje 143–197](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/flyt/YrkesskadeFlytTest.kt#L143-L197) viser manuell vurdering av årsakssammenheng og avklaringer av beregningsopplysninger.

## Ikke fastslått

Årsakssammenheng og yrkesskadeinntekt krever saksbehandlervurdering. Koden dokumenterer ikke i de undersøkte ankerne hvordan terskelen på 30 prosent for inngangsvilkåret avgjøres, eller om alle tilfeller av ansvarsfordeling er dekket. Heller ikke godkjenning av skaden etter kapittel 13 eller alle kombinasjoner av yrkesskade, uføre og andre årsaker er bekreftet. Beregning og tekstmerking i kode er ikke det samme som en full juridisk vurdering.

Ingen kodeutdrag er gjengitt. Kodelenkene peker til `main` og kan vise nyere kode.

**Testsituasjon:** Testkildene er lest, ikke kjørt. Kildekontroll utført 8. desember 2026.

**Tilbake til oversikten:** [Lov og kode](lov-og-kode.md).
