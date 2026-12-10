#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.11"
# dependencies = []
# ///
"""Preview and update AAP contract dependencies.

Run from the workspace with `uv run --script update-contracts.py`, or use
`python3 update-contracts.py` with Python 3.11+. No third-party Python packages
are required. Install Git and GitHub CLI (`gh`), then authenticate with
`gh auth login`. The uv command downloads a compatible Python if needed.

Use `--directory /path/to/workspace` to target another workspace.
`no.nav.aap.kelvin` dependencies are opt-in with `--include-komponenter`,
including major upgrades. Updates to local catalogs require confirmation.
A second, separate confirmation creates
commits, pushes branches and opens one PR per changed app using isolated
worktrees from the remote default branches. This requires push/PR permissions.
Tests are left to CI.
"""

import argparse
from contextlib import contextmanager
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import tomllib
import uuid


CONTRACT_REPOSITORIES = {
    "no.nav.aap.api.intern": "aap-api-intern",
    "no.nav.aap.arenaoppslag": "aap-arenaoppslag",
    "no.nav.aap.behandlingsflyt": "aap-behandlingsflyt",
    "no.nav.aap.brev": "aap-brev",
    "no.nav.aap.dokumentinnhenting": "aap-dokumentinnhenting",
    "no.nav.aap.meldekort": "aap-meldekort-backend",
    "no.nav.aap.oppgave": "aap-oppgave",
    "no.nav.aap.postmottak": "aap-postmottak-backend",
    "no.nav.aap.tilgang": "aap-tilgang",
    "no.nav.aap.utbetal": "aap-utbetal",
}
KOMPONENTER_REPOSITORY = "aap-kelvin-komponenter"


def dependency_repository(library, include_komponenter=False):
    module = (
        library.get("module", f"{library.get('group', '')}:{library.get('name', '')}")
        if isinstance(library, dict)
        else library
    )
    group, _, artifact = module.partition(":")
    artifact = artifact.split(":")[0]
    if include_komponenter and group == "no.nav.aap.kelvin":
        repo = KOMPONENTER_REPOSITORY
    elif not group.startswith("no.nav.aap.") or not (
        artifact == "kontrakt" or artifact.endswith("-kontrakt")
    ):
        return None
    elif group not in CONTRACT_REPOSITORIES:
        raise ValueError(f"Unknown contract producer: {module}")
    else:
        repo = CONTRACT_REPOSITORIES[group]
    if not isinstance(library, dict):
        raise ValueError(f"Use an inline table for dependency: {module}")
    return repo


def numeric_version(version):
    if not isinstance(version, str) or not re.fullmatch(r"\d+\.\d+\.\d+", version):
        raise ValueError(f"Expected a stable numeric version, got {version!r}")
    return tuple(int(part) for part in version.split("."))


def latest_release(repo):
    result = subprocess.run(
        [
            "gh", "release", "view", "--repo", f"navikt/{repo}",
            "--json", "tagName,isDraft,isPrerelease",
        ],
        capture_output=True,
        text=True,
        timeout=60,
        check=False,
    )
    if result.returncode:
        raise RuntimeError(
            f"Cannot fetch navikt/{repo}: "
            f"{result.stderr.strip() or result.stdout.strip() or result.returncode}"
        )
    release = json.loads(result.stdout)
    if (
        not isinstance(release, dict)
        or release.get("isDraft") is not False
        or release.get("isPrerelease") is not False
    ):
        raise ValueError(f"Expected a published stable release for navikt/{repo}")
    tag = release.get("tagName")
    if not isinstance(tag, str):
        raise ValueError(f"Missing release tag for navikt/{repo}")
    version = tag.removeprefix("v")
    numeric_version(version)
    return version


def update_catalog(source, releases, include_komponenter=False):
    catalog = tomllib.loads(source)
    replacements = {}
    for alias, library in catalog.get("libraries", {}).items():
        repo = dependency_repository(library, include_komponenter)
        if repo is None:
            continue
        version = library.get("version")
        if isinstance(version, dict) and set(version) == {"ref"}:
            key = ("versions", version["ref"])
            old = catalog.get("versions", {}).get(version["ref"])
        elif isinstance(version, str):
            key = ("libraries", alias)
            old = version
        else:
            raise ValueError(f"Unsupported dependency version for {alias}: {version!r}")
        if repo not in releases:
            raise ValueError(f"No approved release for {repo}; rerun the preview")
        new = releases[repo]
        if key in replacements and replacements[key][1] != new:
            raise ValueError(f"Conflicting releases for shared version {key[1]}")
        if numeric_version(old) > numeric_version(new):
            raise ValueError(f"Refusing to downgrade {alias}: {old} -> {new}")
        replacements[key] = (old, new)

    pending = {key: pair for key, pair in replacements.items() if pair[0] != pair[1]}
    changes = []
    lines = []
    section = None
    for line in source.splitlines(keepends=True):
        header = re.match(r"^\s*\[([^\]]+)\]", line)
        if header:
            section = header[1]
        assignment = re.match(r"""^\s*(?:"([^"]+)"|'([^']+)'|([\w-]+))\s*=\s*""", line)
        if assignment:
            name = next(group for group in assignment.groups() if group is not None)
            key = (section, name)
            if key in pending:
                old, new = pending.pop(key)
                pattern = (
                    r"""(["'])(?P<value>[^"']*)\1"""
                    if section == "versions"
                    else r"""(?<![\w.-])version\s*=\s*(["'])(?P<value>[^"']*)\1"""
                )
                match = re.search(pattern, line[assignment.end():])
                if match is None or match["value"] != old:
                    raise ValueError(f"Unsupported formatting for [{section}].{name}")
                start = assignment.end() + match.start("value")
                end = assignment.end() + match.end("value")
                line = line[:start] + new + line[end:]
                changes.append(f"[{section}].{name}: {old} -> {new}")
        lines.append(line)
    if pending:
        raise ValueError(f"Cannot locate version declarations: {list(pending)}")
    updated = "".join(lines)
    tomllib.loads(updated)
    return updated, changes


def plan_updates(root, releases=None, include_komponenter=False):
    print("Scanning backend version catalogs...", flush=True)
    paths = sorted(root.glob("aap-*/gradle/libs*.toml"))
    if not paths:
        raise ValueError(f"No backend version catalogs found in {root}")
    print(f"Found {len(paths)} catalog(s).", flush=True)
    sources = {path: path.read_bytes().decode("utf-8") for path in paths}
    if releases is None:
        repos = {
            repo
            for source in sources.values()
            for library in tomllib.loads(source).get("libraries", {}).values()
            if (repo := dependency_repository(library, include_komponenter)) is not None
        }
        print(f"Fetching latest stable releases for {len(repos)} dependency producer(s)...", flush=True)
        releases = {}
        for index, repo in enumerate(sorted(repos), start=1):
            print(f"  [{index}/{len(repos)}] Fetching navikt/{repo}...", flush=True)
            releases[repo] = latest_release(repo)
            print(f"  navikt/{repo}: {releases[repo]}", flush=True)
    else:
        print("Using previously approved release versions.", flush=True)
    plans = []
    for index, (path, source) in enumerate(sources.items(), start=1):
        print(f"[{index}/{len(paths)}] Checking {path.relative_to(root)}...", flush=True)
        try:
            updated, changes = update_catalog(source, releases, include_komponenter)
        except ValueError as error:
            raise ValueError(f"{path.relative_to(root)}: {error}") from error
        if changes:
            plans.append((path, source, updated, changes))
            for change in changes:
                print(f"  {change}", flush=True)
        else:
            print("  No updates needed.", flush=True)
    return plans, releases


def write_updates(plans):
    for path, source, _, _ in plans:
        if path.read_bytes().decode("utf-8") != source:
            raise RuntimeError(f"Catalog changed while fetching releases: {path}")
    for index, (path, _, updated, _) in enumerate(plans, start=1):
        print(f"[{index}/{len(plans)}] Writing {path}...", flush=True)
        path.write_bytes(updated.encode("utf-8"))


def confirm(question):
    while True:
        try:
            answer = input(f"{question} [y/N] ").strip().lower()
        except EOFError as error:
            raise RuntimeError("No confirmation received; run this script interactively") from error
        if answer in {"yes", "y"}:
            return True
        if answer in {"no", "n", ""}:
            return False
        print("Please answer yes or no.")


def run_command(*args):
    result = subprocess.run(
        list(args), capture_output=True, text=True, timeout=120, check=False
    )
    if result.returncode:
        raise RuntimeError(
            f"Command failed: {' '.join(args)}\n"
            f"{result.stderr.strip() or result.stdout.strip() or result.returncode}"
        )
    return result.stdout.strip()


@contextmanager
def pull_request_worktrees(root, repos):
    print(f"Preparing isolated worktrees for {len(repos)} app(s)...", flush=True)
    temporary = Path(tempfile.mkdtemp(prefix=".contract-pr-", dir=root))
    worktrees = []
    try:
        bases = {}
        for index, repo in enumerate(repos, start=1):
            print(f"[{index}/{len(repos)}] {repo.name}: checking repository...", flush=True)
            git = ("git", "-C", str(repo))
            if Path(run_command(*git, "rev-parse", "--show-toplevel")).resolve() != repo:
                raise ValueError(f"Not an independent Git repository: {repo}")
            origin = run_command(*git, "remote", "get-url", "origin")
            expected = (
                rf"(?:git@github\.com:|https://github\.com/|ssh://git@github\.com/)"
                rf"navikt/{re.escape(repo.name)}(?:\.git)?"
            )
            if not re.fullmatch(expected, origin):
                raise ValueError(f"Unexpected origin for {repo.name}; expected navikt/{repo.name}")
            print(f"  {repo.name}: reading default branch...", flush=True)
            metadata = json.loads(run_command(
                "gh", "repo", "view", f"navikt/{repo.name}", "--json", "defaultBranchRef"
            ))
            base = (metadata.get("defaultBranchRef") or {}).get("name")
            if not isinstance(base, str) or not base:
                raise ValueError(f"No default branch for navikt/{repo.name}")
            print(f"  {repo.name}: fetching origin/{base}...", flush=True)
            run_command(*git, "fetch", "--no-tags", "origin", f"refs/heads/{base}")
            commit = run_command(*git, "rev-parse", "--verify", "FETCH_HEAD^{commit}")
            worktree = temporary / repo.name
            print(f"  {repo.name}: creating isolated worktree...", flush=True)
            run_command(*git, "worktree", "add", "--detach", str(worktree), commit)
            worktrees.append((repo, worktree))
            bases[repo.name] = base
        yield temporary, bases
    finally:
        failed = sys.exc_info()[0] is not None
        errors = []
        for repo, worktree in reversed(worktrees):
            try:
                print(f"  {repo.name}: removing temporary worktree...", flush=True)
                run_command(
                    "git", "-C", str(repo), "worktree", "remove", "--force", str(worktree)
                )
            except (OSError, RuntimeError, subprocess.SubprocessError) as error:
                errors.append(str(error))
        try:
            temporary.rmdir()
        except OSError as error:
            errors.append(str(error))
        if errors:
            message = f"Cleanup incomplete under {temporary}:\n" + "\n".join(errors)
            if failed:
                print(message, file=sys.stderr)
            else:
                raise RuntimeError(message)
        else:
            print("Temporary worktrees cleaned up.", flush=True)


def create_pull_requests(root, repos, releases, include_komponenter=False):
    with pull_request_worktrees(root, repos) as (temporary, bases):
        plans, _ = plan_updates(temporary, releases, include_komponenter)
        grouped = {}
        for plan in plans:
            name = plan[0].relative_to(temporary).parts[0]
            grouped.setdefault(name, []).append(plan)
        print(f"Creating PRs for {len(grouped)} changed app(s)...", flush=True)
        for index, (name, updates) in enumerate(grouped.items(), start=1):
            worktree = temporary / name
            git = ("git", "-C", str(worktree))
            branch = f"chore/update-contracts-{uuid.uuid4().hex[:12]}"
            print(f"[{index}/{len(grouped)}] {name}: creating branch {branch}...", flush=True)
            run_command(*git, "switch", "-c", branch)
            write_updates(updates)
            paths = [str(path.relative_to(worktree)) for path, _, _, _ in updates]
            run_command(*git, "add", "--", *paths)
            title = (
                "AAP-BAU Oppdater kontraktavhengigheter og Kelvin-komponenter"
                if include_komponenter else "AAP-BAU Oppdater kontraktavhengigheter"
            )
            print(f"  {name}: committing catalog updates...", flush=True)
            run_command(
                *git, "commit", "-m", title,
                "-m", "Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>",
            )
            print(f"  {name}: pushing {branch}...", flush=True)
            run_command(*git, "push", "origin", f"HEAD:refs/heads/{branch}")
            changes = [
                f"- `{path.relative_to(worktree)}`: {change}"
                for path, _, _, details in updates
                for change in details
            ]
            body = (
                f"{title.removeprefix('AAP-BAU ')} til nyeste stabile GitHub-releaser.\n\n"
                + "\n".join(changes)
                + "\n\nValidering: CI. Ingen lokale tester er startet."
            )
            print(f"  {name}: opening PR...", flush=True)
            url = run_command(
                "gh", "pr", "create", "--repo", f"navikt/{name}",
                "--base", bases[name], "--head", branch, "--title", title, "--body", body,
            )
            print(url, flush=True)
        print(f"Created {len(grouped)} pull request(s).", flush=True)


def main(argv=None):
    parser = argparse.ArgumentParser(
        description=(
            "Preview AAP contract updates, confirm changes, then optionally create PRs. "
            "Requires Python 3.11+ and authenticated gh. "
            "Shared version references also update consumers such as the tilgang plugin."
        )
    )
    parser.add_argument(
        "--directory", type=Path, default=Path(__file__).resolve().parent,
        help="Workspace directory (default: this script's directory)",
    )
    parser.add_argument(
        "--include-komponenter", action="store_true",
        help=(
            "Also update no.nav.aap.kelvin dependencies to the latest stable "
            "aap-kelvin-komponenter release (including major upgrades)"
        ),
    )
    args = parser.parse_args(argv)
    try:
        root = args.directory.resolve(strict=True)
        plans, releases = plan_updates(root, include_komponenter=args.include_komponenter)
        if not plans:
            print("All selected dependencies are up to date.")
            return 0
        print(f"\nPreview: {len(plans)} catalog(s) would change.")
        if not confirm("Apply these updates to the local catalogs?"):
            print("No files written.")
            return 0
        write_updates(plans)
        print(f"Updated {len(plans)} catalog(s).")
        if confirm(
            "Create one PR per changed app using isolated worktrees from the remote "
            "default branches? This commits and pushes catalog updates; CI runs the tests."
        ):
            repos = sorted({path.parent.parent for path, _, _, _ in plans})
            create_pull_requests(root, repos, releases, args.include_komponenter)
        return 0
    except (OSError, ValueError, RuntimeError, subprocess.SubprocessError) as error:
        print(f"Error: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
