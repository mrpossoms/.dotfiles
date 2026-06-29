# /Users/kirk/.nix-profile/bin/home-manager
NIX_PATH:=/nix/var/nix/profiles/default/bin/nix
CONFIG_PATH=$(HOME)/.config
CONFIG_HOME_MANAGER:=$(CONFIG_PATH)/home-manager
CONFIG_NIX:=$(CONFIG_PATH)/nix
HOME_MANAGER_BIN:=$(HOME)/.nix-profile/bin/home-manager
HOME_MANAGER_PATH:=$(HOME)/.config/home-manager 


$(NIX_PATH):
	curl --proto '=https' --tlsv1o.2 -L https://nixos.org/nix/install | sh
	exit 0

$(HOME_MANAGER_BIN): $(NIX_PATH)
	#@VERSION=$(shell nix-instantiate --eval -E '(import <nixpkgs> {}).lib.version' | awk 'match($$0, /[0-9]+\.[0-9]+/) {print substr($$0, RSTART, RLENGTH)}'); \
	nix-channel --add https://github.com/nix-community/home-manager/archive/master.tar.gz home-manager
	nix-channel --update
	nix-shell '<home-manager>' -A install

$(HOME_MANAGER_PATH): $(HOME_MANAGER_BIN)
	mv $@ $(HOME)/.config/.home-manager.bck || true
	ln -s $(PWD)/.config/home-manager $(HOME)/.config/

$(CONFIG_PATH):
	mkdir -p $(HOME)/.config

$(CONFIG_NIX): $(CONFIG_PATH)
	ln -s $(shell pwd)/.config/nix $(CONFIG_PATH)

home-manager: $(HOME_MANAGER_PATH) $(CONFIG_NIX)
	home-manager switch

.PHONY: install uninstall

install: home-manager

uninstall:
	nix run home-manager -- uninstall
	nix-channel --remove home-manager
	rm -rf $(HOME)/.config/.home-manager.bck || true
	rm -rf $(HOME)/.config/home-manager || true
	rm -rf $(HOME)/.config/nix || true
	rm -rf "$(HOME)/Applications/Home Manager Apps"

