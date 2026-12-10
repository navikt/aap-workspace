# § 11-4 Alder: lov og kode

**Kilder:** [Folketrygdloven § 11-4 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-4) og [Navs rundskriv R11-00, § 11-4](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_6). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-4.md` og `lovinfo/r11-00-11-4.md`.

## Kort om rundskrivet

[Rundskrivet](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_6) omtaler 18 år som tidligste tidspunkt for rett til arbeidsavklaringspenger og utgangen av måneden ved fylte 67 år som siste tidspunkt. Alder er både et inngangsvilkår og et løpende vilkår. For krav satt fram fra og med dagen medlemmet fyller 62 år, beskriver rundskrivet inntektsvilkåret med to alternativer: minst ett grunnbeløp i relevant år eller minst tre grunnbeløp samlet i de tre relevante årene før arbeidsevnen ble nedsatt. Vilkåret gjelder bare når medlemmet har rett til fullt uttak av alderspensjon. Det er kravtidspunktet, ikke tidspunktet for innvilgelse, som er relevant for 62-årsgrensen.

## Kodekobling

**Direkte hjemmel og operativ aldersvurdering.** [`Vilkårtype.ALDERSVILKÅRET`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/delvurdering/vilkårsresultat/Vilkårtype.kt#L17-L26) har hjemmel § 11-4. [`Aldersvilkåret`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/alder/Aldersvilkåret.kt#L33-L60) setter ikke oppfylt før fylte 18 år, oppfylt fra 18-årsdagen og ikke oppfylt fra dagen etter utgangen av måneden ved fylte 67. [AldersvilkåretTest](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/alder/AldersvilkåretTest.kt) tester grensene; testen er ikke kjørt her.

**Kilde til kodeblokken:** [`aap-behandlingsflyt/.../Aldersvilkåret.kt`, linje 33–34](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/alder/Aldersvilkåret.kt#L33-L34). Utdraget viser hvordan siste dag for aldersvilkåret beregnes, ikke inntektsvilkåret etter andre ledd.

```kotlin
        val sisteDagAldersvilkåretErOppfylt =
            YearMonth.from(faktagrunnlag.fyller(67)).atEndOfMonth()
```

For inntektssporet beregner [`InntektsbortfallVurderingService`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/inntektsbortfall/InntektsbortfallVurderingService.kt#L16-L40) om søkeren er under 62 ved start på rettighetsperioden eller om inntekten oppfyller alternativene 1 G og 3 G. Koden har manuell vurdering av rett til fullt pensjonsuttak gjennom [`InntektsbortfallVilkår`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/inntektsbortfall/InntektsbortfallVilkår.kt). Dette er synlig kodeatferd, ikke bekreftet samsvar med alle ledd.

## Ikke fastslått

Inntektstjenesten bruker startdatoen for rettighetsperioden ved 62-årssjekken, mens rundskrivet knytter grensen til kravtidspunktet. Disse datoene er ikke bekreftet å falle sammen i alle saker. Koblingen mellom inntektsårene og tidspunktet for minst halvert arbeidsevne er heller ikke fullstendig kontrollert, og retten til fullt uttak vurderes i et manuelt spor. Testankrene er lest, ikke kjørt. Dette er ikke en etterlevelsesvurdering.

Kildekontroll: 8. desember 2026. Kodelenker følger `main` og kan vise nyere kode. [Tilbake til oversikten](lov-og-kode.md).
