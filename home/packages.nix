{ pkgs, lib, ... }:

{
  # Everything mael runs. Fonts, icon fallbacks and anything another user or
  # a system service needs stay in the NixOS modules instead.
  #
  # Applications owned by a Home Manager module are not repeated here: ghostty,
  # rofi, waybar, wlogout, hyprlock and the tray applets all come with theirs.
  home.packages = with pkgs; [
    # Desktop applications
    brave
    discord
    signal-desktop
    wechat
    notion-electron
    termius
    spotify
    qbittorrent
    vlc
    mpv
    imv
    file-roller
    pavucontrol

    # Logitech Brio/MX Brio controls through V4L2; guvcview provides a GUI
    # for previewing the camera and adjusting the controls exposed by it.
    v4l-utils
    guvcview

    # Wallpaper daemon and dock, started by the user services in ./session.nix and ./dock.nix
    awww
    nwg-dock-hyprland

    # services.network-manager-applet only references the store path from its
    # unit, so the package is needed here for nm-connection-editor, which the
    # tray icon opens from its context menu.
    networkmanagerapplet

    # Bound to keys in ./hyprland.nix
    grim
    slurp
    grimblast
    # Area recorder (SUPER + SHIFT + R)
    wf-recorder
    # Emoji picker on SUPER + .
    rofimoji
    hyprpicker
    wtype
    wl-clipboard
    brightnessctl
    playerctl
    libnotify

    # ALT + Tab window selector, started by the user service in ./session.nix
    hyprshell

    # Editors and terminal tools
    vscode
    zed-editor
    # Jinja template linter used by the djLint VS Code extension
    djlint
    jetbrains.rider
    jetbrains.webstorm
    neovim
    tmux
    btop
    htop
    fastfetch
    tldr
    tree
    jq
    yq
    unzip
    parted
    e2fsprogs
    ripgrep
    fd
    bind

    # AI coding assistants. Claude Code's config (CLAUDE.md, settings, skills,
    # MCP servers) lives in ~/Developer/claude-config, shared with macOS.
    claude-code
    # Playwright MCP server with its patched Firefox; the npx build cannot run
    # on NixOS. Started by claude-config's bin/playwright-mcp wrapper.
    playwright-mcp
    # Electron only uses the Secret Service on desktops it recognizes;
    # under Hyprland it falls back to plain text and drops the sign-in.
    (claude-desktop.overrideAttrs (old: {
      nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ makeBinaryWrapper ];
      postFixup = (old.postFixup or "") + ''
        wrapProgram $out/bin/claude-desktop --add-flags --password-store=gnome-libsecret
      '';
    }))
    opencode
    # Browser used by the Playwright MCP server; its NixOS executable path is
    # configured explicitly in home/opencode.nix.
    chromium
    # Compresses command output before the agents read it, cutting tokens.
    rtk

    # Infrastructure. minikube ships its own bin/kubectl, which collides with
    # the standalone one; lowPrio lets the explicit kubectl win. NixOS builds
    # environment.systemPackages with ignoreCollisions, so this clash was
    # silently resolved at random while these lived there.
    kubectl
    (lib.lowPrio minikube)
    kubernetes-helm
    fluxcd
    # Encrypts the Kubernetes secrets committed to the cluster repository.
    sops
    age
    terraform
    opentofu
    ansible

    # Language toolchains
    python3
    ruby
    nodejs
    go
    gcc
    gnumake
    # Nix language server, used by the editors and by opencode's LSP.
    nixd
  ];
}
