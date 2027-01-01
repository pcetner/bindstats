# BindStats

Find unused shortcuts on Omarchy with Lua-based Hyprland and Python 3. Counts stay local. BindStats never records typed text or clipboard contents.

![BindStats showing the most used shortcuts](report.png)

```sh
git clone https://github.com/pcetner/bindstats.git
cd bindstats && ./setup install
bindstats
```

Try `bindstats --unused --days 30`, `bindstats --key Super+Shift+S` or `bindstats --help`.

Keep the checkout in place. From there, run `git pull && ./setup install` to update or `./setup remove` to uninstall and keep your counts.
