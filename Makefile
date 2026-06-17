# /Users/kirk/.nix-profile/bin/home-manager
NIX_PATH:=/nix/var/nix/profiles/default/bin/nix
CONFIG_PATH=$(HOME)/.config
CONFIG_HOME_MANAGER:=$(CONFIG_PATH)/home-manager
HOME_MANAGER_PATH:=$(HOME)/.nix-profile/bin/home-manager

$(NIX_PATH):
  curl --proto '=https' --tlsv1o.2 -L https://nixos.org/nix/install | sh
  exit 0

$(HOME_MANAGER_PATH): $(NIX_PATH)
  nix-channel --add https://github.com/nix-community/home-manager/archive/release-26.05.tar.gz home-manager
  nix-channel --update
  nix-shell '<home-manager>' -A install

$(CONFIG_PATH):
  mkdir -p $(HOME)/.config

$(CONFIG_HOME_MANAGER): $(HOME_MANAGER_PATH) $(CONFIG_PATH)
  ln -s .config/home-manager $@
  home-manager switch

.PHONY: install

install: $(CONFIG_HOME_MANAGER)
