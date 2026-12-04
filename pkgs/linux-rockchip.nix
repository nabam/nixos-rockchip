{
  pkgs,
  pkgs-stable,
  lib,
  fetchFromGitHub,
}:

let
  kernelConfig = with lib.kernel; {
    ARCH_ROCKCHIP = yes;
    CHARGER_RK817 = yes;
    COMMON_CLK_RK808 = yes;
    COMMON_CLK_ROCKCHIP = yes;
    DRM_ROCKCHIP = yes;
    GPIO_ROCKCHIP = yes;
    MMC_DW = yes;
    MMC_DW_ROCKCHIP = yes;
    MMC_SDHCI_OF_DWCMSHC = yes;
    MOTORCOMM_PHY = yes;
    PCIE_ROCKCHIP_DW_HOST = yes;
    PHY_ROCKCHIP_INNO_CSIDPHY = yes;
    PHY_ROCKCHIP_INNO_DSIDPHY = yes;
    PHY_ROCKCHIP_INNO_USB2 = yes;
    PHY_ROCKCHIP_NANENG_COMBO_PHY = yes;
    PINCTRL_ROCKCHIP = yes;
    PWM_ROCKCHIP = yes;
    REGULATOR_RK808 = yes;
    ROCKCHIP_DW_HDMI = yes;
    ROCKCHIP_IODOMAIN = yes;
    ROCKCHIP_IOMMU = yes;
    ROCKCHIP_MBOX = yes;
    ROCKCHIP_PHY = yes;
    ROCKCHIP_PM_DOMAINS = yes;
    ROCKCHIP_SARADC = yes;
    ROCKCHIP_THERMAL = yes;
    ROCKCHIP_VOP2 = yes;
    RTC_DRV_RK808 = yes;
    SND_SOC_RK817 = module;
    SND_SOC_ROCKCHIP_I2S_TDM = module;
    SPI_ROCKCHIP = yes;
    STMMAC_ETH = yes;
    VIDEO_HANTRO_ROCKCHIP = yes;
  };
  pinetabKernelPatches = [
    {
      name = "power: supply: rk817: Fix battery capacity sanity check calculation";
      patch = ./patches/linux/7.3/rk817-sanity.patch;
    }
    {
      name = "usb: typec: typec-extcon: Add typec -> extcon bridge driver";
      patch = ./patches/linux/7.3/typec-extcon.patch;
    }
    {
      name = "usb: typec: typec-extcon: Allow to force reset on each mux change";
      patch = ./patches/linux/7.3/typec-extcon-reset.patch;
    }
    {
      name = "phy: phy-rockchip-inno-usb2: Decrease delay between port init and charger detection";
      patch = ./patches/linux/7.3/inno-usb2-delay.patch;
    }
    {
      name = "phy: rockchip-inno-usb2: More robust charger detection extcon updates";
      patch = ./patches/linux/7.3/inno-usb2-extcon-updates.patch;
    }
    {
      name = "net: bluetooth: Add quirk for broken LE buffer size v2";
      patch = ./patches/linux/7.3/bt-quirk-le-buffer.patch;
    }
    {
      name = "drm/panel: boe-th101mb31ig002: Prepare the previous controller to LP-11";
      patch = ./patches/linux/7.3/boe-th101mb31ig002-lp11.patch;
    }
    {
      name = "drm/panel: boe-th101mb31ig002: Longer delay on sleep out mode";
      patch = ./patches/linux/7.3/boe-th101mb31ig002-delay-on-sleep-outmode.patch;
    }
    {
      name = "drm/rockchip: vop2: Add clock resets support";
      patch = ./patches/linux/7.3/vop2-clock-reset-support.patch;
    }
    {
      name = "drm/rockchip: vop2: Add core reset support";
      patch = ./patches/linux/7.3/vop2-core-reset-support.patch;
    }
  ];
  radxaRk2312BuildArgs = {
    version = "6.1.43-26-rk2312";
    modDirVersion = "6.1.43";
    src = fetchFromGitHub {
      owner = "radxa";
      repo = "kernel";
      # branch linux-6.1-stan-rkr1
      rev = "ba75427f384faf9e1246fd2aeaacffae115ba88d";
      hash = "sha256-PujHYvCuPwCMk9Yvou4Z2z51eJ6eyEeqpEs6ZYvQ3o0=";
    };
    extraMakeFlags = [
      "KCFLAGS+=-Wno-error=enum-int-mismatch"
      "KCFLAGS+=-Wno-error=calloc-transposed-args"
      "KCFLAGS+=-Wno-error=incompatible-pointer-types"
    ];
    defconfig = "rockchip_linux_defconfig";
    ignoreConfigErrors = true;
    autoModules = false;
  };
in
{
  linux_latest_rockchip_stable = pkgs-stable.linuxKernel.packagesFor (
    pkgs-stable.linuxKernel.kernels.linux_latest.override { structuredExtraConfig = kernelConfig; }
  );
  linux_latest_rockchip_unstable = pkgs.linuxKernel.packagesFor (
    pkgs.linuxKernel.kernels.linux_latest.override { structuredExtraConfig = kernelConfig; }
  );

  linux_latest_pinetab_stable = pkgs-stable.linuxKernel.packagesFor (
    pkgs-stable.linuxKernel.kernels.linux_latest.override {
      kernelPatches = pinetabKernelPatches ++ [
        {
          name = "usb: typec: husb311: Add HUSB311 TCPI driver";
          patch = (
            pkgs.fetchpatch {
              name = "husb311.patch";
              url = "https://codeberg.org/DanctNIX/linux-pinetab2/commit/be6042fa9bda9cab4da6f35a40083be2c420043b.patch";
              hash = "sha256-q3LcyGnyj6EkqVGvoz6qPz2nLOb3QJNIQxKuZjJIUzU=";
            }
          );
        }
      ];
      structuredExtraConfig = kernelConfig;
    }
  );

  linux_latest_pinetab_unstable = pkgs.linuxKernel.packagesFor (
    pkgs.linuxKernel.kernels.linux_latest.override {
      kernelPatches = pinetabKernelPatches;
    }
  );

  linux_6_18_orangepi5b_stable = pkgs-stable.linuxKernel.packagesFor (
    pkgs-stable.linuxKernel.kernels.linux_6_18.override {
      structuredExtraConfig = kernelConfig;
      kernelPatches = [
        {
          name = "Set the clock of the bcrm driver to 32khz as required by bcm43752.";
          patch = ./patches/linux/6.17/rk3588-0802-wireless-add-clk-property.patch;
        }
      ];
    }
  );

  linux_6_18_orangepi5b_unstable = pkgs.linuxKernel.packagesFor (
    pkgs.linuxKernel.kernels.linux_6_18.override {
      structuredExtraConfig = kernelConfig;
      kernelPatches = [
        {
          name = "Set the clock of the bcrm driver to 32khz as required by bcm43752.";
          patch = ./patches/linux/6.17/rk3588-0802-wireless-add-clk-property.patch;
        }
      ];
    }
  );
}
