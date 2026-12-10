# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  fetchFromGitHub,
  linuxKernel,
  linuxPackagesFor,
}:

let
  version = "7.4.0-rc4";
  src = fetchFromGitHub {
    owner = "dmfrpro";
    repo = "glymur-linux";
    rev = "48a938f33c646ce46fef3d005a1009f81a76e15a";
    hash = "sha256-lJa7rc02fLZODknj702lpsOzJQ/uwjqqIJENS/xtaVE=";
  };

  kernel = linuxKernel.buildLinux {
    pname = "glymur-linux";
    inherit version src;
    modDirVersion = "${version}-glymur";

    defconfig = "defconfig";
    buildDTBs = true;
    ignoreConfigErrors = true;
    extraMakeFlags = [ "LOCALVERSION=-glymur" ];

    extraConfig = ''
      EC_ASUS_GLYMUR m
      SND_SOC_X1E80100 m
      SND_SOC_SC8280XP m
      SND_SOC_LPASS_WSA_MACRO m
      SND_SOC_LPASS_RX_MACRO m
      SND_SOC_LPASS_TX_MACRO m
      SOUNDWIRE_QCOM m
      QCOM_Q6V5_PAS m
      QCOM_GPI_DMA m
      RTC_DRV_QCOM_GLINK m
      QCOMTEE m
      POWER_SEQUENCING_PCIE_M2 m
      I2C_QCOM_CCI m
      MFD_QCOM_PM8008 m
      REGULATOR_QCOM_PM8008 m
      VIDEO_QCOM_CAMSS m
      VIDEO_HM1092 m
      VIDEO_OV02C10 m
      PHY_QCOM_MIPI_CSI2 m
      PINCTRL_SM8650_LPASS_LPI m
      CLK_GLYMUR_VIDEOCC m
      DRM_MSM m
      ATH12K m
      ATH12K_DEBUG y
      PHY_QCOM_QMP_COMBO m
      PHY_QCOM_QMP_PCIE_MULTIPHY m
      PHY_QCOM_M31_EUSB m
      QCOM_PMIC_GLINK m
      UCSI_PMIC_GLINK m
      HID_ASUS m
      DMABUF_HEAPS y
      DMABUF_HEAPS_SYSTEM y
      DMABUF_HEAPS_CMA y
      UDMABUF y
      V4L2_FLASH_LED_CLASS m
      LEDS_CLASS_FLASH m
      LEDS_QCOM_FLASH m
      VIDEO_QCOM_IRIS m
      POWERCAP y
      QCOM_SPEL m
      QCOM_CRYPTO_CORE m
      CRYPTO_DEV_QCE n
      PM_DEBUG y
      PM_SLEEP_DEBUG y
      USB_RTL8152 m
      USB_RTL8153_ECM m
      HIBERNATION y
      HIBERNATION_SNAPSHOT_DEV n
    '';

    extraMeta = {
      description = "Linux 7.4.0-rc4 (next-20261127) with the Zenbook A16 Glymur patch series";
      platforms = [ "aarch64-linux" ];
    };
  };
in
linuxPackagesFor kernel
