# § 11-31 Nytt krav om arbeidsavklaringspenger: lov og kode

**Kilder:** [Folketrygdloven § 11-31 hos Lovdata](https://lovdata.no/dokument/NL/lov/1997-02-28-19/%C2%A711-31) og [Navs rundskriv R11-00, kapittel 34](https://lovdata.no/nav/rundskriv/r11-00#KAPITTEL_34). Lokale kopier: `lovinfo/folketrygdloven-kapittel-11-11-31.md` og `lovinfo/r11-00-11-31.md`. Kildene ble hentet 8. desember 2026.

## Kort om rundskrivet

§ 11-31 regulerer når medlemmet må sende ny søknad. Har AAP vært stanset eller opphørt i mer enn 52 uker, kreves ny søknad og en ny vurdering av vilkårene. Rundskrivet beskriver at utfallet da kan bli en ny stønadsperiode. Ved vurderingen av stans ser Nav på perioder uten utbetaling, men rundskrivet nevner perioder som skal holdes utenfor, blant annet avtalt egenfinansiert utdanning og ordinær lønn i tiltak.

Det kreves også ny søknad før 52 uker er gått når saken har vært opphørt, arbeidsevnen er ferdig avklart eller medlemmet har fått AAP som arbeidssøker etter § 11-17. Opphør omfatter blant annet utløpt maksimal stønadsperiode; ferdig avklaring kan også være overgang til § 11-18. Ved gjenopptak etter stans innen 52 uker prøves verken medlemskapsvilkåret i § 11-2 eller inngangskravet om minst 50 prosent nedsatt arbeidsevne på nytt. Etter opphør eller ferdig avklaring må inngangsvilkårene prøves på nytt. Ny søknad gir ikke automatisk ny stønadsperiode: ved mindre enn 52 uker siden sist ytelse fortsetter medlemmet i den tidligere perioden dersom vilkårene er oppfylt. Retten til forlengelse etter § 11-12 må vurderes før en ny ordinær periode. Rundskrivet skiller dermed mellom nytt krav, gjenopptak og ny stønadsperiode.

Perioder med foreldrepenger opptjent på grunnlag av AAP regnes ikke som stans. Hvis AAP skal starte igjen umiddelbart etter foreldrepengene, trenger medlemmet ikke søke. For permisjon uten foreldrepenger etterpå beskriver rundskrivet søknad om gjenopptak av tidligere sak uten ny prøving av inngangsvilkårene. Dette er et sammendrag av rundskrivet, ikke en påstand om at koden håndhever disse reglene.

## Kodekobling

**Manuell vurdering av stønadsperioden og operativ mapping.** Saksbehandlerløsningen mottar opplysninger om ordinær AAP de siste 52 ukene, gjenværende kvote og om grunnlaget gjelder stans eller opphør. Koden utleder `NY_STØNADSPERIODE` bare når **både** feltet for ordinær AAP siste 52 uker og feltet for gjenværende kvote er `false`. Har medlemmet gjenværende kvote, velger denne mappingen gjenopptak eller gjeninntreden også når 52-ukersfeltet er `false`. Rundskrivet beskriver derimot full ny prøving etter mer enn 52 uker. Dette er en mulig uoverensstemmelse mellom den avgrensede kodegrenen og rundskrivets regel, ikke bevis for at utfallet i hele behandlingsflyten blir feil. Koden beregner ikke selv varigheten av stansen her.

**Kilde til kode:** [`StønadsperiodeLøsningDto.kt`, linje 15–50](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/saksbehandler/st%C3%B8nadsperiode/St%C3%B8nadsperiodeL%C3%B8sningDto.kt#L15-L50) og [`StønadsperiodeGrunnlag.kt`, linje 35–77 og 95–123](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/faktagrunnlag/saksbehandler/st%C3%B8nadsperiode/St%C3%B8nadsperiodeGrunnlag.kt#L35-L77). Løseren lagrer vurderingen og viderefører tidligere vedtatte vurderinger, jf. [`AvklarStønadsperiodeLøser.kt`, linje 24–46](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/behandling/avklaringsbehov/l%C3%B8ser/AvklarSt%C3%B8nadsperiodeL%C3%B8ser.kt#L24-L46).

**Automatisk standard, ikke regelbevis.** `AvklarStønadsperiodeSteg` setter automatisk kravtypen til ny stønadsperiode i den vanlige søknadsgrenen. En særgren for krav kant i kant med en Arena-sak setter også ny stønadsperiode selv når feltet for ordinær AAP siste 52 uker er `true`. Det er ikke samme mapping som i saksbehandlerløsningen. Steget viser ikke at det vurderer stans over 52 uker, opphør, ferdig avklart arbeidsevne, arbeidssøkerperioder eller foreldrepenger etter § 11-31. Koden merker standardvurderingen som en antakelse.

**Kilde til kode:** [`AvklarStønadsperiodeSteg.kt`, linje 151–194](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/main/kotlin/no/nav/aap/behandlingsflyt/forretningsflyt/steg/AvklarSt%C3%B8nadsperiodeSteg.kt#L151-L194).

Testene er lest, ikke kjørt. `AvklarStønadsperiodeLøserTest` prøver mappingen fra oppgitte felt til ny stønadsperiode, gjenopptak etter stans og gjeninntreden etter opphør. Den prøver ikke beregning av stansens varighet, unntakene for nytt krav eller foreldrepengeregelen. Se [testen, linje 164–276](https://github.com/navikt/aap-behandlingsflyt/blob/main/behandlingsflyt/src/test/kotlin/no/nav/aap/behandlingsflyt/behandling/avklaringsbehov/løser/AvklarStønadsperiodeLøserTest.kt#L164-L276).

## Ikke fastslått

Jeg fant ikke verifisert kode som beregner om stansen har vart i mer enn 52 uker, teller perioder som skal holdes utenfor, eller utleder krav om ny søknad fra opphør, ferdig avklart arbeidsevne eller AAP som arbeidssøker. Jeg fant heller ikke kode som håndterer at kvalifiserende foreldrepenger ikke teller som stans. Disse delene kan være gjenstand for manuell vurdering eller ligge utenfor de undersøkte kodeankrene. Det mulige avviket i mappingen må avklares mot hele behandlingsløpet før det kan konkluderes om faktisk vedtak eller rettsanvendelse.

Rundskrivet omtaler også forskriftens skille mellom ny stønadsperiode og videreføring av tidligere periode. Kodeankrene viser intern typeklassifisering, men ikke full regelhåndheving av dette skillet. Kildetekst alene dokumenterer ikke kodedekning. Nøyaktig behandling av grensen ved 52 uker er heller ikke fastslått her: lovteksten sier «mer enn 52 uker», mens rundskrivet beskriver videreføring når det er «mindre enn 52 uker».

Kildekontroll: 8. desember 2026. Kodelenkene følger `main` og kan vise nyere kode. [Tilbake til oversikten](lov-og-kode.md).
