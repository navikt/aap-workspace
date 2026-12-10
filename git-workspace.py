#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = ["textual>=1,<2"]
# ///
"""Git status and safe branch switching for immediate child repositories."""

import argparse
import asyncio
import subprocess
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass
from pathlib import Path


@dataclass(frozen=True)
class Result:
    repo: Path
    output: str
    returncode: int


def git(repo: Path, *args: str) -> Result:
    process = subprocess.run(
        ["git", "--no-pager", "-C", str(repo), *args],
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        errors="replace",
        check=False,
    )
    return Result(repo, process.stdout.rstrip(), process.returncode)


def discover(root: Path) -> list[Path]:
    return sorted(
        (
            child
            for child in root.iterdir()
            if child.is_dir() and (child / ".git").exists()
        ),
        key=lambda repo: repo.name,
    )


def statuses(repos: list[Path]) -> list[Result]:
    with ThreadPoolExecutor(max_workers=8) as pool:
        return list(pool.map(lambda repo: git(repo, "status", "--short", "--branch"), repos))


def switch(repos: list[Path], branch: str) -> list[Result]:
    if not branch or branch.startswith("-"):
        raise ValueError("Enter a branch name that does not start with '-'.")
    return [git(repo, "switch", branch) for repo in repos]


def print_results(results: list[Result]) -> int:
    for result in results:
        label = "FAILED" if result.returncode else "OK"
        print(f"\n{result.repo.name} [{label}]\n{result.output}", flush=True)
    return int(any(result.returncode for result in results))


def run_tui(repos: list[Path]) -> None:
    from rich.text import Text
    from textual import on
    from textual.app import App, ComposeResult
    from textual.binding import Binding
    from textual.containers import Horizontal, Vertical
    from textual.message import Message
    from textual.screen import ModalScreen
    from textual.widgets import Button, DataTable, Footer, Header, Input, RichLog, Static

    class RepositoryTable(DataTable):
        BINDINGS = [
            Binding("up", "cursor_up", "Navigate", key_display="Up/Down"),
            Binding("down", "cursor_down", "Navigate", show=False),
            Binding("space", "toggle_selection", "Select / deselect", priority=True),
        ]

        class SelectionToggled(Message):
            def __init__(self, row: int) -> None:
                super().__init__()
                self.row = row

        def action_toggle_selection(self) -> None:
            self.post_message(self.SelectionToggled(self.cursor_row))

    class SwitchDialog(ModalScreen[str | None]):
        BINDINGS = [("escape", "cancel", "Cancel")]
        DEFAULT_CSS = """
        SwitchDialog { align: center middle; }
        SwitchDialog > Vertical {
            width: 72; height: auto; max-height: 90%;
            border: thick #C30000; padding: 1 2; background: #F6F7F9;
            color: #23262A;
        }
        SwitchDialog Static { margin-bottom: 1; }
        SwitchDialog Horizontal { height: auto; margin-top: 1; }
        SwitchDialog Button { margin-right: 2; }
        """

        def __init__(self, selected: list[Path]) -> None:
            super().__init__()
            self.selected = selected

        def compose(self) -> ComposeResult:
            with Vertical():
                yield Static(
                    f"Switch branch in {len(self.selected)} repositories:\n"
                    + ", ".join(repo.name for repo in self.selected),
                    markup=False,
                )
                yield Static(
                    "No force, stash, or reset.\n"
                    "Remote branches may create local tracking branches."
                )
                yield Input(placeholder="Existing local or remote branch", id="branch")
                yield Static("", id="error", markup=False)
                with Horizontal():
                    yield Button("Switch", id="switch", variant="error")
                    yield Button("Cancel", id="cancel")

        def on_mount(self) -> None:
            self.query_one(Input).focus()

        @on(Button.Pressed, "#cancel")
        def cancel(self) -> None:
            self.dismiss(None)

        def action_cancel(self) -> None:
            self.dismiss(None)

        @on(Button.Pressed, "#switch")
        @on(Input.Submitted)
        def submit(self) -> None:
            branch = self.query_one(Input).value.strip()
            if not branch or branch.startswith("-"):
                self.query_one("#error", Static).update("Enter a valid branch name.")
                return
            self.dismiss(branch)

    class Workspace(App):
        TITLE = "Git workspace"
        CSS = """
        Screen { background: #F6F7F9; color: #23262A; }
        Header, Footer { background: #C30000; color: white; }
        #body { height: 1fr; }
        #repositories { width: 3fr; border: round #5B6169; }
        #details { width: 2fr; }
        DataTable { height: 1fr; }
        DataTable > .datatable--cursor { background: #C30000; color: white; }
        #selection { height: 2; padding: 0 1; }
        #preview { height: 1fr; border: round #5B6169; padding: 0 1; overflow-y: auto; }
        RichLog { height: 1fr; border: round #5B6169; padding: 0 1; }
        #actions { height: auto; padding: 0 1; }
        #actions Button { margin-right: 1; min-width: 12; }
        """
        BINDINGS = [
            ("a", "toggle_all", "All / none"),
            ("s", "status", "Status"),
            ("r", "refresh", "Refresh"),
            ("b", "switch", "Switch branch"),
            ("q", "quit", "Quit"),
        ]

        def __init__(self) -> None:
            super().__init__()
            self.selected: set[Path] = set()
            self.snapshots: list[Result] = []
            self.busy = False

        def compose(self) -> ComposeResult:
            yield Header()
            with Horizontal(id="body"):
                with Vertical(id="repositories"):
                    yield RepositoryTable(cursor_type="row")
                    yield Static("", id="selection")
                with Vertical(id="details"):
                    yield Static("", id="preview", markup=False)
                    yield RichLog(markup=False, highlight=False, wrap=True)
            with Horizontal(id="actions"):
                yield Button("Status", id="status")
                yield Button("Switch branch", id="switch-branch", variant="error")
                yield Button("All / none", id="select-all")
                yield Button("Refresh", id="refresh")
            yield Footer()

        async def on_mount(self) -> None:
            self.query_one("#repositories").border_title = "Repositories"
            self.query_one("#preview").border_title = "Highlighted repository"
            self.query_one(RichLog).border_title = "Operation output"
            self.query_one(DataTable).add_columns("Selected", "Repository", "Branch", "Changes")
            await self.action_refresh()
            self.query_one(DataTable).focus()

        def redraw(self) -> None:
            table = self.query_one(DataTable)
            cursor = table.cursor_row
            table.clear()
            for result in self.snapshots:
                lines = result.output.splitlines()
                if result.returncode:
                    branch, changes = "ERROR", result.output
                else:
                    branch = lines[0].removeprefix("## ") if lines else ""
                    changes = f"{len(lines) - 1} changed/untracked" if len(lines) > 1 else "clean"
                table.add_row(
                    Text("[x]" if result.repo in self.selected else "[ ]", style="bold #C30000"),
                    Text(
                        result.repo.name,
                        style="bold #C30000" if result.repo in self.selected else "",
                    ),
                    Text(branch),
                    Text(changes),
                )
            if self.snapshots:
                table.move_cursor(row=min(cursor, len(self.snapshots) - 1))
            self.query_one("#selection", Static).update(
                f"{len(self.selected)}/{len(repos)} selected"
                + (" | Running Git..." if self.busy else " | Up/Down: move | Space: toggle")
            )
            self.update_preview()

        def update_preview(self) -> None:
            row = self.query_one(DataTable).cursor_row
            if row < len(self.snapshots):
                result = self.snapshots[row]
                self.query_one("#preview", Static).update(
                    f"{result.repo.name}\n\n{result.output}"
                )

        @on(DataTable.RowHighlighted)
        def highlighted(self) -> None:
            self.update_preview()

        @on(RepositoryTable.SelectionToggled)
        def toggle_selection(self, event: RepositoryTable.SelectionToggled) -> None:
            if self.busy or event.row >= len(self.snapshots):
                return
            repo = self.snapshots[event.row].repo
            if repo in self.selected:
                self.selected.remove(repo)
            else:
                self.selected.add(repo)
            self.redraw()

        @on(Button.Pressed, "#select-all")
        def action_toggle_all(self) -> None:
            if not self.busy:
                self.selected = set() if len(self.selected) == len(repos) else set(repos)
                self.redraw()
                self.query_one(DataTable).focus()

        @on(Button.Pressed, "#refresh")
        async def action_refresh(self) -> None:
            if self.busy:
                return
            self.busy = True
            try:
                self.redraw()
                self.snapshots = await asyncio.to_thread(statuses, repos)
            finally:
                self.busy = False
                self.redraw()

        def targets(self) -> list[Path]:
            return [repo for repo in repos if repo in self.selected]

        def log_results(self, results: list[Result]) -> None:
            log = self.query_one(RichLog)
            for result in results:
                label = "FAILED" if result.returncode else "OK"
                log.write(f"{result.repo.name} [{label}]\n{result.output}\n")
            failures = sum(bool(result.returncode) for result in results)
            if failures:
                self.notify(f"{failures} repositories failed; see output below.", severity="error")

        @on(Button.Pressed, "#status")
        async def action_status(self) -> None:
            if self.busy:
                return
            targets = self.targets() or repos
            self.busy = True
            try:
                self.redraw()
                self.log_results(await asyncio.to_thread(statuses, targets))
            finally:
                self.busy = False
                self.redraw()

        @on(Button.Pressed, "#switch-branch")
        def action_switch(self) -> None:
            if self.busy:
                return
            targets = self.targets()
            if not targets:
                self.notify("Select repositories first (Space or a).", severity="warning")
                return

            def confirmed(branch: str | None) -> None:
                if branch is not None:
                    self.run_worker(self.perform_switch(targets, branch), exclusive=True)

            self.push_screen(SwitchDialog(targets), confirmed)

        async def perform_switch(self, targets: list[Path], branch: str) -> None:
            self.busy = True
            try:
                self.redraw()
                self.log_results(await asyncio.to_thread(switch, targets, branch))
                self.snapshots = await asyncio.to_thread(statuses, repos)
            finally:
                self.busy = False
                self.redraw()

    Workspace().run()


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--directory", type=Path, default=Path.cwd(), help="Workspace (default: cwd)")
    commands = parser.add_subparsers(dest="command")
    for name in ("status", "switch"):
        command = commands.add_parser(name)
        if name == "switch":
            command.add_argument("branch", help="Existing local or remote branch")
        selection = command.add_mutually_exclusive_group(required=name == "switch")
        selection.add_argument("--all", action="store_true", help="All child repositories")
        selection.add_argument("--repo", action="append", default=[], help="Repository name; repeatable")
    args = parser.parse_args(argv)
    try:
        repos = discover(args.directory.resolve())
    except OSError as error:
        parser.error(str(error))
    if not repos:
        parser.error(f"No child Git repositories in {args.directory}.")
    if args.command is None:
        run_tui(repos)
        return 0
    requested = set(args.repo)
    unknown = requested - {repo.name for repo in repos}
    if unknown:
        parser.error("Unknown repositories: " + ", ".join(sorted(unknown)))
    targets = [repo for repo in repos if not requested or repo.name in requested]
    if args.command == "status":
        return print_results(statuses(targets))
    try:
        return print_results(switch(targets, args.branch))
    except ValueError as error:
        parser.error(str(error))


if __name__ == "__main__":
    raise SystemExit(main())
