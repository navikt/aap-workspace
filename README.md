## AAP-workspace
Setter opp et workspace for AAP-utviklere. 
Slik får du alle aap-repoene i samme mappe, og kan bygge dem sammen.

Forutsetter at gh-cli er installert, og at den er logget inn.

Har `mise.toml`. Kjør `mise install` for å ha riktige tools.

### Komme i gang
Kjør

```sh
./init.sh
```
for å initialisere.  Det vil laste ned alle AAP-repoene, og lage en gradle-config.

Deretter kan du åpne mappen til dette repoet i IntelliJ IDEA, 
eller en annen IDE for å ha alle repoene tilgjengelig i samme editor samtidig. 
Du kan også velge å åpne ett og ett repo. 

Du kan bygge alle AAP-repoene samtidig ved å bruke `./gradlew build` osv. fra denne mappen.

### git-all.sh
Scriptet ./git-all.sh utfører en git kommando i alle repoene.

Eksempel: 
```shell
./git-all.sh checkout main
./git-all.sh pull
```
Vær forsiktig.

### update-contracts.py

Oppdaterer AAP-kontraktavhengigheter i `aap-*/gradle/libs*.toml` til nyeste
stabile GitHub-release. Krever Git og innlogget GitHub CLI (`gh auth login`).
Scriptet har ingen eksterne Python-avhengigheter; Python-kravet er deklarert
i filen.

Kjør med [uv](https://docs.astral.sh/uv/), som henter Python 3.11+ ved behov:

```shell
uv run --script update-contracts.py
```

Har du allerede Python 3.11+, kan du bruke `python3 update-contracts.py`.
Bruk `--directory /sti/til/workspace` for å velge en annen workspace-mappe.

Legg til `--include-komponenter` for også å oppdatere `no.nav.aap.kelvin`-
avhengigheter til nyeste stabile release av `aap-kelvin-komponenter`:

```shell
uv run --script update-contracts.py --include-komponenter
```

Flagget inkluderer også hovedversjonsoppgraderinger. Uten flagget oppdateres
bare kontraktavhengigheter.

Scriptet viser foreslåtte endringer og ber om bekreftelse før lokale filer
endres. Deretter kan du velge å opprette én PR per endret app. Dette krever
push- og PR-tilgang og lager commits og pusher brancher fra isolerte worktrees
basert på repoenes eksterne standardbrancher. Tester overlates til CI.

### Prod-errors-script

Kjør `uv run aap-prod-errors.py` for å oppsummere feillogger og jobbfeil i AAPs produksjonsmiljø. Skriptet bruker Loki og Mimir og krever tilgang via naisdevice. Det ser fire timer tilbake som standard; bruk --hours 24 for å se siste døgn.

### git-workspace.py
Interaktiv Git-oversikt for repoene rett under denne mappen, inkludert Git-worktrees.
Krever [uv](https://docs.astral.sh/uv/); Python og TUI-avhengigheter hentes automatisk.

```shell
./git-workspace.py
```

Bruk pil opp/ned for å navigere og mellomrom for å velge/velge bort repoer.
Status for markert repo vises i sidepanelet; valgte repoer markeres tydelig.
Bruk `a` for alle/ingen, `s` for status,
`r` for å oppdatere og `b` for å bytte branch i valgte repoer.
Branchbytte bekreftes i en dialog. `q` avslutter.
Status gjelder alle repoer dersom ingen er valgt.

Kan også brukes uten TUI:

```shell
./git-workspace.py status
./git-workspace.py status --repo aap-oppgave --repo aap-behandlingsflyt
./git-workspace.py switch main --all
./git-workspace.py switch main --repo aap-oppgave
./git-workspace.py --directory /sti/til/workspace status
```

CLI-branchbytte krever eksplisitt `--all` eller `--repo` og kjøres uten dialog.
Scriptet bruker vanlig `git switch`, uten force, stash eller reset.
Remote-brancher kan opprette en lokal tracking-branch, som med vanlig Git.
Repoer som feiler vises tydelig; resten forsøkes fortsatt. CLI returnerer en
feilkode hvis et repo feiler. Et batchbytte er ikke atomisk: vellykkede bytter
blir ikke rullet tilbake dersom et annet repo feiler.

### latest-changed-repos.sh

Viser sammendrag av hvilke endringer som er gjort nylig i repoene. 
Bruk den feks. for å se hva du har gjort i løpet av dagen.
