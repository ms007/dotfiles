# dotfiles

Personal configuration files, managed with [GNU Stow](https://www.gnu.org/software/stow/).

Each top-level directory is a stow package that mirrors the target structure
relative to `$HOME`:

| Package | Contents |
| ------- | -------- |
| `nvim`  | Neovim config (`~/.config/nvim`), based on kickstart.nvim |
| `nvim-omarchy` | Neovim config for [Omarchy](https://omarchy.org) (`~/.config/nvim`), Omarchy's LazyVim setup with the kickstart keymaps |
| `kitty` | Kitty terminal config (`~/.config/kitty`) |
| `zsh`   | `~/.zshrc`, `~/.zshenv`, `~/.zprofile` |
| `zsh-omarchy` | `~/.zshrc` for [Omarchy](https://omarchy.org), on top of the `omarchy-zsh` package, with zsh-autosuggestions |
| `tmux`  | `~/.tmux.conf` and the tokyonight tmux theme |
| `git`   | `~/.gitconfig` and the global ignore file (`~/.config/git/ignore`) |
| `claude` | Global Claude Code rules (`~/.claude/CLAUDE.md`) and a local plugin marketplace (`~/.claude/local-plugins`) |

## Setup on a new machine

```sh
brew install stow
git clone git@github.com:ms007/dotfiles.git ~/dotfiles
cd ~/dotfiles
stow */
```

`stow */` links every package; alternatively link selectively, e.g. `stow nvim zsh`.

`nvim` and `nvim-omarchy` both target `~/.config/nvim`, so link only one of them
per machine. On Omarchy (repo in `~/Projects/dotfiles`, stow is installed with
`omarchy pkg add stow`):

```sh
mv ~/.config/nvim ~/.config/nvim.bak
stow -d ~/Projects/dotfiles -t ~ nvim-omarchy
```

`nvim-omarchy` keeps Omarchy's own files (theme hot-reload, remote clipboard,
`lua/plugins/theme.lua` symlink to the current Omarchy theme) unchanged, so
Omarchy updates that touch them show up as a git diff.

`zsh` and `zsh-omarchy` both target `~/.zshrc`, so link only one of them per
machine. On Omarchy, install the shell first; `omarchy-setup-zsh` makes bash
launch zsh and writes a default `~/.zshrc`, which the package replaces:

```sh
sudo pacman -S omarchy-zsh zsh-autosuggestions
omarchy-setup-zsh
rm ~/.zshrc
stow -d ~/Projects/dotfiles -t ~ zsh-omarchy
```

The `claude` package needs one more step, because Claude Code keeps its list of
marketplaces and plugins in `~/.claude/settings.json`, which is not in this repo:

```sh
claude plugin marketplace add ~/.claude/local-plugins
claude plugin install typescript-lsp@local --scope user
claude plugin disable typescript-lsp@claude-plugins-official
```

## Adding a new tool

Create a package directory mirroring the paths relative to `$HOME`, move the
config files in, then run `stow <package>`:

```sh
mkdir -p ~/dotfiles/foo/.config/foo
mv ~/.config/foo/config.toml ~/dotfiles/foo/.config/foo/
cd ~/dotfiles && stow foo
```
