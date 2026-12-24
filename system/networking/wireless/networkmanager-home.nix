{ lib, ... }:

let
  homeNetworks = import ./home-networks.nix;
in
{
  # GNOME expects NetworkManager. Do not import roaming.nix here:
  # that stack is iwd + systemd-networkd and sets useDHCP = true.
  networking.networkmanager = {
    enable = true;
    ensureProfiles.profiles = lib.mapAttrs (ssid: network: {
      connection = {
        id = ssid;
        type = "wifi";
        autoconnect = true;
      };
      wifi = {
        ssid = ssid;
        mode = "infrastructure";
      };
      wifi-security = {
        key-mgmt = "wpa-psk";
        psk = network.pskRaw;
      };
      ipv4.method = "auto";
      ipv6.method = "auto";
    }) homeNetworks;
  };
}
