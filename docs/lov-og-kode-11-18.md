# § 11-18 AAP mens Nav vurderer uføretrygd: lov og kode

**Kilder:** [Folketrygdloven § 11-18 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-18) og [Navs rundskriv R11-00, § 11-18](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_21). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-18.md` og `lovinfo/r11-00-11-18.md`. Kildene ble hentet 8. desember 2026.

## Kort om rundskrivet

**Første ledd:** Når medlemmet skal vurderes for uføretrygd, kan AAP gis i inntil åtte måneder. Rundskrivet regner perioden fra dato til dato i åtte sammenhengende måneder. Det beskriver blant annet at medlemmet må ha fått arbeidsevnen avklart, ha satt fram krav om uføretrygd, og at Nav må mene det er sannsynlig at kravet blir innvilget. Retten etter første ledd bygger på en konkret vurdering.

**Andre ledd:** Når medlemmet er innvilget uføretrygd og har et løpende AAP-vedtak i den aktuelle perioden, beskriver rundskrivet at AAP gis fram til uføretrygdens virkningstidspunkt. Dette er en egen overgangsregel, ikke en videreføring av åttemånedersgrensen i første ledd. Rundskrivet beskriver også begrensninger når AAP allerede har opphørt før vedtaket om uføretrygd. Oppsummeringen dekker ikke alle vilkår eller tilfeller.

## Kodekobling

**Første ledd, operativ varighetsgrense og manuell vurdering.** `OvergangUføreVilkår` utleder sluttdato åtte måneder fra startdato minus én dag. Innenfor perioden bygger utfallet på lagrede svar om søknad, vedtak om uføretrygd og rett til AAP. Vilkåret markerer denne delen som manuell vurdering. Det viser ikke i seg selv at alle vilkårene i rundskrivet er kontrollert.

**Kilde til kode:** [`OvergangUføreVilkår.kt`, linje 17–67](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/overganguføre/OvergangUføreVilkår.kt#L17-L67) og [`OvergangUføreVurdering.kt`, linje 9–24](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/saksbehandler/overgangufore/OvergangUføreVurdering.kt#L9-L24). [Flyttesten](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/flyt/OvergangUføreFlytTest.kt#L215-L234) kontrollerer åttemånedersgrensen og rettighetstype; den er lest, ikke kjørt.

**Andre ledd, teknisk overgangshåndtering.** Ved mottatt innvilget uførevedtak lagrer [`OvergangUføreSteg`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/OvergangUføreSteg.kt#L111-L150) en automatisk vurdering om opphør av AAP fra en beregnet dato. [`uføreOpphørsdato.kt`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/hendelse/mottak/uføreOpphørsdato.kt#L8-L12) viser at datoen kan være senere enn uføretrygdens virkningsdato når vedtaket mottas etter denne. Testen viser at systemvurderingen kan bli fulgt opp manuelt. Kodeankrene bekrefter derfor ikke at overgangsregelen håndteres fullt ut eller at sluttdatoen alltid er uføretrygdens virkningstidspunkt.

**Kilde til kode:** [`OvergangUføreSteg.kt`, linje 111–150](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/OvergangUføreSteg.kt#L111-L150) og [flyttesten, linje 360–418](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/flyt/OvergangUføreFlytTest.kt#L360-L418). Testen er lest, ikke kjørt.

## Ikke fastslått

Kodeankrene bekrefter ikke automatisk kontroll av at arbeidsevnen er ferdig avklart, at søknaden om uføretrygd er sannsynlig å få innvilget eller alle øvrige vilkår i rundskrivet. Første ledd krever manuell vurdering av retten. For andre ledd viser ankrene en automatisk lagret opphørsvurdering etter et innvilget vedtak, men ikke full dekning av alle overgangsregler. Dette er ikke en juridisk vurdering eller en påstand om full dekning.

Kildekontroll: 8. desember 2026. Kodelenkene følger `main` og kan vise nyere kode. [Tilbake til oversikten](lov-og-kode.md).
