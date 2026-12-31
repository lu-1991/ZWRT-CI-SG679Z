# SPDX-License-Identifier: GPL-2.0-only
#
# STAR (Fujian Star-net) SG679Z: ZX279133, 256 MiB Denali parallel NAND
# (Spansion 01:da:00:95:46, boot-mode=1), 512 MiB DDR.  OEM DTB reports
# "SG659 V1.0" / board_info_id 0x80003.
#
# Persistent layout follows the ZWRT U-Boot ZWPT contract (sg679z.h), which
# the WebUI recovery /flash-combo actually flashes to: kernel 6 MiB FIT
# @ 0x00200000 (kernel1 6 MiB spare), usercfg 9 MiB RO, rootfs 54 MiB UBI
# @ 0x01b00000 (SquashFS wrapped as rootfs volume), rootfs1 54 MiB spare;
# parameter tags / wlan / framework0+1 / GN25L95_datas stay read-only.
# Both &nand (boot-mode=1) and &spifc (boot-mode=3) partition twins are
# declared in the DTS.
# 1x 2.5G Realtek RTL8226 (MDIO1 PHY1) + 3x 1G internal GE PHYs,
# GN28L95 optical BOSA, MediaTek MT7916 Wi-Fi 6 DBDC (dual PCIe + 32 MiB
# WOE @ 0x93000000, factory EEPROM in read-only "wlan" 3 MiB partition).
# Wi-Fi driver/caldata packages mirror star_sg659hz (same MT7916 radio).
#
# The ZWPT kernel slot is only 6 MiB: the default gzip FIT (~7413 KiB) exceeds
# KERNEL_SIZE and aborts sysupgrade.bin packaging.  Follow star_sg659hz and use
# lzma FIT (ZWRT U-Boot stage_kernel_safe() supports both gzip and lzma).

define Device/star_sg679z
  $(Device/zte-xgpon-onu-nand-ubi)
  DEVICE_VENDOR := STAR
  DEVICE_MODEL := SG679Z
  DEVICE_DTS := zx279133-star-sg679z
  KERNEL = kernel-bin | lzma | fit lzma $$(KDIR)/image-$$(firstword $$(DEVICE_DTS)).dtb
  KERNEL_SIZE := 6144k
  DEVICE_PACKAGES += \
	kmod-mt7915e \
	kmod-mt7916-firmware \
	kmod-zte-nnp-wed \
	zte-nnp-wed-diag \
	wpad-openssl \
	zte-wlan-caldata \
	$(ZTE_WIFI_MESH_PACKAGES)
  SUPPORTED_DEVICES += star,sg679z
endef
TARGET_DEVICES += star_sg679z
