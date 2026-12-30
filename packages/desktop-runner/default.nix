{ pkgs, lib, ... }:
let
  theme = import ../../lib/theme.nix;
  zellijLib = import ../../lib/zellij.nix { inherit lib; };
  palette = theme.mkPalette theme.everforestDarkHard;

  footConfig = pkgs.writeText "psuedoterm-foot.ini" ''
    [main]
    font=CaskaydiaCove Nerd Font:size=11
    pad=4x4

    [scrollback]
    lines=10000

    [mouse]
    hide-when-typing=no
  '';

  zellijConfig = pkgs.writeText "psuedoterm-zellij.kdl" (zellijLib.mkKdl palette);

  zshrc = pkgs.writeText "psuedoterm-zshrc" ''
    SHELL=${pkgs.zsh}/bin/zsh
    source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
    source ${../../zsh/config.zsh}
    source ${../../zsh/functions.zsh}
    POWERLEVEL9K_DISABLE_CONFIGURATION_WIZARD=true
    eval "$(zoxide init --cmd cd zsh)"
    source <(fzf --zsh)
  '';
in
pkgs.writeShellApplication {
  name = "psuedoterm-desktop";
  runtimeInputs = [
    pkgs.coreutils
    pkgs.dbus
    pkgs.cage
    pkgs.foot
    pkgs.zellij
    pkgs.zsh
    pkgs.zsh-powerlevel10k
    pkgs.zoxide
    pkgs.eza
    pkgs.fzf
    pkgs.bat
    pkgs.micro
    pkgs.fastfetch
    pkgs.yazi
    pkgs.btop
  ];
  text = ''
    root="''${XDG_RUNTIME_DIR:-/tmp}/psuedoterm-desktop-$$"
    export XDG_CONFIG_HOME="$root/config"
    export XDG_STATE_HOME="$root/state"
    export XDG_CACHE_HOME="$root/cache"
    export XDG_DATA_HOME="$root/data"
    mkdir -p "$XDG_CONFIG_HOME/foot" "$XDG_CONFIG_HOME/zellij" "$XDG_STATE_HOME" "$XDG_CACHE_HOME" "$XDG_DATA_HOME"
    install -d "$XDG_DATA_HOME/fonts"
    ln -sfn ${pkgs.nerd-fonts.caskaydia-cove}/share/fonts/* "$XDG_DATA_HOME/fonts/" 2>/dev/null || true

    ln -sfn ${footConfig} "$XDG_CONFIG_HOME/foot/foot.ini"
    ln -sfn ${zellijConfig} "$XDG_CONFIG_HOME/zellij/config.kdl"
    ln -sfn ${zshrc} "$root/.zshrc"
    export ZDOTDIR="$root"
    export SHELL=${pkgs.zsh}/bin/zsh

    if [ -z "''${XDG_RUNTIME_DIR:-}" ]; then
      export XDG_RUNTIME_DIR="$root/runtime"
      mkdir -p "$XDG_RUNTIME_DIR"
      chmod 700 "$XDG_RUNTIME_DIR"
    fi

    cleanup() {
      rm -rf "$root"
    }
    trap cleanup EXIT

    if [ ! -e /run/opengl-driver ]; then
      export __EGL_VENDOR_LIBRARY_FILENAMES="${pkgs.mesa}/share/glvnd/egl_vendor.d/50_mesa.json''${__EGL_VENDOR_LIBRARY_FILENAMES:+:$__EGL_VENDOR_LIBRARY_FILENAMES}"
      export GBM_BACKENDS_PATH="${pkgs.mesa}/lib/gbm''${GBM_BACKENDS_PATH:+:$GBM_BACKENDS_PATH}"
      export LIBGL_DRIVERS_PATH="${pkgs.mesa}/lib/dri''${LIBGL_DRIVERS_PATH:+:$LIBGL_DRIVERS_PATH}"
      export LIBGL_ALWAYS_SOFTWARE="''${LIBGL_ALWAYS_SOFTWARE:-1}"
    fi

    exec dbus-run-session --config-file=${pkgs.dbus}/share/dbus-1/session.conf -- ${pkgs.cage}/bin/cage -- ${pkgs.foot}/bin/foot -e ${pkgs.zellij}/bin/zellij "$@"
  '';
}
