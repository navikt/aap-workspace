# § 11-6 Behov for bistand: lov og kode

**Kilder:** [Folketrygdloven § 11-6 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-6) og [Navs rundskriv R11-00, § 11-6](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_8). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-6.md` og `lovinfo/r11-00-11-6.md`.

## Kort om rundskrivet

[Rundskrivet](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_8) beskriver behov for aktiv behandling, arbeidsrettet tiltak eller annen oppfølging som alternative vilkår: ett alternativ kan være tilstrekkelig. Vurderingen er individuell og gjelder muligheten for å skaffe eller beholde arbeid. Behandling og tiltak trenger ikke være påbegynt for å oppfylle behovsvilkåret. For annen oppfølging omtaler rundskrivet blant annet at behandling eller tiltak må være prøvd, og at personen fortsatt må ha en mulighet for å komme i arbeid. Det finnes egne nyanser for hvilke tiltak som omfattes og for grensekryssende aktivitet. Les rundskrivet ved faglig bruk; denne oppsummeringen dekker ikke alle unntak.

## Kodekobling

**Direkte vilkår og manuell vurdering.** [`Vilkårtype.BISTANDSVILKÅRET`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/delvurdering/vilkårsresultat/Vilkårtype.kt#L56-L66) har hjemmel § 11-6. [`Bistandsvurdering`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/bistandsbehov/Bistandsvurdering.kt#L9-L25) lagrer separate svar for de tre alternativene. [`VurderBistandsbehovSteg`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/bistandsbehov/VurderBistandsbehovSteg.kt) avstemmer behovet og vurderer vilkåret for relevante perioder. At koden har tre felt, bekrefter ikke at den kontrollerer rundskrivets kriterier for hvert alternativ automatisk.

**Kilde til kodeblokken:** [`aap-behandlingsflyt/.../Bistandsvurdering.kt`, linje 22–24](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/bistandsbehov/Bistandsvurdering.kt#L22-L24). Utdraget viser at ett registrert ja-svar kan gi behov for bistand, ikke hvordan saksbehandler skal vurdere behovet.

```kotlin
    fun erBehovForBistand(): Boolean {
        return (erBehovForAktivBehandling || erBehovForArbeidsrettetTiltak || erBehovForAnnenOppfølging == true)
    }
```

[`Bistandsvilkåret`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/bistandsbehov/Bistandsvilkåret.kt) bruker vurderingen for vilkårsutfall. [BistandsvilkåretTest](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/bistandsbehov/BistandsvilkåretTest.kt) og [VurderBistandsbehovStegTest](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/bistandsbehov/VurderBistandsbehovStegTest.kt) viser periodiserte utfall og avklaringsbehov; de er lest, ikke kjørt.

## Ikke fastslått

Det er ikke bekreftet at koden selv avgjør om behandling kan bedre arbeidsevnen, om et tiltak er omfattet av forskriften eller om vilkårene for annen oppfølging er oppfylt. Det samme gjelder alle rundskrivets nyanser om inngripende behandling og EØS/Norden. En registrert vurdering er ikke bevis for at alle rettslige momenter er håndhevet automatisk. Dette er ikke en etterlevelsesvurdering.

Kildekontroll: 8. desember 2026. Kodelenker følger `main` og kan vise nyere kode. [Tilbake til oversikten](lov-og-kode.md).
