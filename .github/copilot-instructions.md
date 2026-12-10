# AAP workspace

## Repository boundaries and existing instructions

This repository assembles independently cloned `navikt/aap-*` repositories for AAP
(Arbeidsavklaringspenger). It is a Gradle composite build, not a single application
or a monorepo with one Git history.

- Changes inside a cloned repository belong to its own Git worktree. Use
  `git -C <repo> status` and `git -C <repo> diff`; the workspace's Git status does
  not show those changes. Leave changes uncommitted unless explicitly requested,
  and check that repository's Git rules before committing, pushing or opening PRs.
- Before editing a child repository, read its README, AI instructions and any
  instructions in the affected subdirectory. Existing entry points include
  `aap-arenaoppslag/AGENTS.md` (authoritative; also links to `.agents/skills/`),
  `aap-api-intern/AGENTS.md`, `aap-statistikk/AGENTS.md`, and
  `aap-brev/.github/{copilot-instructions.md,agents.md}`. Their service-specific
  rules are not interchangeable.
- Child repositories are ignored by the workspace `.gitignore`. Searches that
  honor ignore rules can miss their source files. Scope searches to the relevant
  clone and use `rg --no-ignore` with source globs and exclusions for generated
  directories when necessary.
- `aap-repos.txt` controls cloning. `./init.sh` requires an authenticated `gh` CLI,
  clones missing repositories and regenerates `settings.gradle.kts`.
  `./gen-settings-gradle-kts.sh > settings.gradle.kts` regenerates only the Gradle
  configuration. That file is generated and Git-ignored: change the generator,
  not just its output, when changing workspace build wiring.
- `./git-all.sh <git arguments>` runs the command in every child Git repository.
  Do not use it for an operation intended for only one repository.

## Build, test and lint

### Gradle backends

Run these commands from the workspace root:

```sh
./gradlew build       # Build and test all included Gradle builds
./gradlew check       # Run each included build's check task
./gradlew assemble    # Assemble all included builds

# One application module
./gradlew :aap-arenaoppslag:app:build
./gradlew :aap-arenaoppslag:app:test

# One test class, or one test method (including its Norwegian display name)
./gradlew :aap-arenaoppslag:app:test --tests 'no.nav.aap.arenaoppslag.SakApiTest'
./gradlew :aap-arenaoppslag:app:test --tests 'no.nav.aap.arenaoppslag.SakApiTest.Henter sak med vedtak via saksnummer'

# Explicit static analysis on a module
./gradlew :aap-behandlingsflyt:app:detekt

# Local backend with fake integrations
./gradlew :aap-behandlingsflyt:app:runTestApp
```

The workspace defines aggregate `clean`, `build`, `assemble` and `check` tasks.
For tests, use `:<included-build-directory>:<module>:test`, or change into the
child repository and use its wrapper (for example, `./gradlew :app:test`).
Check its `settings.gradle.kts` for module names; domain and repository tests
can live outside `app`.

JDK requirements come from the wrapper and the repository's `aap.conventions`
plugin in `build-logic` or `buildSrc`; do not assume one JDK version across all
clones. Database integration tests commonly require Docker/Testcontainers with
PostgreSQL. Arena-oppslag instead uses `H2TestBase` with Oracle compatibility
and test-specific Flyway datasets.

Detekt configuration and task names are repository-specific. In behandlingsflyt,
`check` deliberately excludes Detekt, so run it explicitly; in arenaoppslag,
Detekt is configured to auto-correct and ignore failures, so inspect both file
changes and reports. Follow local full-suite requirements before finishing
backend changes, even when using test filters during development.

### TypeScript frontends

Run package commands inside the relevant clone, using its `packageManager` and
lockfile. For `aap-saksbehandling`:

```sh
cd aap-saksbehandling
yarn install
yarn dev
yarn build
yarn typecheck
yarn lint
yarn test
yarn test lib/utils/request.test.ts
yarn test lib/utils/request.test.ts -t 'mineOppgaverQueryParams'
yarn exec prettier --check <changed-file>
```

The test runner is Vitest. Saksbehandling has separate Node and DOM projects in
`vitest.config.mts`; `.test.tsx` and hook tests use DOM setup. Other frontends
have their own scripts and configurations. Shared formatting/lint configuration
is published from `aap-felles-frontend`. Private frontend packages require
`NODE_AUTH_TOKEN` with `read:packages` and Nav SSO authorization.

## Architecture and cross-repository conventions

- `aap-behandlingsflyt` owns case-processing flows. Its `app` composes the Ktor
  server, `api` exposes routes, `behandlingsflyt` holds domain logic, and
  `repository` implements persistence and external gateways. Postmottak handles
  incoming journal posts; oppgave handles work allocation; brev handles letter
  ordering, journaling and distribution. Frontends call these separate services,
  rather than a single workspace backend.
- `aap-api-intern` combines data from Kelvin and the legacy Arena system.
  `aap-arenaoppslag` is a read-only Oracle lookup service in FSS, not a writable
  PostgreSQL service. Preserve its Route -> Service -> Repository -> DataSource
  layering, raw JDBC access, `tilKontrakt()` response mapping and monitored
  Caffeine caches.
- `aap-kelvin-komponenter` supplies shared DB/HTTP/server infrastructure, domain
  value types, timelines and the persistent job engine (`motor`, `JobbUtfører`).
  The workspace generator explicitly substitutes `no.nav.aap.kelvin:<module>`
  dependencies with local projects, excluding `build-logic` and `version-catalog`.
  The published version catalog is consumed separately through `kelvinLibs`;
  changing a local library does not automatically update that catalog artifact.
- API contracts live in separately published `kontrakt` or `api-kontrakt` modules.
  Preserve consumer compatibility and map external contracts into local domain
  models where the repository requires it. In brev, domain services depend on
  gateway/repository interfaces; concrete wiring belongs in `konstruer()`.
  Prefer the shared DB transaction APIs there rather than opening connections.
- Frontends use React/Next.js and Nav Aksel. In saksbehandling, backend access
  goes through server-side services and `lib/services/apiFetch.ts`, with token
  acquisition via `getToken`; preserve that server/client boundary.
- Backend OpenAPI and frontend TypeScript types are coupled. For behandlingsflyt,
  run `./gradlew :aap-behandlingsflyt:app:genererOpenApiJson` from the workspace,
  then `yarn gentypes:fil` in saksbehandling to read the sibling `openapi.json`.
  Its `gentypes:behandlingsflyt`, `gentypes:postmottak` and `gentypes:oppgave`
  scripts instead read running services on ports 8080, 8070 and 8084.
  Regenerate schema declarations rather than hand-editing them.
- Use Norwegian domain terminology in names and follow the target repository's
  language rules. Personal identifiers belong in request bodies, not URLs;
  sensitive logging uses the service's secure logger, not ordinary logs.
  In api-intern, new endpoints are consumer-specific and use the tilgang plugin.
  In arenaoppslag, `/intern/*` is frozen; use `/api/v1/*` or `/api/intern/*`.
- Statistikk receives events through REST POST calls. Its local instructions
  cover fixture regeneration and BigQuery view deployment: new views must also
  be registered in `.github/workflows/deploy_bigquery.yml` in dependency order.
  Broader system documentation lives in `aap-intern-sysdok`.
