"""Install, update and remove using a temporary HOME with stubbed desktop commands."""
import os
import subprocess
import tempfile
from pathlib import Path

with tempfile.TemporaryDirectory() as tmp:
    home = Path(tmp)
    main = home / ".config/hypr/hyprland.lua"
    main.parent.mkdir(parents=True)
    original = '-- Custom\nrequire("default.hypr.omarchy")\n'
    main.write_text(original)
    stub = home/"hyprctl"
    stub.write_text('#!/bin/sh\necho "$@" >> "$HOME/commands"\n')
    stub.chmod(0o700)
    env = dict(HOME=tmp, PATH=f"{tmp}:/usr/bin")
    def run(action):
        subprocess.run(["./setup", action], env=env, check=True)
    run("install")
    run("install")
    assert (home/"commands").read_text().splitlines() == ["reload", "configerrors"] * 2
    assert not (home/".config/omarchy").exists()
    assert main.read_text().count("hypr.bindstats") == 1
    cli = home/".local/bin/bindstats"
    assert cli.resolve() == Path("bin/bindstats").resolve()
    run("remove")
    assert main.read_text() == original and not cli.is_symlink()
    assert (home/".local/state/bindstats").is_dir()
