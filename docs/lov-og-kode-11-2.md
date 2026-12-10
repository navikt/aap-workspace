# § 11-2 Forutgående medlemskap: lov og kode

**Kilder:** [Lovtekst hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-2) og [Navs rundskriv R11-00, § 11-2](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_4). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-2.md` og `lovinfo/r11-00-11-2.md`. Lovteksten angir fem års forutgående medlemskap, at det skal ses bort fra visse perioder med tjeneste i internasjonale organisasjoner, og unntak etter andre ledd. Rundskrivet utdyper Navs forståelse; det er ikke lovtekst.

## Kort om rundskrivet

[Rundskrivet til § 11-2 hos Lovdata](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_4) beskriver fem års sammenhengende medlemskap før kravet settes fram som hovedregel. Ved beregningen skal det ses bort fra perioder med tjeneste i bestemte internasjonale organisasjoner. Rundskrivet presiserer også at medlemmet må være medlem av folketrygden på søknadstidspunktet. Trygdeavtaler kan gi unntak fra reglene om forutgående medlemskap og få betydning for hvordan medlemstid fra andre land regnes med.

For unntakene i andre ledd beskriver rundskrivet et krav om minst ett års forutgående medlemskap. I tillegg må ett av alternativene i bokstav a eller b være oppfylt. Etter rundskrivets omtale av bokstav a må beregningstidspunktet etter § 11-19 kunne fastsettes til en tid da medlemmet var medlem. Periodene med medlemskap etter fylte 16 år må også være minst like lange som periodene uten. Bokstav b gjelder når periodene uten medlemskap etter fylte 16 år til sammen er fem år eller mindre på søknadstidspunktet. Se [rundskrivets avsnitt om andre ledd](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_4). Dette er en oppsummering av rundskrivet, ikke en bekreftelse på at koden håndhever vilkårene.

**Kodekobling: direkte hjemmel og operativ vurderingsflyt, men ikke verifisert dekning av alle ledd.** [`VurderForutgåendeMedlemskapSteg`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/VurderForutgåendeMedlemskapSteg.kt) vurderer medlemskapsvilkåret og lagrer vilkårsresultatet. Steget kan kreve manuell avklaring og har et særskilt spor ved yrkesskade. [`Avslagsårsak.IKKE_MEDLEM_FORUTGÅENDE`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/delvurdering/vilkårsresultat/Avslagsårsak.kt#L22) har eksplisitt hjemmel i § 11-2.

**Kilde til kodeblokken:** [`aap-behandlingsflyt/.../Avslagsårsak.kt`, linje 22](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/delvurdering/vilkårsresultat/Avslagsårsak.kt#L22). Utdraget viser hjemmelmerkingen, ikke hvordan medlemskapet vurderes.

```kotlin
IKKE_MEDLEM_FORUTGÅENDE(kode= "11-2", hjemmel = "§ 11-2", Avslagstype.KUN_INNGANGSVILKÅR),
```

| Del av kodekoblingen | Hva som kan etterprøves |
|---|---|
| Automatisk vurdering | [`ForutgåendeMedlemskapVurderingService`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/medlemskap/ForutgåendeMedlemskapVurderingService.kt#L25-L33) tar utgangspunkt i en femårsperiode. Koden tillater automatisk behandling blant annet ved inntekt i Norge eller MEDL-opplysninger, og avviser automatisk behandling ved angitte indikatorer på utenlandstilknytning. Dette beskriver kodeatferd, ikke en juridisk konklusjon om medlemskap. |
| Manuell vurdering | [`ManuellVurderingForForutgåendeMedlemskap`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/lovvalgmedlemskap/ManuellVurderingForForutgåendeMedlemskap.kt#L14-L33) har egne felt for hovedvilkåret og to unntak. Metoden `oppfyllerForutgåendeMedlemskap()` gir oppfylt hvis minst ett felt er oppfylt; kommentaren sier at metoden ikke tar høyde for yrkesskade. |
| Utfall og migrering | [Flyttesten](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/flyt/ForutgåendeMedlemskapFlytTest.kt) har scenarier for avslag og unntak. [`ArenaMigreringMapper`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/arena/ArenaMigreringMapper.kt) nevner første ledd ved migrering av en tidligere vurdering. Migreringskoblingen beviser ikke hvordan nye saker vurderes. |

Selve vurderingen er mer opplysende enn hjemmelsteksten. **Kilde til kodeblokken:** [`aap-behandlingsflyt/.../ForutgåendeMedlemskapVurderingService.kt`, linje 30–33](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/medlemskap/ForutgåendeMedlemskapVurderingService.kt#L30-L33). Utdraget viser hvordan femårsperioden bygges for denne funksjonen, ikke om alle unntak er håndtert.

```kotlin
        val forutgåendePeriode = Periode(rettighetsPeriode.fom.minusYears(5), rettighetsPeriode.tom)
        val (førsteDelVurderinger, andreDelVurdering) = vurderDeler(grunnlag, forutgåendePeriode)

        val originalResultat = kanBehandlesAutomatisk(førsteDelVurderinger, andreDelVurdering)
```

Dette er en automatisk vurdering i koden, ikke en kontroll av om lovens tidsvilkår er dekket i alle løp. Den manuelle vurderingens metode har et eget forbehold om yrkesskade; se [hele metoden](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/lovvalgmedlemskap/ManuellVurderingForForutgåendeMedlemskap.kt#L28-L33).

**Ikke fastslått fra disse kodeankrene:** Om ettårskravet og tidsvilkårene i unntakene a og b håndheves i alle relevante løp, eller hvordan tjeneste i internasjonale organisasjoner og trygdeavtaler håndteres. Felt som ligner lovens unntak er ikke alene bevis for full dekning. En utvikler og en fagperson må kontrollere hele flyten mot gjeldende rett før denne oversikten brukes som etterlevelsesvurdering.

Bruk oppdatert lovtekst og rundskriv ved faglig eller juridisk vurdering. Kildekontroll av de lokale lov- og rundskrivsfilene og kodeankrene for § 11-2: 8. desember 2026. Kodelenker følger `main` og kan vise nyere kode enn den som ble gjennomgått. [Tilbake til oversikten](lov-og-kode.md).
