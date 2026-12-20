{ pkgs, ... }:

{
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = true;

  hardware.graphics = {
    extraPackages = with pkgs; [
      intel-media-driver
      intel-compute-runtime
      vpl-gpu-rt
    ];
    extraPackages32 = with pkgs.pkgsi686Linux; [
      intel-media-driver
    ];
  };

  hardware.bluetooth.enable = true;
  services.thermald.enable = true;
  services.hardware.bolt.enable = true;
  services.fprintd.enable = true;

  boot.kernelModules = [ "kvm-intel" ];
}
