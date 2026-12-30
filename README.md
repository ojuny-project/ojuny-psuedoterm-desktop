# ojuny-psuedoterm-desktop

Ojuny Psuedoterm Desktop is the desktop session layer for a pseudo-terminal
desktop. It duplicates the Troubleshooting Toolkit desktop session: cage runs
foot, foot runs zellij, zellij uses the toolkit theme and keybinds, and the zsh
configuration comes from the same toolkit files. It exports a NixOS module, a
Home Manager module and a default package runnable with `nix run`.

Status: untested. The flake, modules and runner exist, but no end-to-end
install or session run is recorded.

## Requirements

- Nix with flakes enabled.
- NixOS for the module, or a Wayland session for `nix run`.
- cage, foot, zellij, Stylix, CaskaydiaCove Nerd Font and the terminal tools
  from nixpkgs.
- No firmware or host files are included.

## Run without installing

```sh
nix run github:ojuny-project/ojuny-psuedoterm-desktop
```

The runner creates temporary `XDG_CONFIG_HOME`, `XDG_STATE_HOME`,
`XDG_CACHE_HOME`, `XDG_DATA_HOME` and, when unset, `XDG_RUNTIME_DIR`
directories. It links the generated foot and zellij configuration, writes a
zsh startup file that loads the toolkit prompt configuration, falls back to
bundled Mesa drivers when `/run/opengl-driver` is absent, and starts
`cage -- foot -e zellij` under `dbus-run-session`. The temporary directories
are removed when the session exits.

## Install on NixOS

Add the flake input and the NixOS module:

```nix
{
  inputs.ojuny-psuedoterm-desktop.url = "github:ojuny-project/ojuny-psuedoterm-desktop";

  outputs = { nixpkgs, ojuny-psuedoterm-desktop, ... }: {
    nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ojuny-psuedoterm-desktop.nixosModules.default
        {
          desktop.psuedoterm.enable = true;
        }
      ];
    };
  };
}
```

Rebuild the host. The module registers the `psuedoterm` and
`psuedoterm-software` Wayland sessions, installs cage, foot and zellij,
applies the toolkit Stylix theme and fonts, writes the system foot config and
configures zsh with the toolkit prompt files.

## Install with Home Manager

The flake exports `homeManagerModules.default` and `homeModules.default`. The
module configures foot, zellij, yazi, btop, micro, fastfetch and the Stylix
targets, and keeps an empty `.zshrc` for the system zsh configuration.

```nix
{
  imports = [ ojuny-psuedoterm-desktop.homeManagerModules.default ];
  desktop.psuedoterm.enable = true;
}
```

## Configure

The option surface is `desktop.psuedoterm.*`:

- `desktop.psuedoterm.enable`: enable the desktop layer.

The zellij theme is generated from the active Stylix palette. The runner uses
the everforest-dark-hard palette from the Troubleshooting Toolkit theme as a
fallback because it runs without a NixOS Stylix configuration.

## Limits

- The NixOS module replaces the host `programs.zsh.promptInit` and
  `programs.zsh.interactiveShellInit` with the toolkit prompt configuration
  because the toolkit zsh setup owns the prompt.
- `nix run` does not start system services such as the display manager.
- The runner uses the everforest-dark-hard palette instead of the host Stylix
  palette.

## Documentation

- `zsh/config.zsh` and `zsh/functions.zsh`: copied from
  `projects/troubleshooting-toolkit/nixos/zsh`.

## License

GNU General Public License version 3. See `LICENSE`.
