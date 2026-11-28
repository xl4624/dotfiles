# dotfiles

Arch Linux + Hyprland configuration, managed with [GNU Stow](https://www.gnu.org/software/stow/).

## Setup

Secrets (`~/.ssh`, `~/.config/gh`, password-manager state) are not tracked and
must never be added. Create an SSH key and add it to GitHub before cloning.

```sh
sudo pacman -S --needed git stow
git clone --recurse-submodules git@github.com:xl4624/dotfiles.git ~/dotfiles
cd ~/dotfiles
./bootstrap.sh
```

Do not run `bootstrap.sh` as root.

```sh
./bootstrap.sh --check
./bootstrap.sh --sync-pkglists
```
