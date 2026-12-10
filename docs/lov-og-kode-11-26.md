# § 11-26 Arbeidsavklaringspenger under straffegjennomføring: lov og kode

**Lovtekst:** [Folketrygdloven § 11-26 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-26). Lokal kopi: `lovinfo/folketrygdloven-kapittel-11-11-26.md`.

**Rundskriv:** [Navs rundskriv R11-00, § 11-26](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_29). Lokal kopi: `lovinfo/r11-00-11-26.md`. Kildene ble hentet 8. desember 2026.

## Kort om rundskrivet

Hovedregelen er at medlemmet ikke har rett til AAP mens medlemmet sitter i varetekt eller soner straff. Det gjelder uavhengig av hvilken type anstalt medlemmet oppholder seg i og om kost og losji er gratis. Medlemmet har heller ikke rett til AAP dersom formuen er satt under forvaltning etter straffeprosessloven § 220.

Unntak gjelder når medlemmet arbeider for en arbeidsgiver utenfor anstalten etter straffegjennomføringsloven § 20. AAP kan også beholdes ved straffegjennomføring i frihet eller prøveløslatelse dersom de øvrige vilkårene er oppfylt. Dette er egne regler for straffegjennomføring. De må ikke blandes med institusjonsregelen i § 11-25.

## Kodekobling

**Manuell vurdering av soningsperioder.** Soningsvurderinger blir lagt på oppholdsperioder. Vilkårskoden setter perioden til ikke oppfylt når vurderingen sier at medlemmet soner og at dette gir opphør. Andre soningsvurderinger registreres som manuelt vurdert, oppfylt. Testen viser perioder med avslag for soning og formue under forvaltning, og oppfylt resultat etter vurdering av arbeid utenfor anstalten eller fotlenke. Koden viser dermed behandling av saksbehandlervurderinger, ikke automatisk fastsettelse av om unntakene i loven er oppfylt.

**Kilde til kode:** [`StraffegjennomføringVilkår.kt`, linje 26–62](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/straffegjennomføring/StraffegjennomføringVilkår.kt#L26-L62) og [`InstitusjonsoppholdUtlederService.kt`, linje 54–80 og 182–187](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/institusjonsopphold/InstitusjonsoppholdUtlederService.kt#L54-L80). [`SoningRegelTest.kt`, linje 41–123](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/underveis/regler/SoningRegelTest.kt#L41-L123) viser eksempel på slike vurderinger.

## Ikke fastslått

Ankrene bekrefter ikke automatisk kontroll av varetektskjennelse, straffegjennomføring, formue under forvaltning eller vilkårene for unntakene. Det er heller ikke vist at soningsvurderingen alene kontrollerer alle generelle vilkår for AAP. Klassifisering og vurdering av unntak er manuell; vilkårskoden bruker den registrerte vurderingen i perioder. Testen er lest, ikke kjørt. § 11-25 gjelder et separat løp for opphold i helseinstitusjon, ikke varetekt eller soning. Dette er ikke en påstand om full dekning.

Kildekontroll: 8. desember 2026. Kodelenkene følger `main` og kan vise nyere kode. [Tilbake til oversikten](lov-og-kode.md).
