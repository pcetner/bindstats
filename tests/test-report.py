import os
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory
from datetime import date

with TemporaryDirectory() as tmp:
    root = Path(tmp) / "bindstats"
    root.mkdir()
    (root/"bindings.tsv").write_text("0\tSUPER + code:10\tSwitch to workspace 1\n")
    (root/f"{date.today()}.tsv").write_text(
        "4\tmouse:273\tOpen menu\n"
        "1\tmouse:274\tClose tab\n")

    def run(*args, columns=80):
        env = dict(os.environ, XDG_STATE_HOME=tmp, COLUMNS=str(columns))
        env.pop("HYPRLAND_INSTANCE_SIGNATURE", None)
        return subprocess.check_output(["./bin/bindstats", *args], text=True, env=env)

    for width in (32, 45, 60, 80, 120):
        report = run("--all", columns=width)
        assert max(map(len, report.splitlines())) <= width
        assert "Super+1" in report and "1 unused" in report
        assert "Right click" in report and "Middle click" in report
        assert "5 activations" in report and "\033" not in report
    assert "Super+1" not in run()
    assert "Super+1" in run("code:10")
    assert "Middle click" in run("middle click", "--days", "1")
    assert "Middle click" not in run("--limit", "1")

    from datetime import timedelta
    (root/f"{date.today()-timedelta(days=8)}.tsv").write_text(
        "7\tSUPER + A\t<img src='file:///not-loaded'>\n")
    assert "5 activations" in run("--days", "7")
    assert "12 activations" in run("--days", "30")
    def reset(answer):
        return subprocess.check_output(["./bin/bindstats", "--reset"], input=answer+"\n",
            env=dict(PATH="/usr/bin", XDG_STATE_HOME=tmp), text=True)
    assert "Cancelled" in reset("no") and "12 activations" in run()
    assert "cleared" in reset("RESET") and "0 activations" in run()
    assert (root/"bindings.tsv").exists()
    (root/"bindings.tsv").write_text("0\tmouse:273\tPin tab\n")
    (root/f"{date.today()}.tsv").write_text(
        "3\tmouse:273\tOpen menu\n"
        "2\tmouse:273\tPin tab\n")
    assert "5 activations" in run() and "2 used" in run()
    assert "Open menu" in run() and "Pin tab" in run()
    assert "Open menu" not in run("--key", "Right click")
    assert "Pin tab" in run("--key", "mouse:273")

    (root/"bindings.tsv").write_text(
        "0\tSUPER + SHIFT + S\tScreenshot\n"
        "0\tSUPER + SHIFT + S\tSecond action\n"
        "0\tSUPER + S\tOther action\n")
    (root/f"{date.today()}.tsv").write_text(
        "2\tSUPER + SHIFT + S\tScreenshot\n"
        "1\tSUPER + S\tRetired action\n")
    exact = run("--key", "shift + Super + s")
    assert "Screenshot" in exact and "Second action" in exact and "Other action" not in exact
    assert "Retired action" not in run("--key", "Super+s")
    assert "No exact match" in run("--key", "Super+x")
    unused = run("--unused", "--days", "30")
    assert "Screenshot" not in unused and "Other action" in unused

    with (root/"bindings.tsv").open("a") as f:
        f.write("-\tSUPER + M\tNative menu\n")
    assert "Native menu" not in run("--unused")
    assert "Not tracked" in run("--key", "Super+M")
    assert "Native menu" in run("--all")
