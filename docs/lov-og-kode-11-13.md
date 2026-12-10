# § 11-13 Arbeidsavklaringspenger som sykepengeerstatning: lov og kode

**Kilder:** [Folketrygdloven § 11-13 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-13) og [Navs rundskriv R11-00, § 11-13](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_16). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-13.md` og `lovinfo/r11-00-11-13.md`. Kildene er kontrollert 8. desember 2026. Rundskrivkopien oppgir siste endring 4. juni 2026.

## Kort om rundskrivet

Lovteksten åpner for arbeidsavklaringspenger i inntil seks måneder når medlemmet ikke har opptjent ny sykepengerett, oppfyller vilkårene i § 11-5 og faller inn under ett av alternativene i bokstav a–e. Det gjøres unntak fra varighetskravet i § 11-5 og fra vilkårene i § 11-6. Ytelsen gis ikke i arbeidsgiverperioden for sykepenger; dokumentasjons- og medvirkningskrav fra §§ 8-7 og 8-8 gjelder tilsvarende.

Rundskrivet utdyper de fem situasjonene og skillet mot ordinære regler. Det omtaler også at flere korte perioder samlet ikke kan overstige seks måneder. Dette er rundskrivets forklaring, ikke en utvidelse av lovteksten. Sammendraget dekker ikke alle avgrensninger og særtilfeller.

## Kodekobling

**Operativ kodekobling til manuelle vurderinger og kvote.** Behandlingsflyten har et særskilt vilkår for sykepengeerstatning og et separat vilkår for kvoten. `SykepengerVurdering` har fem vurderingsgrunner med beskrivelser som svarer til bokstav a–e. Dette viser at sakens grunn registreres som en vurdering; det viser ikke at vilkårene i hver bokstav fastslås automatisk.

**Kilde til kodeblokken:** [`SykepengerVurdering.kt`, linje 27–31](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/saksbehandler/sykdom/SykepengerVurdering.kt#L27-L31). Utdraget viser én registrerbar kategori, ikke hvordan faktum dokumenteres eller om vilkåret er oppfylt.

```kotlin
enum class SykepengerGrunn {
    /**
     * § 11-13a: Medlemmet har tidligere mottatt arbeidsavklaringspenger og har blitt arbeidsufør som følge av en annen sykdom innen seks måneder etter at arbeidsavklaringspengene opphørte.
     */
    ANNEN_SYKDOM_INNEN_SEKS_MND,
```

[`SykepengeerstatningVilkår`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/sykdom/SykepengeerstatningVilkår.kt#L20-L80) bruker den lagrede vurderingen sammen med sykdoms- og yrkesskadevurdering. [`SykepengeerstatningVilkårTest`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/sykdom/SykepengeerstatningVilkårTest.kt), [`SykepengeerstatningKvoteVilkårTest`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/kvote/SykepengeerstatningKvoteVilkårTest.kt) og [`SykepengeerstatningFlytTest`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/flyt/SykepengeerstatningFlytTest.kt) er lest, ikke kjørt.

## Ikke fastslått

Det er ikke bekreftet at hvert vilkår i bokstav a–e, dokumentasjonskravene, arbeidsgiverperioden eller rundskrivets begrensninger blir kontrollert automatisk. Kodeankrene viser vurderingsdata og vilkårsbehandling, ikke full rettsanvendelse. Dette er ikke en full dekning eller juridisk rådgivning.

[Tilbake til oversikten](lov-og-kode.md).
