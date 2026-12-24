{ self, pkgs, lib, ... }:

let
  kid = description: {
    isNormalUser = true;
    inherit description;
    extraGroups = [
      "audio"
      "input"
      "video"
      "gamemode"
    ];
  };
in
{
  imports = [
    self.inputs.disko.nixosModules.disko
    ./disk.nix
    ./hardware-configuration.nix
    ../../hardware/lenovo-yoga-slim-6i.nix

    ../../users/eli.nix

    ../../system/base.nix
    ../../system/fonts.nix
    ../../system/networking/wireless/networkmanager-home.nix

    ../../services/pipewire.nix
    ../../services/ssh.nix
    ../../services/tpm.nix

    ../../programs/steam.nix
  ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  services.libinput.enable = true;
  services.xserver.xkb = {
    layout = "gb";
    variant = "";
  };

  programs.gamemode.enable = true;
  programs.firefox = {
    enable = true;
    # System-wide: this laptop is a kids machine. Family DoH so Firefox
    # cannot bypass filtering via the default unfiltered Cloudflare resolver.
    # Fallback off: eager-beaver currently forwards to unfiltered 1.1.1.1.
    policies = {
      DNSOverHTTPS = {
        Enabled = true;
        ProviderURL = "https://family.cloudflare-dns.com/dns-query";
        Locked = true;
        Fallback = false;
        ExcludedDomains = [
          "lan.vasylenko.uk"
          "vasylenko.uk"
        ];
      };
      DisablePrivateBrowsing = true;
      DisableSafeMode = true;
      DisableDeveloperTools = true;
      BlockAboutConfig = true;
      InstallAddonsPermission = {
        Default = false;
      };
      ExtensionSettings = {
        "*" = {
          installation_mode = "blocked";
        };
      };
    };
  };

  # Untrusted users can otherwise nix-shell / nix profile install.
  nix.settings.allowed-users = [
    "root"
    "eli"
  ];

  # Kids play here. Admin is eli over SSH. No passwords in git: after
  # install, `passwd rudy` (and the others) as root or via eli+sudo.
  users.users.rudy = kid "Rudy";
  users.users.dean = kid "Dean";
  users.users.nevaeh = kid "Nevaeh";

  services.openssh.settings.AllowUsers = [ "eli" ];

  # This box is not a Steam host or dedicated server.
  programs.steam.remotePlay.openFirewall = lib.mkForce false;
  programs.steam.dedicatedServer.openFirewall = lib.mkForce false;

  environment.systemPackages = with pkgs; [
    prismlauncher
    luanti

    # Drawing
    tuxpaint
    drawing
    mypaint
    krita

    # Learning
    gcompris
    tuxtype
    klavaro
    stellarium

    # Games that work without an account
    supertux
    supertuxkart
    srb2kart
    srb2
    supermariowar
    teeworlds
    chromium-bsu
    extremetuxracer
    stuntrally
    trigger
    neverball
    trackballs
    pinball
    bzflag
    scorched3d
    astromenace
    mindustry
    pingus
    four-in-a-row
    gnome-nibbles
    swell-foop
    quadrapassel
    iagno
    gnome-chess

    vlc
    foliate
  ];

  system.stateVersion = "25.11";
}
