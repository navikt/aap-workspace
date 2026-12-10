# § 11-23 Reduksjon ved delvis nedsatt arbeidsevne: lov og kode

**Lovtekst:** [Folketrygdloven § 11-23 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-23). Lokal kopi: `lovinfo/folketrygdloven-kapittel-11-11-23.md`.

**Rundskriv:** [Navs rundskriv R11-00, § 11-23](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_26). Lokal kopi: `lovinfo/r11-00-11-23.md`. Kildene ble hentet 8. desember 2026.

## Kort om rundskrivet

Ved fullt tap av arbeidsevnen gis full ytelse. Ved delvis tap reduseres ytelsen med utgangspunkt i arbeidede timer og timer medlemmet kunne ha arbeidet. Nav skal alltid vurdere uutnyttet arbeidsevne; tidligere stillingsprosent er ikke nok alene.

Arbeidstid regnes mot en normaluke på 37,5 timer og gjennomsnittet i meldeperioden. Redusert AAP gis når arbeidsevnen er nedsatt med minst 40 prosent. Loven åpner også for AAP ved arbeid inntil 80 prosent i inntil tolv måneder når medlemmet er nær ved å komme i fullt arbeid. Det kan bare gis én slik opptrappingsperiode per stønadsperiode. Rundskrivet beskriver dessuten særregler, blant annet arbeid i tiltak med lav eller ingen lønn og fosterforeldre. Dette er ikke en fullstendig gjengivelse av vilkårene.

## Kodekobling

**Operativ beregning av gradering.** [`GraderingArbeidRegel`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/underveis/regler/GraderingArbeidRegel.kt#L224-L254) bruker timer fra meldekort og en registrert vurdering av arbeidsevne. Den beregner utbetalingsgraden som 100 prosent minus den høyeste av registrert arbeidsandel og fastsatt arbeidsevne i prosent. [`FastsettGrenseverdiArbeidRegel`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/underveis/regler/FastsettGrenseverdiArbeidRegel.kt#L11-L45) setter øvre arbeidsandel til normalt 60 prosent, 70 prosent i kodegrenen for yrkesskade og 80 prosent i registrerte opptrappingsperioder. `GraderingArbeidRegel` setter graderingen til null når arbeidsandelen overstiger grensen. Dette er ikke dokumentasjon på at alle faglige vurderinger etter § 11-23 utføres automatisk.

**Kilde til kode:** [`GraderingArbeidRegel.kt`, linje 224–254](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/underveis/regler/GraderingArbeidRegel.kt#L224-L254) og [`FastsettGrenseverdiArbeidRegel.kt`, linje 11–45](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/underveis/regler/FastsettGrenseverdiArbeidRegel.kt#L11-L45). Testene sammenligner fastsatt arbeidsevne og registrerte timer: [`GraderingArbeidRegelTest.kt`, linje 32–43 og 97–107](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/underveis/regler/GraderingArbeidRegelTest.kt#L32-L43).

## Ikke fastslått

Disse ankrene bekrefter ikke at systemet vurderer om arbeidsevne er uutnyttet, om et tiltak eller aktiv behandling reduserer muligheten til å arbeide, eller alle særreglene i rundskrivet. Gradering av arbeid er automatisk beregning fra registrerte opplysninger; den faglige vurderingen av arbeidsevne og unntak er ikke vist som automatisk. Testene er lest, ikke kjørt. Dette er ikke en påstand om full dekning.

Kildekontroll: 8. desember 2026. Kodelenkene følger `main` og kan vise nyere kode. [Tilbake til oversikten](lov-og-kode.md).
