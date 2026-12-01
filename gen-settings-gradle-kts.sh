#!/bin/sh

projects=$(find . -mindepth 2 -maxdepth 3 -name "build.gradle.kts" -o -name "settings.gradle.kts" -o -name "buildSrc"|cut -d"/" -f 1-2|sort|uniq|cut -c 3-)

cat <<'EOF'
rootProject.name = "aap-workspace"

val availableRepos = listOf<String>(
EOF

for p in $projects; do
  printf '    "%s",\n' "$p"
done

cat <<'EOF'
)

// Omit aap.repos to include all repos; use -Paap.repos=repo1,repo2 for a subset.
// An empty value includes no repos. Omitted repos use published dependencies.
val requestedRepos = providers.gradleProperty("aap.repos").orNull
val selectedRepos = when {
    requestedRepos == null -> availableRepos
    requestedRepos.isBlank() -> emptyList()
    else -> requestedRepos.split(",").map { it.trim() }
}
require(selectedRepos.all { it in availableRepos }) {
    "Unknown aap.repos entries: ${selectedRepos.filterNot { it in availableRepos }}. " +
        "Available repos: ${availableRepos.joinToString()}"
}

for (repo in availableRepos.filter { it in selectedRepos }) {
    if (repo == "aap-kelvin-komponenter") {
        includeBuild(repo) {
            dependencySubstitution {
                file(repo).listFiles().orEmpty()
                    .filter {
                        it.isDirectory && it.name !in setOf("build-logic", "version-catalog") &&
                            it.resolve("build.gradle.kts").isFile
                    }
                    .sortedBy { it.name }
                    .forEach {
                        substitute(module("no.nav.aap.kelvin:${it.name}")).using(project(":${it.name}"))
                    }
            }
        }
    } else {
        includeBuild(repo)
    }
}
EOF
