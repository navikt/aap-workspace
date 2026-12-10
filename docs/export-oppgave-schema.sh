#!/usr/bin/env bash
set -Eeuo pipefail

usage() {
    printf 'Bruk: %s <søkekatalog> <utfil.sql>\n\n' "${0##*/}"
    printf 'Finn én Flyway-katalog med V*__*.sql under søkekatalogen, kjør migrasjonene i isolert PostgreSQL 16 og eksporter skjemaet. Krever Docker.\n'
}

fail() {
    printf 'ERROR: %s\n' "$*" >&2
    exit 1
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
    [[ "$#" -eq 1 ]] || { usage >&2; exit 2; }
    usage
    exit 0
fi

[[ "$#" -eq 2 ]] || { usage >&2; exit 2; }
search_dir_arg=$1
output_arg=$2

[[ -d "$search_dir_arg" ]] || fail "Søkekatalog finnes ikke: $search_dir_arg"
search_dir="$(realpath -e -- "$search_dir_arg")"

# Bash globstar matches files both directly in the directory and below it.
# Refuse ambiguous repositories rather than mixing migrations from several databases.
shopt -s globstar nullglob
declare -A found_dirs=()
for migration in "$search_dir"/**/V*__*.sql; do
    [[ -f "$migration" && ! -L "$migration" ]] || continue
    candidate="$(realpath -e -- "$(dirname -- "$migration")")"
    [[ "$candidate" == "$search_dir" || "$candidate" == "$search_dir"/* ]] || fail "Flyway-katalog peker utenfor søkekatalogen: $candidate"
    case "$candidate/" in
        */build/*|*/target/*|*/out/*|*/node_modules/*|*/.gradle/*) continue ;;
    esac
    found_dirs["$candidate"]=1
done

if (( ${#found_dirs[@]} == 0 )); then
    fail "Fant ingen Flyway-katalog med V*__*.sql under $search_dir"
fi
if (( ${#found_dirs[@]} != 1 )); then
    printf 'Fant flere Flyway-kataloger under %s:\n' "$search_dir" >&2
    printf '  %s\n' "${!found_dirs[@]}" >&2
    fail 'Oppgi en smalere søkekatalog, slik at bare én migreringskatalog finnes.'
fi
migrations_dir="${!found_dirs[@]}"

output_name="$(basename -- "$output_arg")"
output_parent_arg="$(dirname -- "$output_arg")"
[[ -n "$output_name" && "$output_name" != "." && "$output_name" != ".." ]] || fail "Invalid output file: $output_arg"
[[ -d "$output_parent_arg" ]] || fail "Output parent directory not found: $output_parent_arg"
output_parent="$(realpath -e -- "$output_parent_arg")"
output_file="$output_parent/$output_name"
[[ ! -d "$output_file" ]] || fail "Output path is a directory: $output_file"
case "$output_file" in
    "$migrations_dir"/*) fail "Output file must not be inside the migration directory." ;;
esac

for dependency in docker realpath mktemp mv rm chmod; do
    command -v "$dependency" >/dev/null 2>&1 || fail "Required command not found: $dependency"
done

readonly container_name="aap-schema-$$"
container_started=0
temp_file=

cleanup() {
    local exit_code=$?
    trap - EXIT INT TERM HUP
    if [[ "$container_started" -eq 1 ]]; then
        docker rm --force "$container_name" >/dev/null 2>&1 || true
    fi
    if [[ -n "$temp_file" ]]; then
        rm -f -- "$temp_file"
    fi
    exit "$exit_code"
}
trap cleanup EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

container_started=1
docker run --rm --detach --name "$container_name" \
    --env POSTGRES_HOST_AUTH_METHOD=trust \
    postgres:16 >/dev/null || fail "Could not start isolated PostgreSQL container '$container_name'."

printf 'Waiting for PostgreSQL to become ready...\n'
ready=0
for ((i = 0; i < 60; i++)); do
    if docker exec "$container_name" pg_isready --host=127.0.0.1 --port=5432 --username=postgres --dbname=postgres >/dev/null 2>&1; then
        ready=1
        break
    fi
    sleep 1
done
[[ "$ready" -eq 1 ]] || fail 'PostgreSQL did not become ready within 60s.'

printf 'Applying migrations from %s...\n' "$migrations_dir"
docker run --rm \
    --network "container:$container_name" \
    --volume "$migrations_dir:/flyway/sql:ro" \
    redgate/flyway:13.11.1 \
    -url=jdbc:postgresql://localhost:5432/postgres \
    -user=postgres \
    -locations=filesystem:/flyway/sql \
    migrate || fail 'Flyway migration failed; the existing output file was left unchanged.'

temp_file="$(mktemp "$output_parent/.${output_name}.XXXXXX")" || fail "Could not create a temporary output file in $output_parent."
printf 'Exporting schema-only dump to %s...\n' "$output_file"
docker exec "$container_name" pg_dump \
    --username=postgres --dbname=postgres \
    --schema-only --no-owner --no-privileges >"$temp_file" \
    || fail 'pg_dump failed; the existing output file was left unchanged.'
chmod 644 -- "$temp_file" || fail "Could not set output permissions on $temp_file."
mv -- "$temp_file" "$output_file" || fail "Could not atomically replace $output_file."
temp_file=
printf 'Schema export complete: %s\n' "$output_file"
