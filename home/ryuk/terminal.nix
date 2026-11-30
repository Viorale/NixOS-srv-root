{ ... }:

{
  programs.bash.enable = true;

  programs.kitty = {
    enable = true;
    # "Mono"-Variante: Icons sind genau eine Zelle breit
    font = {
      name = "CaskaydiaCove Nerd Font Mono";
      size = 12;
    };
  };
  programs.kitty.settings = {
    background_opacity = "0.7"; # Wert zwischen 0 und 1, als String
    background_blur = 1; # kitty bittet den Compositor um Blur
  };

  programs.kitty.keybindings = {
    "ctrl+c" = "copy_or_interrupt";
    "ctrl+v" = "paste_from_clipboard";
  };

  home.shellAliases = {
    nix-build = "cd /etc/nixos && sudo nixos-rebuild switch --flake /etc/nixos#client-nvidia-ryuk";
    nix-switch = "cd /etc/nixos && sudo nixos-rebuild build --flake /etc/nixos#client-nvidia-ryuk";
  };

}
