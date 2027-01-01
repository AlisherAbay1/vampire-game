"""Гоняет проверки собранного пакета в несколько потоков.

    python3 tools/run_checks.py build/checks.pck --engine godot --release build/vampire-game.exe

Каждый набор идёт своим процессом и со своей папкой пользователя: сохранения соседей не мешают,
а при падении сразу видно, какой набор виноват. Наборы из RELEASE_SUITES ещё раз проходят
на движке без отладки, то есть на самом exe. Упавшее не перезапускается, код выхода 0 значит,
что прошло всё.
"""

import argparse
import os
import re
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

RUNNER = Path(__file__).resolve().parent.parent / "tests" / "test_runner.gd"
SCENE = "res://tests/test_runner.tscn"
RELEASE_SUITES = ["ability", "fusion", "manner", "forge", "trophy"]
## Самые долгие начинают первыми, иначе в конце все ждали бы одного.
LONGEST = ["rehearsal", "absorption", "boss", "session", "ability", "trophy", "fusion", "hell_boss"]
TROUBLE = re.compile(r"SCRIPT ERROR|Parse Error|Failed to load|ОШИБКА")
TOTAL = re.compile(r"ИТОГ: пройдено (\d+), провалено (\d+)")
TIMEOUT = 400


def suites():
    return re.findall(r"suites/(\w+)_suite\.gd", RUNNER.read_text(encoding="utf-8"))


def run(engine, pack, suite):
    """Возвращает вывод набора, число пройденных проверок, причину провала и секунды."""
    started = time.monotonic()
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as home:
        log = Path(home) / "checks.log"
        # Вывод exe на Windows виден только через файл, поэтому читаем файл у всех.
        command = [engine, "--headless", "--fixed-fps", "60", "--log-file", log.as_posix()]
        command += ["--main-pack", pack, SCENE, "--", f"--suite={suite}"]
        try:
            code = subprocess.run(
                command,
                env={**os.environ, "APPDATA": home, "XDG_DATA_HOME": home},
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
                timeout=TIMEOUT,
            ).returncode
        except subprocess.TimeoutExpired:
            code = f"не уложился в {TIMEOUT} с"
        text = log.read_text(encoding="utf-8", errors="replace") if log.exists() else ""
    total = TOTAL.search(text)
    passed = int(total.group(1)) if total else 0
    if code != 0:
        trouble = f"код выхода {code}"
    elif passed == 0:
        trouble = "нет итога"
    else:
        found = TROUBLE.search(text)
        trouble = found.group() if found else ""
    return text, passed, trouble, time.monotonic() - started


def main():
    # Вывод Windows по умолчанию не в UTF-8.
    sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser()
    parser.add_argument("pack", type=Path)
    parser.add_argument("--engine", required=True)
    parser.add_argument("--release")
    parser.add_argument("--jobs", type=int, default=os.cpu_count())
    options = parser.parse_args()

    pack = options.pack.resolve().as_posix()
    queue = [("", options.engine, suite) for suite in suites()]
    if options.release:
        release = Path(options.release).resolve().as_posix()
        queue += [(" на exe", release, suite) for suite in RELEASE_SUITES]
    queue.sort(key=lambda job: LONGEST.index(job[2]) if job[2] in LONGEST else len(LONGEST))

    checks = 0
    failed = []
    with ThreadPoolExecutor(options.jobs) as pool:
        jobs = {pool.submit(run, engine, pack, suite): suite + mark for mark, engine, suite in queue}
        for job in as_completed(jobs):
            text, passed, trouble, seconds = job.result()
            checks += passed
            verdict = f"ПРОВАЛ, {trouble}" if trouble else f"{passed} проверок"
            print(f"== {jobs[job]}: {verdict}, {seconds:.0f} с", flush=True)
            if trouble:
                failed.append(jobs[job])
                print(text, flush=True)
    print(f"ИТОГ: наборов {len(queue)}, проверок {checks}, провалены: {', '.join(failed) or 'нет'}")
    return 1 if failed or not queue else 0


if __name__ == "__main__":
    sys.exit(main())
