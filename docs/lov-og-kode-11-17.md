# § 11-17 AAP i perioden som arbeidssøker: lov og kode

**Kilder:** [Folketrygdloven § 11-17 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-17) og [Navs rundskriv R11-00, § 11-17](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_20). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-17.md` og `lovinfo/r11-00-11-17.md`. Kildene ble hentet 8. desember 2026.

## Kort om rundskrivet

Bestemmelsen gir adgang til AAP i seks måneder etter at medlemmet er satt i stand til å skaffe seg arbeid, før vedkommende har fått arbeid eller tilbud om det. Rundskrivet regner perioden fra dato til dato i maksimalt seks sammenhengende måneder. Perioden forlenges ikke fordi ytelsen er redusert eller har falt bort deler av perioden. Rundskrivet omtaler også at arbeidssøker ikke nødvendigvis må være helt arbeidsledig; vurderingen av arbeid, jobbtilbud og tidspunktet retten opphører følger rundskrivets nærmere drøfting.

Lovteksten viser til vilkårene i folketrygdloven §§ 4-5 og 4-8, og sier at bestemmelsene om tidsbegrenset bortfall av dagpenger i § 4-20 gjelder tilsvarende. Rundskrivet presiserer at §§ 11-10 og 11-9 ikke gjelder for AAP etter § 11-17; melde- og møteplikten følger § 4-8, og rundskrivet viser til § 4-20 ved pliktbrudd. Dette beskriver rundskrivets forståelse, ikke hva koden håndhever.

## Kodekobling

**Operativ varighetsgrense og manuell vilkårsvurdering.** [`OvergangArbeidVilkår`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/overgangarbeid/OvergangArbeidVilkår.kt#L20-L63) setter en seksmånedersperiode fra dato til dato. Innenfor tidsgrensen bruker vilkåret saksbehandlerens vurdering av om medlemmet har rett. Kodeankeret bekrefter ikke i seg selv at kravene i §§ 4-5 og 4-8 er kontrollert.

**Kilde til kode:** [`OvergangArbeidVilkår.kt`, linje 20–63](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/overgangarbeid/OvergangArbeidVilkår.kt#L20-L63). [Flyttesten, linje 44–65](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/overgangarbeid/OvergangArbeidFlytTest.kt#L44-L65) viser en innvilget § 11-17-periode med sluttdato seks måneder minus én dag etter startdatoen. Testen er lest, ikke kjørt.

## Ikke fastslått

Det er ikke bekreftet at kodeankrene håndhever rundskrivets vilkår om reell arbeidssøker, meldeplikt etter § 4-8 eller andre krav. Rundskrivet omtaler § 4-20, men undersøkelsen har ikke bekreftet en operativ reaksjon etter denne bestemmelsen. Det er derfor ikke grunnlag for å hevde at systemet ilegger en tidsbegrenset sanksjon ved brudd. Testen er lest, ikke kjørt. Dette er ikke en full juridisk vurdering.

Kildekontroll: 8. desember 2026. Kodelenkene følger `main` og kan vise nyere kode. [Tilbake til oversikten](lov-og-kode.md).
