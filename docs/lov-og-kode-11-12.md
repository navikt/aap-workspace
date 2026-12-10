# § 11-12 Varighet: lov og kode

**Kilder:** [Folketrygdloven § 11-12 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-12) og [Navs rundskriv R11-00, § 11-12](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_14). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-12.md` og `lovinfo/r11-00-11-12.md`. Lovtekstkopien er hentet 8. desember 2026 og angir endring 22. desember 2025. Rundskrivkopien er hentet samme dag og oppgir sist endret 2. januar 2025. Datoene er opplysninger fra hver sin kilde; de fastslår ikke automatisk at rundskriv og lovtekst samsvarer.

## Kort om rundskrivet

Lovteksten setter tre år som øvre ordinær stønadsperiode. Den åpner for forlengelse med inntil to år hvis medlemmet allerede er i arbeid og nær ved å kunne øke arbeidsevnen, eller er nær ved å kunne skaffe eller gå tilbake til arbeid. Medlemmet må ha eller kunne oppnå en arbeidsevne på mer enn 50 prosent. Loven åpner også for inntil to års forlengelse ved opplæringstiltak. Den angir hvilke vedtaksperioder som regnes med, og gir forskriftshjemmel for en overgangsperiode.

Rundskrivet utdyper vilkårene og beskriver blant annet framoverskuende, individuelle vurderinger ved forlengelse og særregler for opplæringstiltak. Det omtaler dessuten hvordan perioder regnes med og overgangsregler. Dette er Navs omtale i rundskrivkopien, sist endret 2. januar 2025. Lovtekstkopiens endringsmerknad viser en lovendring 22. desember 2025. Uten en særskilt vurdering av den senere lovteksten kan det ikke legges til grunn at rundskrivets framstilling dekker endringen. Les kildene hver for seg; dette sammendraget dekker ikke alle vilkår eller overgangstilfeller.

## Kodekobling

**Operativ håndtering av kvoter, men ikke dokumentasjon på full anvendelse av § 11-12.** [`KvoteService`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/underveis/KvoteService.kt#L61-L78) angir ordinærkvoten på 784 dager. Den historiske kvoteendringen i januar 2026 gjelder sykepengeerstatning (§ 11-13), ikke ordinærkvoten. [`AapEtterRegel`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/underveis/regler/AapEtterRegel.kt#L8-L54) bruker kvotevilkårene til å lage en varighetsvurdering. Disse ankerne viser kvotehåndtering, ikke hele lovens varighetsvurdering, skjønn eller overgangsregler.

**Kilde til kodeblokken:** [`KvoteService.kt`, linje 65–67](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/underveis/KvoteService.kt#L65-L67). Utdraget viser ordinærkvoten, ikke hvordan forlengelse eller tidligere perioder vurderes.

```kotlin
        val standardKvoter = Kvoter.create(
            /* Så lenge Arena har 784 må vi ha samme som dem, i stede for ANTALL_ARBEIDSDAGER_I_ÅRET * 3. */
            ordinærkvote = 784,
```

[`VarighetRegelTest.kt`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/underveis/regler/VarighetRegelTest.kt) er lest, ikke kjørt.

## Ikke fastslått

Det er ikke bekreftet at den viste kvoteimplementasjonen dekker alle lovens vilkår, delperioder, unntak, overgangstilfeller eller senere lovendring. Kodelenkene følger `main` og kan vise en annen versjon enn den som var gjeldende ved kildekontrollen. Dette er ikke en full dekning eller en juridisk vurdering.

[Tilbake til oversikten](lov-og-kode.md).
