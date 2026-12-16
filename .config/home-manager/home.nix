{ config, pkgs, lib, ... }:

{
  # Basic info
  home.username = "kirk";
  home.homeDirectory = "/Users/kirk"; # Linux: "/home/kirk"

  # REQUIRED
  home.stateVersion = "26.05"; # pick the release when you start using Home Manager

  programs.home-manager.enable = true;

  nixpkgs.config = {
    allowUnfree = true;
  };

  # Cross-platform packages
  home.packages = with pkgs; [
    pkgs.man-pages 
    pkgs.man-pages-posix
    pkgs.openssh   # ssh-keygen
    pkgs.inetutils # hostname
    htop
    wget
    tmux
    audacity
    gnuplot
    spotify
    #sublime4 # package doesn't support arm64
    pyenv
    cloc
    ripgrep
    wakeonlan
    ffmpeg
    glfw
    cmake
    #halide
    cli11
    nodejs
    imagemagick
    hexedit

# Python doesn't play well with nix's immutable state
#    (python311.withPackages (p: with p; [
#      numpy
#      torch
#      torchvision
#      spotdl
#      flask
#      mistune
#      pygments
#    ]))
  ] ++ lib.optionals stdenv.isDarwin [
    iterm2
    imgcat
    fswatch
  ] ++ lib.optionals stdenv.isLinux [
    alacritty
  ];

  home.sessionVariables = {
    NIXPKGS_ALLOW_UNFREE = "1";
  };

  # --- General Development environment ---

  home.activation.installRosetta = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    # Only install if on Apple Silicon
    if [[ "$(uname -m)" == "arm64" ]]; then
      if ! /usr/bin/pgrep oahd >/dev/null 2>&1; then
        echo "Installing Rosetta 2..."
        /usr/sbin/softwareupdate --install-rosetta --agree-to-license
        echo "✅ Rosetta installed"
      else
        echo "Rosetta already installed, skipping"
      fi
    else
      echo "Not an Apple Silicon machine, skipping Rosetta"
    fi
  '';

  home.activation.createReposDir = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "$HOME/repos"
  '';

  home.activation.createLocalBin = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "$HOME/.local/bin"
  '';

  home.activation.generateSSHKey = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    KEYFILE="$HOME/.ssh/id_ed25519"
    if [ ! -f "$KEYFILE" ]; then
      mkdir -p "$HOME/.ssh"
      chmod 700 "$HOME/.ssh"
      ${pkgs.openssh}/bin/ssh-keygen \
        -t ed25519 \
        -f "$KEYFILE" \
        -N "" \
        -C "$USER@$(${pkgs.inetutils}/bin/hostname)"
      echo "✅ New SSH key generated at $KEYFILE"
    else
      echo "🔑 SSH key already exists at $KEYFILE, skipping"
    fi
  '';


  # --- Zsh + Oh My Zsh ---
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    #autosuggestions.enable = true;
    #syntaxHighlighting.enable = true;

    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
      plugins = [ "git" "z" "colored-man-pages" ];
    };

    # Instead of editing ~/.zshrc manually
    initContent = ''
      # Custom shell aliases
      alias ll="ls -lah"
      alias llm="llama-cli -hf Qwen/Qwen2.5-Coder-32B-Instruct-GGUF:Q2_K -sys 'You are a helpful assistant with years of experience as a SWE. Respond in as concise a manner as possible'"
      alias subl="$HOME/Applications/Sublime\ Text.app/Contents/MacOS/sublime_text --new-window"
      # Git aliases
      alias gs="git status"
      alias gch="git checkout"

      # Custom prompt
      # PROMPT="%F{cyan}%n@%m%f:%F{yellow}%~%f$ "

      export PATH="$HOME/.local/bin:$HOME/repos/locbench/build-host/bin:$PATH"

      # avoid macOS updates to destroy nix
      if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
          source '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
      fi

      export PYENV_ROOT="$HOME/.pyenv"
      [[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
      eval "$(pyenv init - zsh)"
    '';
  };

  # --- Git config ---
  programs.git = {
    enable = true;
    lfs.enable = true;
    userName  = "Kirk Roerig";
    userEmail = "mr.possoms@gmail.com";

    extraConfig = {
      core.editor = "vim";
      pull.rebase = true;
      init.defaultBranch = "main";
    };
  };

  # --- Manage arbitrary dotfiles ---
  home.file = {
    # Example: ~/.vimrc
    ".vimrc".text = ''
      set number
      syntax on
      set noexpandtab
      set tabstop=4
      set shiftwidth=4
      set softtabstop=4
    '';

    # Example: ~/.hushlogin to suppress “Last login” message
    ".hushlogin".text = "";
  };

  # --- Activation: link GUI apps into ~/Applications ---
  #home.activation.linkApps = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
  #  mkdir -p "$HOME/Applications"
  #  for app in $HOME/.nix-profile/Applications/*.app; do
  #    ln -sf "$app" "$HOME/Applications/$(basename "$app")"
  #  done
  #'';
}

