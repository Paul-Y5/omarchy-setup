# omarchy-setup

My [Omarchy](https://omarchy.org/) configuration: packages, configs, pinned shell plugins and a small tool to notice when an update breaks something. Inspired by [ThiagoAVicente/arch-setup](https://github.com/ThiagoAVicente/arch-setup).

## Install

On a fresh Omarchy:

```bash
git clone https://github.com/Paul-Y5/omarchy-setup ~/omarchy-setup && ~/omarchy-setup/setup.sh
```

Read `packages/` first: some entries are specific to my hardware.

## Layout

| Path | Content |
|---|---|
| `dotfiles/config/` | `~/.config` |
| `dotfiles/` | `bashrc`, `bash_profile`, `serc` (without the leading dot) |
| `scripts/` | `~/.local/bin` |
| `packages/` | pacman, yay and flatpak lists |
| `patches/`, `plugins.lock` | Plugin commits and my local changes |
| `bin/dots` | The sync and check tool |
| `hooks/`, `systemd/` | Post-update and post-boot checks, daily snapshot |
| `docs/` | [Keybindings](docs/keybindings.md), [post-install](docs/post-install.md) |

## Daily use

| Command | What it does |
|---|---|
| `dots diff` | Live system vs repo |
| `dots save` | Copy live configs into the repo, then review and commit |
| `dots apply` | Copy the repo onto the system, backing up replaced files |
| `dots update` | Snapshot, `omarchy update`, snapshot, check |
| `dots check` | Config errors, stale plugin clones, moved pins, delisted plugins, duplicate keybindings |
| `dots snapshot` | Commit to a private local history (also runs daily) |
| `dots log` | Read that history |

Configs are copied, not symlinked, because some scripts replace files with `mv`.

Update plugins one at a time, reading the diff, then run `dots save` to record the new commit.

## Not in this repo

Secrets, SSH and VPN configuration, git identity and monitor serial numbers. Private shell aliases go in `~/.bashrc.local`.

## License

[MIT](LICENSE), for my own files. Plugin patches follow the license of each plugin.
