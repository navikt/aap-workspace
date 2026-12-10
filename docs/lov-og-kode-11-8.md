# § 11-8 Fravær fra fastsatt aktivitet: lov og kode

**Kilder:** [Folketrygdloven § 11-8 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-8) og [Navs rundskriv R11-00, § 11-8](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_10). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-8.md` og `lovinfo/r11-00-11-8.md`.

## Kort om rundskrivet

[Rundskrivet](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_10) omtaler fravær fra fastsatt aktivitet og konsekvensene for ytelsen. Etter lovens første ledd stanses ytelsen ved fravær inntil medlemmet igjen oppfyller vilkårene. Rundskrivet skiller mellom kortvarig fravær, sterke velferdsgrunner og fravær på grunn av sykdom eller skade. Det beskriver at fravær på inntil én dag per meldeperiode ikke gir reduksjon, mens mer fravær kan få betydning for alle fraværsdagene. Unntaket for sterke velferdsgrunner gjelder inntil ti virkedager per kalenderår. Rundskrivet omtaler både reduksjon og stans, etterbetaling når fravær senere godkjennes og ny vurdering av fortsatt rett ved gjentatte fravær. Vilkår og dokumentasjon må vurderes konkret, ikke utledes fra et fraværsfelt alene.

## Kodekobling

**Ingen operativ § 11-8-regel bekreftet i de undersøkte ankrene.** En utkommentert kodegren i [`Vurdering.skalReduseresDagsatser()`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/underveis/regler/Vurdering.kt#L128-L134) nevner fravær, men blander det med et spor for reduksjon ved aktivitetspliktbrudd. [`UnderveisService`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/underveis/UnderveisService.kt#L120-L140) bruker metodens resultat for et mulig trekk på **én dagsats**, ikke for stans etter § 11-8. Metoden returnerer nå alltid `false`. Den er derfor ikke bevis for en operativ § 11-8-regel.

**Kilde til kodeblokken:** [`aap-behandlingsflyt/.../Vurdering.kt`, linje 128–134](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/underveis/regler/Vurdering.kt#L128-L134). Utdraget viser en inaktiv kodegren for dagsatstrekk, ikke en implementasjon av lovens stansregel.

```kotlin
    fun skalReduseresDagsatser(): Boolean {
//        if (!harRett() || fraværFastsattAktivitetVurdering?.utfall == UNNTAK) {
//            return false
//        }
//        return reduksjonAktivitetspliktVurdering?.vilkårsvurdering == VILKÅR_FOR_REDUKSJON_OPPFYLT
        return false
    }
```

Meldekorttjenesten har et eget fraværsspor i noen utfyllingsvarianter. Det er en faglig forbindelse, men et spørsmål om fravær eller lagrede svar beviser ikke at § 11-8 anvendes. Se [UtfyllingSteg](https://github.com/navikt/aap-meldekort-backend/blob/main/meldekortdomene/src/main/kotlin/no/nav/aap/utfylling/UtfyllingSteg.kt) og [meldekortoversikten](meldekort.md). Testankre er lest, ikke kjørt.

## Ikke fastslått

Det er ikke bekreftet hvor stans, fraværsunntak, etterbetaling og gjentatte fravær behandles i hele systemlandskapet. Nullfunn i undersøkt behandlingsflytkode er ikke bevis for at plikten ikke håndteres. Denne siden skal ikke brukes som vurdering av en konkret rett til ytelse eller av systemets samlede etterlevelse.

Kildekontroll: 8. desember 2026. Kodelenker følger `main` og kan vise nyere kode. [Tilbake til oversikten](lov-og-kode.md).
