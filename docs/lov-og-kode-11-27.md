# § 11-27 Forholdet til andre fulle ytelser: lov og kode

**Kilder:** [Folketrygdloven § 11-27 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-27) og [Navs rundskriv R11-00, § 11-27](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_30). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-27.md` og `lovinfo/r11-00-11-27.md`. Kildene ble hentet 8. desember 2026.

## Kort om rundskrivet

Lovens første ledd gir valgrett når AAP og en annen folketrygdytelse dekker samme inntektstap i samme tidsrom. Rundskrivet avgrenser valgretten til ytelser som dekker inntektstap ved sykdom, i praksis sykepenger. For sykepenger sier loven at retten normalt skal brukes fullt ut først. Når sykepengegrunnlaget er under 2 G, kan medlemmet velge. Rundskrivet beskriver sammenligning av dagsatsene og vurdering av grunnlaget per første fraværsdag.

Lovens andre ledd regner fulle sykepenger og svangerskapspenger fra deltidsstilling som redusert ytelse etter § 11-28, mens foreldrepenger etter § 14-9 regnes som full ytelse. Rundskrivet regner full uføregrad som full uføretrygd også når utbetalingen er redusert. AAP faller ikke bort ved uttak av alderspensjon etter kapitlene 19 og 20. Barnepensjon etter kapittel 18 reduserer AAP med samme beløp. Dette er ikke en full opplisting av ytelsene eller vilkårene.

**Datoavvik:** Den lokale lovteksten viser en endringslov datert 22. desember 2025. Rundskrivet oppgir siste endring 1. juli 2025. Dette er et avvik mellom kildenes oppgitte datoer, ikke en vurdering av rettsvirkning eller overgangsregler.

## Kodekobling

**Operativ kodekobling, vurdering av full ytelse.** [`SamordningAnnenFullYtelseVilkår`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilk%C3%A5r/samordning/annenfullytelse/SamordningAnnenFullYtelseVilk%C3%A5r.kt#L35-L55) gir ikke oppfylt vilkår når en registrert ytelsesgradering eller uføregradering er nøyaktig 100 %. Koden legger ikke sammen grader under 100 % for dette avslaget. En egen § 11-27-vurdering kan også gi avslag; den er prioritert foran den generelle samordningen [i linje 77–84](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilk%C3%A5r/samordning/annenfullytelse/SamordningAnnenFullYtelseVilk%C3%A5r.kt#L77-L84). Dette er kodeatferd, ikke bevis for at alle ytelsene og vilkårene i rundskrivet blir kontrollert.

**Kilde til kodeblokken:** [`SamordningAnnenFullYtelseVilkår.kt`, linje 37–55](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilk%C3%A5r/samordning/annenfullytelse/SamordningAnnenFullYtelseVilk%C3%A5r.kt#L37-L55). Utdraget viser at en enkelt registrert gradering må være 100 prosent for dette avslaget, ikke at alle typer fulle ytelser er undersøkt.

```kotlin
                val samordninger = (samordningerYtelser + samordningUføre)
                    .filter { (_, prosent) -> prosent == `100_PROSENT` }

                if (samordninger.isEmpty())
                    Vilkårsvurdering(
                        utfall = Utfall.IKKE_VURDERT,
                        manuellVurdering = false,
                        begrunnelse = "Ikke full ytelse av samordninger",
                        avslagsårsak = null,
                        faktagrunnlag = faktagrunnlag,
                    )
                else
                    Vilkårsvurdering(
                        utfall = Utfall.IKKE_OPPFYLT,
                        manuellVurdering = false,
                        begrunnelse = "Full ytelse ${samordninger.joinToString { (navn, _) -> navn }}",
                        avslagsårsak = Avslagsårsak.ANNEN_FULL_YTELSE,
                        faktagrunnlag = faktagrunnlag,
                    )
```

Testene for vilkåret dekker 100 % uføregrad og at to grader på 50 % ikke utløser dette avslaget. En egen flyttest dekker prioritering og perioder for manuell § 11-27-vurdering. Testene er lest, ikke kjørt: [vilkårstester, linje 58–161 og 188–218](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/vilk%C3%A5r/samordning/annenfullytelse/SamordningAnnenFullYtelseVilk%C3%A5rTest.kt#L58-L161), [flyttest, linje 72–132](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/flyt/Avslag11_27FlytTest.kt#L72-L132).

**Manuell vurdering av sykepenger.** Det finnes et eget saksbehandlervurderingsgrunnlag med sykepenger som ytelse, sykepengegrunnlag over 2 G og arbeidsgiverutbetaling. `SamordningAnnenFullYtelseVilkår` bruker resultatet av vurderingen, men selve sammenligningen av 2 G, valget mellom ytelser og eventuell bruk av sykepenger først kan ikke bekreftes ut fra dette vilkåret alene. [Modell, linje 11–25](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/avslag11_27/Avslag11_27Vurdering.kt#L11-L25); [flyttest med § 11-27-vurdering, linje 72–112](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/flyt/Avslag11_27FlytTest.kt#L72-L112).

**Operativ kodekobling, barnepensjon.** Barnepensjon registreres som perioder med månedsats. Beregningen gjør beløpet om til dagsats ved å gange med 12 og dele på 260, avrundet til heltall, og trekker dagsatsen fra AAP. Flyttesten kontrollerer denne krone-for-krone-reduksjonen for de periodene som er lagt inn. Koden bekrefter ikke at den alltid fastsetter om medlemmet mottar barnepensjon.

**Kilde til kodeblokken:** [`BeregnTilkjentYtelse.kt`, linje 67–75](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/tilkjentytelse/BeregnTilkjentYtelse.kt#L67-L75). Utdraget viser fratrekket etter at barnepensjonens dagsats er registrert; det viser ikke hvem som har rett til ytelsen.

```kotlin
    ) = maxOf(
        Beløp(0),
        Beløp(
            dagsats.multiplisert(gradering)
                .pluss(barnetillegg.multiplisert(gradering))
                .minus(barnepensjonDagsats)
                .verdi().setScale(0, RoundingMode.HALF_UP)
        )
    )
```

Barnepensjonstesten er lest, ikke kjørt: [`BarnepensjonFlytTest.kt`, linje 126–153](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/flyt/BarnepensjonFlytTest.kt#L126-L153). Koden viser en egen reduksjon for barnepensjon; den viser ikke behandling av alderspensjon.

**Mulig faglig kobling uten direkte bevis, alderspensjon.** En test for alder og fullt uttak viser vurdering etter § 11-4. Den dokumenterer ikke § 11-27-regelen om at AAP ikke faller bort ved uttak av alderspensjon. [`AlderFlytTest.kt`, linje 76–115](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/flyt/AlderFlytTest.kt#L76-L115).

## Ikke fastslått

Det er ikke bekreftet at kodebehandlingen dekker alle ytelsene i rundskrivet, alle kombinasjoner eller valgretten for sykepenger under 2 G. Kodeankrene viser heller ikke en egen operativ håndtering av alderspensjon etter § 11-27. Testene over er lest, ikke kjørt. Dette er en sporingsoversikt, ikke juridisk rådgivning eller en vurdering av full dekning.

Kildekontroll: 8. desember 2026. Kodelenkene følger `main` og kan vise nyere kode. [Tilbake til oversikten](lov-og-kode.md).
