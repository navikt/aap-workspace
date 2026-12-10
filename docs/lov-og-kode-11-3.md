# § 11-3 Oppholdskrav: lov og kode

**Kilder:** [Folketrygdloven § 11-3 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-3) og [Navs rundskriv R11-00 om § 11-3](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_5). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-3.md` og `lovinfo/r11-00-11-3.md`. Rundskrivet beskriver Navs forståelse av regelen, ikke selve lovteksten.

## Kort om rundskrivet

[Rundskrivet til § 11-3](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_5) beskriver oppholdskravet som et løpende vilkår. Hovedregelen omfatter opphold i Norge, i et annet EØS-land eller i et område der trygdeforordningen gjelder for medlemmet gjennom en avtale. For medlemmer som ikke er EØS-borgere, er utgangspunktet opphold i Norge. Trygdeforordningen eller en relevant trygdeavtale kan likevel gi andre rammer. Rundskrivet sier at både avtalens personkrets og geografiske virkeområde må vurderes konkret.

Rundskrivet omtaler to unntak fra hovedregelen. Medisinsk behandling eller arbeidsrettet tiltak i utlandet kan omfattes når aktiviteten faktisk er fastsatt i aktivitetsplanen. Annet utenlandsopphold kan omfattes i inntil fire uker per kalenderår dersom medlemmet har søkt før oppholdet starter og oppholdet er forenlig med aktivitet, oppfølging og kontroll. Etter rundskrivet må **søknaden**, men ikke nødvendigvis **godkjenningen**, foreligge før oppholdet starter. Dette er et sammendrag av [rundskrivets omtale av andre og tredje ledd](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_5), ikke en vurdering av en konkret sak.

## Kodekobling

**Direkte hjemmel og operativ, periodisert vurdering; dekning av alle ledd er ikke verifisert.** [`Vilkårtype.OPPHOLDSKRAV`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/delvurdering/vilkårsresultat/Vilkårtype.kt#L177-L186) oppgir § 11-3 som hjemmel. [`VurderOppholdskravSteg`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/VurderOppholdskravSteg.kt#L51-L103) avstemmer behovet `AVKLAR_OPPHOLDSKRAV` og vurderer vilkåret for relevante behandlingstyper. Ved migrering fra Arena finnes et eget løp bak en toggle. Dette er kodelogikk, ikke bevis for at alle geografiske vilkår håndheves automatisk.

[`Oppholdskravvilkår`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/oppholdskrav/Oppholdskravvilkår.kt#L25-L53) starter med en tidslinje der vilkåret er oppfylt, og lar registrerte saksbehandlervurderinger overstyre perioder. En vurdering som ikke er oppfylt, får avslagsårsaken `BRUDD_PÅ_OPPHOLDSKRAV_STANS`.

**Kilde til kodeblokken:** [`aap-behandlingsflyt/.../Oppholdskravvilkår.kt`, linje 41–43](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/oppholdskrav/Oppholdskravvilkår.kt#L41-L43). Utdraget viser hvordan lagret vurdering brukes, ikke hvordan oppholdskravet vurderes juridisk.

```kotlin
                    utfall = if (it.oppfylt) Utfall.OPPFYLT else Utfall.IKKE_OPPFYLT,
                    avslagsårsak = if (it.oppfylt) null else Avslagsårsak.BRUDD_PÅ_OPPHOLDSKRAV_STANS,
```

[`OppholdskravPeriode`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/oppholdskrav/OppholdskravGrunnlag.kt#L75-L81) lagrer periode, land, utfall og begrunnelse. Søknad om utenlandsopphold har dessuten et eget [`VurderSøknadUtenlandsoppholdSteg`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/utenlandsopphold/VurderSøknadUtenlandsoppholdSteg.kt). Dette viser at søknader kan avklares, ikke at selve unntaksreglene er automatisert. [OppholdskravRegelTest](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/underveis/regler/OppholdskravRegelTest.kt) tester periodiserte utfall. Testene er lest som kildeankre, ikke kjørt her.

## Ikke fastslått

De undersøkte kodeankrene bekrefter ikke automatisk kontroll av EØS-personkrets, trygdeavtalers geografiske virkeområde, fireukersgrensen per kalenderår eller at søknaden om utenlandsopphold ble sendt før oppholdet startet. Det er ikke bevis for at slik kontroll ikke finnes andre steder. En registrert `oppfylt`-verdi viser at noen har gitt en vurdering, ikke hvordan rettsregelen ble anvendt. Sammenlign derfor med oppdatert lovtekst og rundskriv før faglig eller juridisk bruk.

Kildekontroll av de lokale rettskildefilene og kodeankrene: 8. desember 2026. Kodelenker følger `main` og kan vise nyere kode enn den som ble gjennomgått. [Tilbake til oversikten](lov-og-kode.md).
