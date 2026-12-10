# § 11-15 AAP under etablering av egen virksomhet: lov og kode

**Kilder:** [Folketrygdloven § 11-15 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-15) og [Navs rundskriv R11-00, § 11-15](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_18). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-15.md` og `lovinfo/r11-00-11-15.md`. Kildene ble hentet 8. desember 2026.

## Kort om rundskrivet

§ 11-15 åpner for arbeidsavklaringspenger (AAP) mens medlemmet etablerer ny virksomhet som antas å kunne gjøre medlemmet selvforsørget, eventuelt sammen med gradert uføretrygd. Rundskrivet beskriver to faser: utviklingsfase på inntil seks måneder før virksomheten er klar til oppstart, og oppstartsfase på inntil tre måneder etter at vare- eller tjenesteytingen faktisk er i gang. Det kan gis støtte i én eller begge faser. Medlemmet må søke før hver fase, og periodene regnes fra virkningstidspunktet Nav setter for vedtaket.

Rundskrivet sier at dersom flere etablerer virksomheten sammen, må etablererne som mottar AAP samlet dokumentere en eierandel **på over 50 prosent**. Det tillater også at personer med dagpenger deltar, når eierandelen til etablerere med AAP og/eller dagpenger samlet er over 50 prosent. Dette er et sammendrag av rundskrivet, ikke en full juridisk gjennomgang.

## Kodekobling

**Manuell vurdering med operativ periodisering og validering.** Koden lagrer saksbehandlerens vurdering av blant annet ny virksomhet, mulighet for selvforsørgelse, eierandel, fase og nødvendige registreringer. `EtableringEgenVirksomhetVurdering.erGrunnvilkårOppfylt()` behandler enum-verdiene `EIER_MINST_50_PROSENT` og `EIER_MINST_50_PROSENT_MED_FLER` som oppfylte svar. Enum-navnet fastslår ikke rundskrivets grense «over 50 prosent». Kodeankeret viser en kategorisering av et manuelt svar, ikke hvordan den faktiske eierandelen beregnes eller om grensen i rundskrivet er kontrollert.

Validering og faseberegning er operative: tjenesten kontrollerer vurderinger og perioder, og i V1 krever den blant annet aktivt arbeid med virksomheten og registrering i nødvendige offentlige registre for oppstartsfasen. Dette er ikke bevis for at alle rettslige vilkår vurderes automatisk.

**Kilde til kode:** [`EtableringEgenVirksomhetVurdering.kt`, linje 34–51](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/saksbehandler/etableringegenvirksomhet/EtableringEgenVirksomhetVurdering.kt#L34-L51) viser grunnvilkårene, mens [linje 129–133](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/saksbehandler/etableringegenvirksomhet/EtableringEgenVirksomhetVurdering.kt#L129-L133) viser enum-verdiene. [`EtableringEgenVirksomhetService.kt`, linje 105–176](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/etableringegenvirksomhet/EtableringEgenVirksomhetService.kt#L105-L176) viser validering av vurderingene og fasene. [Løsertesten, linje 51–71](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/avklaringsbehov/løser/EtableringEgenVirksomhetLøserTest.kt#L51-L71) bruker enum-verdien som vurderingssvar; den bekrefter ikke at eierandelsgrensen er «over 50 prosent».

## Ikke fastslått

Kodeankrene viser ikke at systemet regner ut eierandel eller håndhever terskelen «over 50 prosent». Denne vurderingen er manuell. Det er heller ikke bekreftet at alle unntak og vilkår i rundskrivet er dekket av kode eller test. De nevnte testene er lest, ikke kjørt. Dette er ikke en juridisk vurdering eller en påstand om full dekning.

Kildekontroll: 8. desember 2026. Kodelenkene følger `main` og kan vise nyere kode. [Tilbake til oversikten](lov-og-kode.md).
