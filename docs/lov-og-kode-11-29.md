# § 11-29 Forholdet til ytelser etter annen lovgivning: lov og kode

**Kilder:** [Folketrygdloven § 11-29 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-29) og [Navs rundskriv R11-00, § 11-29](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_32). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-29.md` og `lovinfo/r11-00-11-29.md`. Kildene ble hentet 8. desember 2026.

## Kort om rundskrivet

Rundskrivet beskriver at AAP ikke utbetales i den utstrekning en ordning under annen lovgivning dekker samme inntektstap. Det gir eksempler på ordninger og omtaler også tilfeller der ytelsene ikke skal samordnes, eller der en annen ordning har ansvar for samordningen. Eksemplene er ikke en uttømmende liste.

For sykestipend fra Lånekassen sier rundskrivet at AAP ikke kan mottas samtidig i perioden medlemmet har rett til sykestipend. Det omtaler også de første 14 karensdagene. Kvalifiseringsstønad er derimot subsidiær til AAP. Rundskrivet viser til Sivilombudets uttalelse SOM-2023-890 og sier at AAP skal innvilges og utbetales uavhengig av kvalifiseringsstønad for samme periode; § 11-29 gir ikke hjemmel for bortfall av AAP i dette tilfellet. Virkningstidspunktet fastsettes etter § 22-13.

Rundskrivet sier at offentlige tjenestepensjonsordninger selv samordner sine ytelser med AAP. Privat AFP og livsvarig offentlig AFP samordnes ikke med AAP. For tidsbegrenset offentlig AFP som ikke kan kombineres med AAP, er det AFP som skal avslås eller stanses, ikke AAP etter § 11-29. Rundskrivet sier at det ikke er gitt forskrift etter paragrafens andre ledd.

## Kodekobling

**Operativ kodekobling, sykestipend.** Systemet lagrer vurderte perioder med sykestipend. Vilkåret markerer perioder med sykestipend som ikke oppfylt og knytter avslagsårsaken til § 11-29. Avklaringen er manuell. Koden kobler ikke selv periodene til rett til sykestipend, Lånekassens karensperiode eller om samme inntektstap dekkes etter en annen ordning.

**Kilde til kodeblokken:** [`SamordningAnnenLovgivningVilkår.kt`, linje 35–42](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilk%C3%A5r/samordning/annenlovgivning/SamordningAnnenLovgivningVilk%C3%A5r.kt#L35-L42).

```kotlin
        return if (mottarSykestipend) {
            Vilkårsvurdering(
                utfall = Utfall.IKKE_OPPFYLT,
                manuellVurdering = true,
                begrunnelse = "Mottar sykestipend",
                faktagrunnlag = grunnlag,
                avslagsårsak = Avslagsårsak.INNTEKTSTAP_DEKKES_ETTER_ANNEN_LOVGIVNING
            )
```

Steget oppdaterer vurderingsbehovet og vurderer vilkåret med sykestipendgrunnlaget. Studentflyttesten viser at perioden med registrert sykestipend gir ikke oppfylt vilkår; testen er lest, ikke kjørt. [`SykestipendSteg.kt`, linje 46–72](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/SykestipendSteg.kt#L46-L72), [`StudentFlytTest.kt`, linje 94–118](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/student/StudentFlytTest.kt#L94-L118).

**Ikke kartlagt som operativ dekning, andre eksempler.** Den gjennomgåtte vilkårsmodellen bruker sykestipendgrunnlag. At § 11-29 er hjemmeltekst for avslagsårsak eller finnes i vilkårstypen, viser ikke at kvalifiseringsstønad, tjenestepensjon, sosialhjelp, lønnsgaranti eller AFP blir vurdert etter dette vilkåret. Kilde for vilkårskoblingen: [`Vilkårtype.kt`, linje 123–132](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/delvurdering/vilk%C3%A5rsresultat/Vilk%C3%A5rtype.kt#L123-L132).

## Ikke fastslått

Det er ikke fastslått at den manuelle sykestipendvurderingen følger alle periodereglene i rundskrivet, herunder karensdagene. Det er heller ikke funnet direkte kodebevis for de øvrige eksemplene i rundskrivet. Testene er lest, ikke kjørt. Dette er en sporingsoversikt, ikke juridisk rådgivning eller en vurdering av full dekning.

Kildekontroll: 8. desember 2026. Kodelenkene følger `main` og kan vise nyere kode. [Tilbake til oversikten](lov-og-kode.md).
