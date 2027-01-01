# BindStats

A lightweight terminal utility to track shortcut usage on Omarchy. In tests with 261 shortcuts, BindStats used about 93 KiB of extra Lua memory and added a median of under 5 µs per shortcut.

![Terminal report ranking four shortcuts by number of uses](report.png)<br>
*The output of `bindstats`*

BindStats increments a counter in memory when Hyprland triggers a configured shortcut. It runs inside Hyprland and never captures keystrokes directly. When you add or reassign a shortcut in your Hyprland config, BindStats tracks it automatically after the next reload.

## Install

On Omarchy with Lua-based Hyprland and Python 3, ask your agent to install [pcetner/bindstats](https://github.com/pcetner/bindstats) or run these commands in a terminal.

```sh
git clone https://github.com/pcetner/bindstats.git
cd bindstats && ./setup install
bindstats
```
