# § 11-9 Reduksjon ved aktivitetspliktbrudd: lov og kode

**Kilder:** [Folketrygdloven § 11-9 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-9) og [Navs rundskriv R11-00, § 11-9](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_11). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-9.md` og `lovinfo/r11-00-11-9.md`.

## Kort om rundskrivet

[Rundskrivet](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_11) omtaler reduksjon tilsvarende én dags ytelse ved bestemte brudd uten rimelig grunn. Det viser til forskriftens avgrensede plikter om å møte med Nav, delta på avtalt tiltak, behandling eller utredning, og om å levere etterspurt dokumentasjon innen en fastsatt frist. Møtet med Nav kan være fysisk, på telefon eller video. Rundskrivet skiller slike konkrete plikter fra løpende aktivitetskrav. Det omtaler forhåndsorientering om konsekvensen og en individuell vurdering av rimelig grunn. Det beskriver også en tre måneders frist for vedtak. Reduksjon etter § 11-9 skal ikke ilegges medlem som mottar AAP som arbeidssøker etter § 11-17; rundskrivet viser da til § 4-20. Dette er ikke en kontroll av om koden håndhever disse vilkårene.

## Kodekobling

**Operativ behandlings- og beregningskobling.** [`Aktivitetsplikt11_9`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/behandlingstyper/Aktivitetsplikt11_9.kt) definerer en behandling for vurdering, vedtak, iverksetting og brev. [`VurderAktivitetsplikt11_9Steg`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/aktivitetsplikt/VurderAktivitetsplikt11_9Steg.kt) tar inn vurderingen. Saksbehandlerens vurdering har dato, begrunnelse, bruddtype og om grunnen er rimelig; koden beregner deretter reduksjon fra registrert grunn og dagsats i [`BeregnTilkjentYtelseSteg`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/BeregnTilkjentYtelseSteg.kt#L126-L143).

**Kilde til kodeblokken:** [`aap-behandlingsflyt/.../BeregnTilkjentYtelseSteg.kt`, linje 135–142](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/BeregnTilkjentYtelseSteg.kt#L135-L142). Utdraget viser beregnet reduksjon fra en lagret vurdering, ikke hvordan rimelig grunn fastsettes juridisk.

```kotlin
        return if (vurdering.grunn == Grunn.RIMELIG_GRUNN) {
            Reduksjon11_9(dato = vurdering.dato, dagsats = Beløp(0))
        } else {
            val dagsatsSomSkalTrekkes =
                beregnetTilkjentYtelse.segment(vurdering.dato)?.verdi?.dagsatsFor11_9Reduksjon()
                    ?: error("Fant ikke tilkjent ytelse for 11-9-trekk på aktivitetsplikt-dato ${vurdering.dato}")
            Reduksjon11_9(dato = vurdering.dato, dagsats = dagsatsSomSkalTrekkes)
        }
```

[AktivitetspliktFlytTest](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/flyt/AktivitetspliktFlytTest.kt) og [VurderBrudd11_9LøserTest](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/avklaringsbehov/løser/VurderBrudd11_9LøserTest.kt) er testankre for behandlingsløp og lagring av vurdering. De er lest, ikke kjørt. En utledet reduksjon i Kelvin er ikke dokumentasjon på faktisk postering i utbetalingstjenesten.

## Ikke fastslått

De undersøkte ankrene bekrefter ikke at kravet om forhåndsorientering, tre måneders frist, de nærmere grunnene som er rimelige eller unntaket for arbeidssøker etter § 11-17 kontrolleres automatisk. Koden lagrer og bruker vurderinger, men det er ikke bevis for full dekning av rundskrivets rettslige vilkår. Dette er ikke en etterlevelsesvurdering.

Kildekontroll: 8. desember 2026. Kodelenker følger `main` og kan vise nyere kode. [Tilbake til oversikten](lov-og-kode.md).
