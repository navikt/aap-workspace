# § 11-1 a Internasjonal trygdekoordinering: lov og kode

**Kilder:** [Folketrygdloven § 11-1 a hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-1a) og [Navs rundskriv R11-00, § 11-1 a](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_3). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-1-a.md` og `lovinfo/r11-00-11-1-a.md`.

## Kort om rundskrivet

[Rundskrivet](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_3) beskriver § 11-1 a som en folkerettsmarkør, uten selvstendig rettsskapende virkning. Arbeidsavklaringspenger regnes som en ytelse ved sykdom etter trygdeforordningen. Bestemmelsene i kapittel 11 skal tolkes og anvendes i samsvar med relevante regler i EØS-avtalens hoveddel, trygdeforordningen, gjennomføringsforordningen og trygdeavtalene. [Lovteksten](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-1a) sier at kapittelbestemmelsene skal fravikes så langt det er nødvendig av hensyn til de relevante koordineringsreglene, og gir forskriftshjemmel. Rundskrivet viser blant annet til [R45-00 kapittel 11](https://lovdata.no/nav/rundskriv/r45-00/kap11). Dette er Navs omtale av samspillet mellom regelverkene, ikke en kodebeskrivelse.

## Kodekobling

**Mulig faglig kobling, ikke direkte bevis for at § 11-1 a anvendes.** [`Medlemskapvilkåret`](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/medlemskap/Medlemskapvilkåret.kt#L56-L82) bruker en manuell lovvalgs- og medlemskapsvurdering. Koden håndterer tilfeller der lovvalgsland er et annet EØS-land eller et land med avtale. Den nevner ikke § 11-1 a i denne grenen.

**Kilde til kodeblokken:** [`aap-behandlingsflyt/.../Medlemskapvilkåret.kt`, linje 60–62](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/vilkår/medlemskap/Medlemskapvilkåret.kt#L60-L62). Utdraget viser et resultat av registrert lovvalg, ikke en gjennomgang av trygdekoordineringsreglene.

```kotlin
        vurdering.lovvalgslandErAnnetLandIEØSEllerLandMedAvtale() -> Vilkårsvurdering(
            utfall = Utfall.IKKE_OPPFYLT,
            avslagsårsak = Avslagsårsak.NORGE_IKKE_KOMPETENT_STAT,
```

En annen løser har en [TODO om støtte for utenlandsk lovvalg](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/avklaringsbehov/løser/UtenlandskVidereføringLøser.kt#L12-L18). Dette viser en avgrensning i akkurat den funksjonen, ikke at all internasjonal koordinering mangler.

## Ikke fastslått

Disse kodeankrene bekrefter ikke at reglene i trygdeforordningen og trygdeavtalene blir anvendt i alle relevante deler av kapittel 11. Ingen egen operativ implementasjon av § 11-1 a er kartlagt her. Testene er ikke kjørt. Dette er ikke en etterlevelsesvurdering.

Kildekontroll: 8. desember 2026. Lokale rettskildefiler er kopier fra denne datoen; kodelenker følger `main` og kan vise nyere kode. [Tilbake til oversikten](lov-og-kode.md).
