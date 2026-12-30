{ self, inputs, ... }:
{
  flake.modules.nixos.psuedoterm-desktop = {
    imports = [
      self.modules.nixos.psuedoterm-desktop-base
      inputs.stylix.nixosModules.stylix
    ];
  };

  flake.modules.nixos.psuedoterm-desktop-base =
    { config, lib, pkgs, ... }:
    let
      cfg = config.desktop.psuedoterm;

      hardwareSession = pkgs.writeShellScript "psuedoterm-session" ''
        exec ${pkgs.cage}/bin/cage -- ${pkgs.foot}/bin/foot -e ${pkgs.zellij}/bin/zellij
      '';

      softwareSession = pkgs.writeShellScript "psuedoterm-session-software" ''
        export LIBGL_ALWAYS_SOFTWARE=1
        export WLR_RENDERER_ALLOW_SOFTWARE=1
        exec ${pkgs.cage}/bin/cage -- ${pkgs.foot}/bin/foot -e ${pkgs.zellij}/bin/zellij
      '';

      sessionPackage = pkgs.runCommand "psuedoterm-sessions" {
        providedSessions = [
          "psuedoterm"
          "psuedoterm-software"
        ];
      } ''
        mkdir -p $out/share/wayland-sessions

        cat > $out/share/wayland-sessions/psuedoterm.desktop <<EOF
        [Desktop Entry]
        Name=Psuedoterm
        Comment=Cage running foot with zellij
        Exec=${hardwareSession}
        Type=Application
        DesktopNames=psuedoterm;
        EOF

        cat > $out/share/wayland-sessions/psuedoterm-software.desktop <<EOF
        [Desktop Entry]
        Name=Psuedoterm (software rendering)
        Comment=Cage running foot with zellij on llvmpipe
        Exec=${softwareSession}
        Type=Application
        DesktopNames=psuedoterm;
        EOF
      '';
    in
    {
      imports = [ (import ../lib/options.nix) ];

      config = lib.mkIf cfg.enable {
        stylix.enable = lib.mkDefault true;
        stylix.polarity = lib.mkDefault "dark";
        stylix.base16Scheme = lib.mkDefault "${pkgs.base16-schemes}/share/themes/everforest-dark-hard.yaml";

        stylix.fonts.monospace.name = lib.mkDefault "CaskaydiaCove Nerd Font";
        stylix.fonts.monospace.package = lib.mkDefault pkgs.nerd-fonts.caskaydia-cove;
        stylix.fonts.sansSerif.name = lib.mkDefault "CaskaydiaCove Nerd Font";
        stylix.fonts.sansSerif.package = lib.mkDefault pkgs.nerd-fonts.caskaydia-cove;
        stylix.fonts.sizes.terminal = lib.mkDefault 11;
        stylix.targets.console.enable = lib.mkDefault true;

        fonts.enableDefaultPackages = lib.mkDefault false;
        fonts.packages = [ pkgs.nerd-fonts.caskaydia-cove ];

        environment.etc."xdg/foot/foot.ini".text = ''
          [main]
          font=CaskaydiaCove Nerd Font:size=11
          pad=4x4

          [scrollback]
          lines=10000

          [mouse]
          hide-when-typing=no
        '';

        programs.zsh = {
          enable = lib.mkDefault true;
          autosuggestions = {
            enable = lib.mkDefault true;
            async = lib.mkDefault true;
            strategy = lib.mkDefault [ "completion" ];
          };
          syntaxHighlighting.enable = lib.mkDefault true;
          enableCompletion = lib.mkDefault true;
          enableBashCompletion = lib.mkDefault true;
          enableLsColors = lib.mkDefault true;
          histSize = lib.mkDefault 10000;

          ohMyZsh = {
            enable = lib.mkDefault true;
            plugins = lib.mkDefault [
              "git"
              "sudo"
            ];
            theme = lib.mkDefault "";
          };

          promptInit = lib.mkForce ''
            SHELL=${pkgs.zsh}/bin/zsh
            source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
            source ${../zsh/config.zsh}
            source ${../zsh/functions.zsh}
            POWERLEVEL9K_DISABLE_CONFIGURATION_WIZARD=true
            eval "$(zoxide init --cmd cd zsh)"
            source <(fzf --zsh)
          '';

          interactiveShellInit = lib.mkForce ''
            if [ "$TERM_PROGRAM" != "vscode" ]; then
              if command -v fastfetch >/dev/null 2>&1; then
                fastfetch
              fi
            fi
          '';
        };

        environment.systemPackages = with pkgs; [
          cage
          foot
          zellij
          zsh-powerlevel10k
          zoxide
          eza
          fzf
          bat
          micro
          fastfetch
        ];

        environment.shellAliases = {
          ls = "eza -al --color=always --group-directories-first --icons=always";
          la = "eza -a --color=always --group-directories-first --icons=always";
          ll = "eza -l --color=always --group-directories-first --icons=always";
          lt = "eza -aT --level=4 --color=always --group-directories-first --icons=always";
          "l." = "eza -a | grep -e '^\\.'";
          ".." = "cd ..";
          "..." = "cd ../..";
          "...." = "cd ../../..";
          "....." = "cd ../../../..";
          "......" = "cd ../../../../..";
          dir = "dir --color=auto";
          vdir = "vdir --color=auto";
          grep = "grep --color=auto";
          fgrep = "fgrep --color=auto";
          egrep = "egrep --color=auto";
          find = "fzf --layout=reverse --preview='bat {}'";
          microfind = "micro $(pwd)/$(fzf --layout=reverse --preview='bat {}')";
        };

        services.displayManager.sessionPackages = [ sessionPackage ];
      };
    };
}
