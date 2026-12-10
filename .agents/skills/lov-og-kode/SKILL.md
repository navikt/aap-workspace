---
name: lov-og-kode
description: Koble én paragraf i folketrygdloven kapittel 11 til rundskriv og AAP-kode. Bruk når en bruker ber om neste paragraf, § 11-x, eller en lov-og-kode-side i docs/.
---

# Én paragraf: lov, rundskriv og kode

Arbeid med **én uttrykkelig angitt paragraf per oppdrag**. Lag ikke sider for andre paragrafer, selv om du finner henvisninger til dem. Dokumentasjonen er en sporingsoversikt, ikke juridisk rådgivning eller en etterlevelsesvurdering.

## Inndata

- Paragrafnummer, for eksempel `11-5` eller `11-1-a`.
- Lovtekst: `lovinfo/folketrygdloven-kapittel-11-<nummer>.md`.
- Rundskriv: `lovinfo/r11-00-<nummer>.md`.
- Eksisterende sider: `docs/lov-og-kode-11-1.md`, `docs/lov-og-kode-11-2.md` og `docs/lov-og-kode-11-5.md` viser formatet. Se `docs/lov-og-kode.md` for oversikten og `docs/index.html` for venstremenyen.

Hvis en rettskildefil mangler, stopp og si hvilken kilde som mangler. Ikke fyll tomrommet ved å gjette. Skil mellom lokale kopier med hentet dato og oppdatert tekst hos Lovdata.

## Undersøkelse

1. Les **hele** paragrafen i både lovteksten og rundskrivet. Bruk [Lovdata, folketrygdloven kapittel 11](https://lovdata.no/dokument/NL/lov/1997-02-28-19/KAPITTEL_4-7) og [R11-00](https://lovdata.no/nav/rundskriv/r11-00) som lenker til oppdatert kilde. Ikke kopier gammel eller opphevet tekst som om den var gjeldende rett.
2. Søk i aktuelle lokale AAP-repoer etter eksakt paragrafnummer, hjemler, vilkårstype, steg, beregningsregel, avklaringsbehov, avslagsårsak og tester. Bruk ikke nummeret `11-1` som treff på `11-10`. Les implementasjon og test rundt treffene før du knytter dem til paragrafen. Start med `aap-behandlingsflyt`; undersøk andre repoer bare når flyten krever det.
3. Klassifiser hvert kodeanker: **operativ kodekobling**, **bare hjemmel/tekstmerking**, **mulig faglig kobling uten direkte bevis** eller **ikke kartlagt**. En navnelikhet, kommentar, test eller hjemmeltekst alene beviser ikke at alle ledd er implementert. Beskriv særgrener, miljøvalg og usikkerhet eksplisitt.

## Skriv én side

Opprett eller oppdater `docs/lov-og-kode-<nummer>.md` med:

- H1 med paragrafnummer og emne.
- Kildelenker til riktig paragraf og riktig del av rundskrivet hos Lovdata, samt filnavn for begge lokale kopier. Lovtekst, rundskriv og kode skal navngis hver for seg.
- `## Kort om rundskrivet`: kort, presist sammendrag av hovedregel og relevante unntak. Ta med vilkår som endrer betydningen; ikke gjør et rundskrivssammendrag til en ny rettsregel. Ikke påstå at koden håndhever sammendraget.
- `## Kodekobling`: hva koden faktisk gjør, med kildelenker til filene på `main` og tydelig klassifisering av bevisstyrken. Bruk korte **ordrette** kodeblokker når de viser et vesentlig valg bedre enn prosa. Sett en synlig **«Kilde til kodeblokken»** rett foran hver kodeblokk, med lenke til nøyaktig kildefil og linjeintervall. Forklar kort hva utdraget viser og ikke viser. Ikke bruk reelle identifikatorer eller saksdata.
- `## Ikke fastslått` eller tilsvarende: hvilke ledd, overgangsregler, særtilfeller eller avhengigheter som **ikke** er bekreftet. Oppgi om tester er lest eller kjørt, og dato for kildekontrollen.

Hold tekst og lenker lesbare. Følg norsk klarspråk; behold tekniske identifikatorer ordrett. Ikke rediger koden eller de lokale rettskildefilene som en del av kartleggingen.

## Navigasjon og kontroll

- Legg til én lenke til den nye siden under `.paragrafer` i `docs/index.html`; `href` og `data-dokument` må være identiske. Behold numerisk rekkefølge, med bokstavparagrafer etter tilhørende nummer.
- Legg til én lenke og nøktern status i `docs/lov-og-kode.md`. Ikke legg til tomme sider for paragrafer som ikke er undersøkt.
- Kontroller at alle lokale filreferanser finnes, kodelenkene peker til eksisterende filer, Lovdata-lenkene har riktig paragraf, og kodeblokker stemmer ordrett med undersøkt kildekode. Kjør `git diff --check`. Kontroller at navigasjonen viser siden og at gamle paragrafsider er uendret.
- Rapporter kontroller og forbehold hver for seg. Dersom lovtekst, rundskriv og kode ser ut til å være uenige, dokumenter hva hver kilde sier; avgjør ikke juridisk riktig tolkning selv.
