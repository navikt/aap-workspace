# § 11-28 Forholdet til andre reduserte ytelser: lov og kode

**Kilder:** [Folketrygdloven § 11-28 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-28) og [Navs rundskriv R11-00, § 11-28](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_31). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-28.md` og `lovinfo/r11-00-11-28.md`. Kildene ble hentet 8. desember 2026.

## Kort om rundskrivet

Når medlemmet mottar en annen redusert folketrygdytelse, gis reduserte AAP dersom de øvrige vilkårene er oppfylt. Loven beregner først full AAP og reduserer med den prosentandelen den andre ytelsen utgjør av full arbeidsevne; rundskrivet omtaler også forholdet til full ytelse. Ved samtidig rett til sykepenger og AAP skal sykepenger normalt brukes først, men medlemmet kan velge ved sykepengegrunnlag under 2 G.

Blir et medlem som mottar AAP sykmeldt fra en deltidsstilling, gjelder ikke regelen om å bruke sykepenger først. Medlemmet kan beholde redusert AAP sammen med sykepenger; AAP reduseres med sykmeldingens andel av full stilling. For svangerskapspenger fra deltidsstilling brukes svangerskapspengenes andel av full stilling. Ved gradert uføretrygd omtaler rundskrivet bruk av uføregrad framfor utbetalingsgrad og sammenligning av grunnlag fra ulike tidspunkt, med oppjustering av deltidsinntekt.

**Datoavvik:** Den lokale lovteksten viser en endringslov datert 22. desember 2025. Rundskrivet oppgir siste endring 1. juli 2025. Dette er et avvik mellom kildenes oppgitte datoer, ikke en vurdering av rettsvirkning eller overgangsregler.

## Kodekobling

**Operativ kodekobling, generell samordningsgradering.** `SamordningYtelseVurderingGrunnlag` setter sammen ytelsesgraderinger og summerer dem, med øvre grense på 100 %. Den tilkjente ytelsen trekker samordningsgradering fra 100 % sammen med andre reduksjoner. Dette viser beregningsatferd for graderinger som finnes i grunnlaget. Det viser ikke i seg selv at den rette prosenten, ytelsen eller rettslige kategorien er valgt i hver sak.

**Kilde til kodeblokken:** [`SamordningGrunnlag.kt`, linje 52–60](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/delvurdering/samordning/SamordningGrunnlag.kt#L52-L60).

```kotlin
                    val alleSammen = manueltVurderteGraderinger.plus(registerVurderinger)
                    val gradering =
                        min(alleSammen.values.sumOf { it.prosentverdi() }, 100)
                    Segment(
                        periode, SamordningGradering(
                            gradering = Prosent(gradering),
                            ytelsesGraderinger = alleSammen.entries.map { YtelseGradering(it.key, it.value) }
                        )
                    )
```

[`BeregnTilkjentYtelse`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/tilkjentytelse/BeregnTilkjentYtelse.kt#L129-L183) trekker samordningsgraderingen fra full ytelse, sammen med uføregradering, arbeidsgivergradering og andre reduksjoner. I en separat vurdering av fulle ytelser utløser ikke to samordningsgrader på 50 % hver av seg selv avslag etter § 11-27. [Testen for full ytelse](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/vilk%C3%A5r/samordning/annenfullytelse/SamordningAnnenFullYtelseVilk%C3%A5rTest.kt#L120-L150) gjelder dette avslaget, ikke en full test av § 11-28. Testen er lest, ikke kjørt.

**Operativ kodekobling, gradert uføretrygd.** Uføregradering ligger som et eget prosentgrunnlag og inngår separat i beregningen av AAP. `UføreBeregning` lager inntektsgrunnlag for ytterligere nedsatt arbeidsevne ved å justere inntekt ut fra uføregrad, og velger mellom dette grunnlaget og grunnlaget fra § 11-19. Testene dekker blant annet sammenligning av grunnlag og oppjustering ved endring i uføregrad. Disse ankrene viser beregningslogikk, men ikke alle vilkårene i rundskrivet eller hvilken prosent som skal fastsettes i hvert tilfelle.

**Kilde til kodeblokken:** [`BeregnTilkjentYtelse.kt`, linje 157–163](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/tilkjentytelse/BeregnTilkjentYtelse.kt#L157-L163).

```kotlin
        return `100_PROSENT`
            .minus(arbeidGradering.komplement())
            .minus(samordningUføregradering)
            .minus(samordningGradering)
            .minus(samordningArbeidsgiverGradering)
            .minus(meldepliktGradering)
            .multiplisert(institusjonGradering.komplement())
```

Kilder for uføreberegningen og testene: [`UføreBeregning.kt`, linje 41–84 og 87–108](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/beregning/Uf%C3%B8reBeregning.kt#L41-L84), [`UføreBeregningTest.kt`, linje 53–96 og 123–157](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/beregning/Uf%C3%B8reBeregningTest.kt#L53-L96). Testene er lest, ikke kjørt.

**Bare hjemmel-/tekstmerking, deltidsytelser.** Kodelisten inneholder sykepenger og svangerskapspenger som ytelser som krever manuell avklaring. Det er ikke et direkte bevis på at særregelen om deltidsstilling i tredje ledd håndheves. [`Ytelse.kt`, linje 3–19](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/samordning/Ytelse.kt#L3-L19).

## Ikke fastslått

Det er ikke fastslått at koden implementerer valgretten for sykepenger under 2 G, særreglene for deltidsstilling eller alle typene reduserte ytelser i rundskrivet. Uføreberegningen er knyttet til § 11-28 i kodekommentar, men kodeankrene bekrefter ikke full operativ dekning av alle punktene i fjerde ledd. Testene er lest, ikke kjørt. Dette er en sporingsoversikt, ikke juridisk rådgivning eller en vurdering av full dekning.

Kildekontroll: 8. desember 2026. Kodelenkene følger `main` og kan vise nyere kode. [Tilbake til oversikten](lov-og-kode.md).
