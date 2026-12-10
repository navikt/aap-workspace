# § 11-25 Arbeidsavklaringspenger under opphold i institusjon: lov og kode

**Lovtekst:** [Folketrygdloven § 11-25 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-25). Lokal kopi: `lovinfo/folketrygdloven-kapittel-11-11-25.md`.

**Rundskriv:** [Navs rundskriv R11-00, § 11-25](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_28). Lokal kopi: `lovinfo/r11-00-11-25.md`. Kildene ble hentet 8. desember 2026.

## Kort om rundskrivet

Reduksjon etter § 11-25 gjelder opphold i helseinstitusjon med fri kost og losji. AAP reduseres ikke for medlem som forsørger ektefelle eller har rett til barnetillegg. Ved faste og nødvendige utgifter til bolig og annet kan Nav etter en konkret vurdering bestemme at AAP ikke skal reduseres.

Hovedregelen er full AAP i innleggelsesmåneden og de tre påfølgende kalendermånedene. Deretter reduseres ytelsen med 50 prosent fram til oppholdet avsluttes. Ved ny innleggelse innen tre måneder etter et opphold som ga reduksjon, gjelder en særregel med reduksjon fra måneden etter ny innleggelse. Vurderingen av nødvendige utgifter er skjønnsmessig. Varetekt og straffegjennomføring hører under § 11-26, ikke § 11-25.

## Kodekobling

**Manuell vurdering, datoberegning og reduksjon.** Saksbehandler registrerer om oppholdet er helseinstitusjon, om medlemmet får fri kost og losji, om medlemmet forsørger ektefelle og om faste utgifter gir grunnlag for unntak. Koden beregner tidligste reduksjonsdato som første dag i innleggelsesmåneden pluss fire måneder, eller pluss én måned for en relevant ny innleggelse etter et tidligere opphold med reduksjon. Underveisregelen bruker den vurderte perioden og reduserer med 50 prosent. Dette viser operative deler av tids- og reduksjonsberegningen, ikke full automatisk vurdering av lovvilkårene.

**Kilde til kode:** [`InstitusjonsoppholdUtil.kt`, linje 12–23 og 32–53](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/institusjonsopphold/InstitusjonsoppholdUtil.kt#L12-L23), [`InstitusjonRegel.kt`, linje 38–59](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/underveis/regler/InstitusjonRegel.kt#L38-L59). Testene dekker 50 prosent etter den reduksjonsfrie perioden og reduksjon fra måneden etter ny innleggelse innen tre måneder. [`InstitusjonRegelTest.kt`, linje 132–172 og 175–206](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/underveis/regler/InstitusjonRegelTest.kt#L132-L172).

## Ikke fastslått

Koden bruker saksbehandlervurderinger som grunnlag. Ankrene bekrefter ikke at den kontrollerer alle faktiske vilkår, for eksempel om oppholdet er i helseinstitusjon med fri kost og losji, eller om utgifter er nødvendige. Unntak ved forsørgelse eller faste utgifter avgjøres ikke av datoberegningen alene. Testene er lest, ikke kjørt. Dette er ikke en påstand om full dekning.

Kildekontroll: 8. desember 2026. Kodelenkene følger `main` og kan vise nyere kode. [Tilbake til oversikten](lov-og-kode.md).
