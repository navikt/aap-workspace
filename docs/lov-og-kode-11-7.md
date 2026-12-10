# § 11-7 Aktivitetsplikt: lov og kode

**Kilder:** [Folketrygdloven § 11-7 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-7) og [Navs rundskriv R11-00, § 11-7](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_9). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-7.md` og `lovinfo/r11-00-11-7.md`.

## Kort om rundskrivet

[Rundskrivet](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_9) beskriver medlemmets plikt til å bidra aktivt i prosessen mot arbeid og medvirke til å utarbeide og endre aktivitetsplanen. Aktiviteten skal tilpasses funksjonsnivå og forutsetninger. Uteblivelse eller manglende medvirkning kan utløse vurdering av brudd, men årsakene og konsekvensene må vurderes konkret. Rundskrivet omtaler forhåndsvarsel, gyldig fravær og muligheten for at aktivitetsplanen bør justeres. Det beskriver stans og opphør som ulike utfall og peker på vurdering av barnets beste når aktivitetskrav berører barn.

## Kodekobling

**Operativ håndtering av et registrert brudd, ikke automatisk opprettelse av aktivitetsplanen.** [`VurderAktivitetsplikt11_7Steg`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/aktivitetsplikt/VurderAktivitetsplikt11_7Steg.kt) håndterer vurderingsbehov, forhåndsvarsel og frister. [`Aktivitetspliktvilkåret`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/aktivitetsplikt/Aktivitetspliktvilkåret.kt) bruker saksbehandlers lagrede vurderinger til å utlede periodiserte vilkårsutfall og valg mellom stans og opphør.

**Kilde til kodeblokken:** [`aap-behandlingsflyt/.../Aktivitetspliktvilkåret.kt`, linje 43–53](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/aktivitetsplikt/Aktivitetspliktvilkåret.kt#L43-L53). Utdraget viser at registrert utfall bestemmer konsekvensen i koden, ikke hvordan bruddet skal vurderes juridisk.

```kotlin
                        utfall = when {
                            it.erOppfylt -> Utfall.OPPFYLT
                            else -> Utfall.IKKE_OPPFYLT
                        },
                        manuellVurdering = true,
                        begrunnelse = it.begrunnelse,
                        avslagsårsak = when (it.utfall) {
                            STANS -> Avslagsårsak.BRUDD_PÅ_AKTIVITETSPLIKT_STANS
                            OPPHØR -> Avslagsårsak.BRUDD_PÅ_AKTIVITETSPLIKT_OPPHØR
                            null -> null
                        },
```

[`Effektuer11_7Steg`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/Effektuer11_7Steg.kt) bruker dette i relevant behandling. [Aktivitetsplikt11_7RegelTest](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/underveis/regler/Aktivitetsplikt11_7RegelTest.kt) og [VurderAktivitetsplikt11_7StegTest](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/aktivitetsplikt/VurderAktivitetsplikt11_7StegTest.kt) er testankre for utfall og venting; de er ikke kjørt her.

## Ikke fastslått

De undersøkte ankrene bekrefter ikke at aktivitetsplanen lages eller vedlikeholdes i denne bruddbehandlingen. Det er heller ikke bekreftet automatisk vurdering av gyldig fravær, medisinske årsaker, barnets beste eller om et brudd er så omfattende at opphør er riktig. Saksbehandlerens vurdering og koden som anvender den, må ikke forveksles. Dette er ikke en etterlevelsesvurdering.

Kildekontroll: 8. desember 2026. Kodelenker følger `main` og kan vise nyere kode. [Tilbake til oversikten](lov-og-kode.md).
