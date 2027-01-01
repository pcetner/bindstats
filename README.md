# BindStats

An extremely small (14.3 KiB of runtime code) and performant (0.2 ms median save time in testing) terminal utility to track shortcut usage on Omarchy.

![Terminal report ranking four shortcuts by number of uses](report.png)<br>
*The output of `bindstats`*

BindStats increments a counter in memory when Hyprland triggers a configured shortcut. It saves updated counts every five minutes and never captures keystrokes directly.

## Install

On Omarchy with Lua-based Hyprland and Python 3, ask your agent to install [pcetner/bindstats](https://github.com/pcetner/bindstats) or run these commands in a terminal.

```sh
git clone https://github.com/pcetner/bindstats.git
cd bindstats && ./setup install
bindstats
```
