# § 11-5 Nedsatt arbeidsevne: lov og kode

**Kilder:** [Folketrygdloven § 11-5 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-5) og [Navs rundskriv R11-00 om § 11-5](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_7). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-5.md` og `lovinfo/r11-00-11-5.md`. Lovtekst og rundskriv er forskjellige rettskilder.

## Kort om rundskrivet

[Rundskrivet til § 11-5](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_7) beskriver fire vilkår som må være oppfylt samtidig: sykdom, skade eller lyte; at arbeidsevnen er nedsatt; minst halvparten; og at helseforholdet er en vesentlig medvirkende årsak. Vurderingen skal være individuell. Rundskrivet beskriver at inntektstap alene ikke avgjør om arbeidsevnen er nedsatt, og at sykdom, skade eller lyte ikke må være den eneste årsaken.

Rundskrivet omtaler momentene i andre ledd som en ikke-uttømmende liste. Varighet er ikke et selvstendig vilkår etter lovteksten, men som regel må det mer til enn forbigående problemer. Det finnes ingen fast nedre tidsgrense. Vurderingen etter § 11-5 må gjøres selvstendig i forhold til arbeidsevnevurderingen etter [Nav-loven § 14 a](https://lovdata.no/nav/lov/2006-06-16-20/%C2%A714a). Varigheten av den nedsatte arbeidsevnen skal samtidig ses i sammenheng med behovet for bistand etter [§ 11-6](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-6). Se [hele rundskrivet hos Lovdata](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_7) før du bruker oppsummeringen i en konkret sak.

## Kodekobling

**Direkte hjemmel og vurderingsflyt, men ikke bevis for at all juridisk vurdering er automatisert.** [`Vilkårtype.SYKDOMSVILKÅRET`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/delvurdering/vilkårsresultat/Vilkårtype.kt#L39-L54) oppgir § 11-5 som hjemmel. [`VurderSykdomSteg`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/VurderSykdomSteg.kt) avstemmer avklaringsbehovet `AVKLAR_SYKDOM` og bruker lagrede, periodiserte vurderinger. Saksbehandlerens svar og begrunnelse lagres som [`Sykdomsvurdering`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/saksbehandler/sykdom/SykdomsVurderinger.kt#L12-L26).

For ordinær vurdering kombinerer modellen registrerte svar. **Kilde til kodeblokken:** [`aap-behandlingsflyt/.../SykdomsVurderinger.kt`, linje 67–72](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/saksbehandler/sykdom/SykdomsVurderinger.kt#L67-L72). Utdraget viser kombinasjonen av registrerte svar, ikke hvordan saksbehandleren gjør den juridiske vurderingen.

```kotlin
    fun erOppfyltOrdinærMedUtlededeFelter(): Boolean {
        return harSkadeSykdomEllerLyte
                && harNedsattArbeidsevne == ArbeidsevneNedsattValg.JA
                && erSkadeSykdomEllerLyteVesentligdel == true
                && erNedsettelseIArbeidsevneMerEnnHalvparten == true
    }
```

Dette er en kombinasjon av innlagte vurderinger, ikke en automatisk beregning av arbeidsevne fra helseopplysninger eller arbeidsmuligheter. Det ordinære vilkårsløpet bruker også en vurdering av bistandsbehov etter § 11-6. Yrkes­skade og sykepengeerstatning har egne grener. Se [SykdomsvilkårUtenVissVarighet](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/sykdom/SykdomsvilkårUtenVissVarighet.kt#L105-L144).

| Kontrollpunkt | Status |
|---|---|
| Hjemmel og avslag | [`Vilkårtype.SYKDOMSVILKÅRET`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/delvurdering/vilkårsresultat/Vilkårtype.kt#L39-L54) og [avslagsårsaker med § 11-5](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/delvurdering/vilkårsresultat/Avslagsårsak.kt#L17-L20) er direkte kodeankre. At de deler kode `11-5-1`, betyr ikke at alle avslagsgrunnene er like. |
| Kodeatferd og tester | [`SykdomsvilkårTest`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/sykdom/SykdomsvilkårTest.kt) tester blant annet periodiserte utfall og særskilt yrkesskadespor. Testene er lest som kildebevis, ikke kjørt her. |
| Juridiske momenter | Kodeankrene viser ikke at helse, alder, utdanning, arbeidsmuligheter og bevisvurdering etter rundskrivet gjennomføres automatisk. |

**Ikke fastslått:** Lovteksten sier «minst halvparten», mens kodefeltet heter `erNedsettelseIArbeidsevneMerEnnHalvparten`. Navnet alene beviser ikke hvordan nøyaktig 50 prosent behandles; det krever kontroll av feltsemantikk og brukergrensesnitt. Det er heller ikke grunnlag for å bruke denne ene kodegrenen som dokumentasjon av alle særtilfellene i § 11-5. Sammenlign alltid med oppdatert lovtekst og rundskriv ved faglig eller juridisk vurdering.

Kildekontroll av de lokale rettskildefilene og kodeankrene: 8. desember 2026. Kodelenker følger `main` og kan vise nyere kode enn den som ble gjennomgått. [Tilbake til oversikten](lov-og-kode.md).
