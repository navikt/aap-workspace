#!/usr/bin/env python3

import argparse
import json
import os
import re
import subprocess
import sys
import time
from collections import Counter, defaultdict
from datetime import datetime
from pathlib import Path


LOG_SCOPE = '{service_namespace="aap",k8s_cluster_name="prod"}'
METRIC_SCOPE = '{namespace="aap",k8s_cluster_name="prod"}'
KUBE_FAILED = 'kube_job_failed{namespace="aap",k8s_cluster_name="prod",condition="true"}'
LOG_LIMIT = 1000
NS_PER_SECOND = 10**9
BOLD = "1"
RED = "91"
YELLOW = "93"
GREEN = "92"
EXCEPTION = re.compile(r"\b((?:[\w$]+\.)+[\w$]*(?:Exception|Error))\b")
PATTERNS = [
    ("DNS", re.compile(r"ENOTFOUND|EAI_AGAIN|UnresolvedAddress|UnknownHost|getaddrinfo", re.I)),
    ("tidsavbrudd", re.compile(r"timed?\s*out|time[ -]?out|ETIMEDOUT", re.I)),
    ("HTTP 5xx", re.compile(r"\b(?:status(?: code)?|http)[^\w]{1,5}5\d\d\b", re.I)),
    ("HTTP 4xx", re.compile(r"\b(?:status(?: code)?|http)[^\w]{1,5}4\d\d\b", re.I)),
    ("tilkoblingsfeil", re.compile(r"ECONN\w+|connection|socket hang up", re.I)),
    ("fetch-feil", re.compile(r"fetch failed|failed to fetch", re.I)),
]


def styled(text, style, *, stream=None):
    if stream is None:
        stream = sys.stdout
    if stream.isatty() and not os.environ.get("NO_COLOR") and os.environ.get("TERM") != "dumb":
        return f"\033[{style}m{text}\033[0m"
    return text


def error_count(count, format_spec="d"):
    return styled(format(count, format_spec), RED if count > 0 else GREEN)


def query(backend, expression, start, end, *, org="tenant", limit=None):
    skills_dir = Path(os.environ.get("NAV_PILOT_SKILLS_DIR") or Path.home() / ".copilot/skills")
    wrapper = skills_dir / "observability-debugging/obs-query.sh"
    if wrapper.is_file():
        command = ["bash", str(wrapper), backend, expression, "--range", str(start), str(end)]
        if backend == "mimir":
            command.append("60")
        command += ["--org", org]
        if limit is not None:
            command += ["--limit", str(limit)]
    else:
        path = "loki/api/v1/query_range" if backend == "loki" else "prometheus/api/v1/query_range"
        command = [
            "curl", "--silent", "--show-error", "--fail", "--get",
            "--connect-timeout", "5", "--max-time", "120",
            "-H", f"X-Scope-OrgID: {org}",
            "-H", "User-Agent: aap-workspace/aap-prod-errors",
            f"https://{backend}.nav.cloud.nais.io/{path}",
        ]
        params = {"query": expression, "start": start, "end": end}
        if backend == "mimir":
            params["step"] = 60
        if limit is not None:
            params["limit"] = limit
        for key, value in params.items():
            command += ["--data-urlencode", f"{key}={value}"]
    response = json.loads(subprocess.check_output(command))
    if response["status"] != "success":
        raise ValueError(f"{backend} returnerte ikke en vellykket API-respons")
    for warning in response.get("warnings", []):
        prefix = styled(f"Advarsel fra {backend}:", YELLOW, stream=sys.stderr)
        print(f"{prefix} {warning}", file=sys.stderr)
    return response["data"]["result"]


def logs(expression, start, end):
    streams = query("loki", expression, start, end, limit=LOG_LIMIT)
    if sum(len(stream["values"]) for stream in streams) >= LOG_LIMIT:
        if end - start <= 1:
            raise ValueError("Loki traff linjegrensen for ett nanosekund; tellingen er ufullstendig")
        middle = (start + end) // 2
        yield from logs(expression, start, middle)
        yield from logs(expression, middle, end)
        return
    for stream in streams:
        labels = stream["stream"]
        app = labels.get("service_name") or labels.get("app_name") or "ukjent app"
        for _, line, *_ in stream["values"]:
            try:
                data = json.loads(line)
            except json.JSONDecodeError:
                data = None
            yield app, data if isinstance(data, dict) else {"message": line}


def error_pattern(data):
    stack = str(data.get("stack_trace") or "")
    message = str(data.get("message") or data.get("msg") or "")
    match = EXCEPTION.search(stack) or EXCEPTION.search(message)
    if match:
        return match[1]
    for name, pattern in PATTERNS:
        if pattern.search(message):
            return name
    return "øvrige"


def report_logs(start, end):
    start, end = start * NS_PER_SECOND, end * NS_PER_SECOND
    failures = defaultdict(Counter)
    for app, data in logs(f'{LOG_SCOPE} | detected_level=~"(?i)error|fatal"', start, end):
        failures[app][error_pattern(data)] += 1
    totals = {app: sum(patterns.values()) for app, patterns in failures.items()}
    heading = styled("ERROR/FATAL i Loki:", BOLD)
    print(f"\n{heading} {error_count(sum(totals.values()))} logglinjer")
    for app, total in sorted(totals.items(), key=lambda row: (-row[1], row[0])):
        breakdown = ", ".join(
            f"{pattern}: {count}" for pattern, count in failures[app].most_common()
        )
        print(f"  {app}: {error_count(total)} ({breakdown})")

    attempts = Counter()
    job_ids = defaultdict(set)
    for app, data in logs(f'{LOG_SCOPE} |= "Feil under prosessering av jobb"', start, end):
        key = app, data.get("jobbType") or "ukjent jobbtype"
        attempts[key] += 1
        job_id = data.get("jobbid")
        if job_id is not None:
            job_ids[key].add(str(job_id))
    heading = styled("Motor – feil under prosessering:", BOLD)
    print(f"\n{heading} {error_count(sum(attempts.values()))} logglinjer (alle nivåer)")
    for key, count in attempts.most_common():
        app, job_type = key
        print(
            f"  {app} / {job_type}: {error_count(count)} linjer, "
            f"{len(job_ids[key])} unike jobb-ID-er i loggene"
        )


def metrics(expression, at, org="tenant"):
    return [
        (row["metric"], float(row["values"][0][1]))
        for row in query("mimir", expression, at, at, org=org)
    ]


def report_metrics(start, end):
    seconds = end - start
    attempts = metrics(
        f"sum by (app,type) (increase(motor_jobb_feilet_total{METRIC_SCOPE}[{seconds}s]))", end
    )
    increases = [(labels, count) for labels, count in attempts if count > 0]
    print("\n" + styled("Motor – økning i feilteller (Mimir, estimert):", BOLD))
    for labels, count in sorted(increases, key=lambda row: -row[1]):
        job_type = labels.get("type", "ukjent jobbtype")
        print(f"  {labels['app']} / {job_type}: {error_count(count, '.1f')}")
    if not increases:
        status = styled("Ingen registrert økning", GREEN) if attempts else "Ingen måleserier for perioden"
        print(f"  {status}")

    # Replikaene rapporterer samme kø, så gauge skal ikke summeres på tvers av dem.
    queues = metrics(f"max by (app) (motor_antall_jobber_feilet{METRIC_SCOPE})", end)
    heading = styled("Motor – fortsatt FEILET ved slutten:", BOLD)
    if not queues:
        print(f"\n{heading} ingen måleserier")
    else:
        total = sum(count for _, count in queues)
        print(f"\n{heading} {error_count(total, '.0f')} jobber")
        for labels, count in sorted(queues, key=lambda row: -row[1]):
            if count > 0:
                print(f"  {labels['app']}: {error_count(count, '.0f')}")

    before = metrics(f"max by (job_name) ({KUBE_FAILED}) > 0", start, "nais")
    during = metrics(f"max by (job_name) (max_over_time({KUBE_FAILED}[{seconds}s])) > 0", end, "nais")
    already_failed = {labels["job_name"] for labels, _ in before}
    print("\n" + styled("Kubernetes Jobs – observert med Failed=True i perioden (Mimir):", BOLD))
    if not during:
        print("  " + styled("Ingen observert", GREEN))
    for labels, _ in sorted(during, key=lambda row: row[0]["job_name"]):
        name = labels["job_name"]
        if name in already_failed:
            status = styled("allerede feilet ved start", YELLOW)
        else:
            status = styled("ikke observert som feilet ved start", RED)
        print(f"  {name}: {status}")


def main():
    parser = argparse.ArgumentParser(
        description="Oppsummer feil i prod/aap. Krever naisdevice-tilgang til Loki og Mimir."
    )
    parser.add_argument(
        "--hours", type=int, default=4, choices=range(1, 25), metavar="1–24",
        help="antall timer å se tilbake (standard: 4)",
    )
    args = parser.parse_args()
    end = int(time.time())
    start = end - args.hours * 3600
    period = " → ".join(
        datetime.fromtimestamp(t).astimezone().isoformat(timespec="seconds") for t in (start, end)
    )
    print(styled("prod/aap:", BOLD), period, flush=True)
    exit_code = 0
    for report in (report_logs, report_metrics):
        try:
            report(start, end)
        except subprocess.CalledProcessError as error:
            detail = f"spørring avsluttet med kode {error.returncode}"
        except (OSError, ValueError, KeyError) as error:
            detail = str(error)
        else:
            continue
        prefix = styled(f"Ufullstendig rapport ({report.__name__}):", RED, stream=sys.stderr)
        print(f"{prefix} {detail}", file=sys.stderr)
        exit_code = 1
    return exit_code


if __name__ == "__main__":
    sys.exit(main())
