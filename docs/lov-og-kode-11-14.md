# § 11-14 Arbeidsavklaringspenger til studenter: lov og kode

**Kilder:** [Folketrygdloven § 11-14 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-14) og [Navs rundskriv R11-00, § 11-14](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_17). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-14.md` og `lovinfo/r11-00-11-14.md`. Kildene er kontrollert 8. desember 2026.

## Kort om rundskrivet

Lovteksten åpner for arbeidsavklaringspenger til en student som har avbrutt studiet og trenger aktiv behandling for å kunne gjenoppta det. Den gir også departementet hjemmel til å fastsette nærmere regler i forskrift.

Rundskrivet utdyper blant annet hvilke studier som omfattes, kravet om at studiet er avbrutt, behandlingens formål og avgrensningen ved avbrudd over seks måneder. Det viser til forskrift om arbeidsavklaringspenger § 7 og beskriver også særregler, blant annet om sykestipend og studenter med deltidsarbeid. Dette er Navs omtale i rundskrivet, ikke ordlyden i loven. Sammendraget dekker ikke alle vilkår eller unntak.

## Kodekobling

**Operativ kodekobling til manuell studentvurdering og en tidsgrense.** [`StudentVilkår`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/student/StudentVilkår.kt#L14-L57) avleder sluttdato seks måneder etter oppgitt dato for studieavbrudd og bruker saksbehandlers studentvurdering i vilkårsutfallet. Etter tidsgrensen blir vilkårsutfallet «ikke oppfylt», selv om saksbehandlerens vurdering er «oppfylt». Dette viser en datobasert avgrensning, men ikke at alle vilkårene i § 11-14 eller forskriften vurderes automatisk.

**Kilde til kodeblokken:** [`StudentVilkår.kt`, linje 14–16](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/student/StudentVilkår.kt#L14-L16). Utdraget viser bare beregningen av tidsgrensen.

```kotlin
object StudentVilkår : Vilkårsvurderer<StudentFaktagrunnlag> {
    fun utledVarighetSluttdato(fraDato: LocalDate): LocalDate = fraDato.plusMonths(6).minusDays(1)
```

[`StudentFlytTest`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/student/StudentFlytTest.kt) er lest, ikke kjørt. Den kontrollerer blant annet manuell vurdering og at studentvilkåret går over til ikke oppfylt etter den beregnede seksmånedersperioden.

## Ikke fastslått

Det er ikke bekreftet at systemet automatisk avgjør om studiet er avbrutt, om studenten trenger eller gjennomfører aktiv behandling, om studiet kan gjenopptas eller om dokumentasjon er tilstrekkelig. Disse sidene av vurderingen er manuelle; seksmånedersberegningen er ikke en automatisk avgjørelse av dem. Kodeankrene utgjør ikke en full dekning av loven, forskriften eller rundskrivet.

[Tilbake til oversikten](lov-og-kode.md).
