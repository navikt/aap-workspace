---
name: aap-errors
description: Undersøk feil siste døgn i aap-namespace ved hjelp av observability-debugging.
---

Last inn og følg skillen `observability-debugging`.
Undersøk siste 24 timer i Loki med `service_namespace="aap"` og `k8s_cluster_name="prod"`, med mindre brukeren angir et annet miljø.
Filtrer på error/fatal (uavhengig av store/små bokstaver), og grupper feil per app og feilmønster.
Sjekk også jobbfeil uavhengig av loggnivå, særlig Motor-meldingen `Feil under prosessering av jobb` på WARN. Skill feilende forsøk fra jobber som fortsatt er FEILET ved hjelp av `motor_jobb_feilet_total` og `motor_antall_jobber_feilet`; ikke summer replikaer som rapporterer samme kø.
Oppsummer kort berørte apper og omfang.
Spør brukeren om du skal finne årsaken før du undersøker videre.
Når du kjøres i `aap-workspace`, er kildekoden til alle appene tilgjengelig i underrepoene; bruk den i årsaksanalysen.
