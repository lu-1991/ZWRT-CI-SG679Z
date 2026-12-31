# SPDX-License-Identifier: GPL-2.0-only
#
# STAR (Fujian Star-net) SG679Z: ZX279133, 256 MiB Denali parallel NAND
# (Spansion 01:da:00:95:46, boot-mode=1), 512 MiB DDR.  OEM DTB reports
# "SG659 V1.0" / board_info_id 0x80003.
#
# Persistent nand-ubi layout (inherits Device/zte-xgpon-onu-nand-ubi):
# 12 MiB FIT kernel slot reclaiming OEM kernel0+kernel1 @ 0x00200000 while
# preserving OEM usercfg (9 MiB RO @ 0x00e00000), others and wlan (RO);
# 224 MiB shared dynamic UBI concatenated around the read-only OEM
# parameter-tags partition (0x0a700000).  Both &nand (boot-mode=1) and
# &spifc (boot-mode=3) partition twins are declared in the DTS.
# 1x 2.5G Realtek RTL8226 (MDIO1 PHY1) + 3x 1G internal GE PHYs,
# GN28L95 optical BOSA, MediaTek MT7916 Wi-Fi 6 DBDC (dual PCIe + 32 MiB
# WOE @ 0x93000000, factory EEPROM in read-only "wlan" 3 MiB partition).
# Wi-Fi driver/caldata packages mirror star_sg659hz (same MT7916 radio).

define Device/star_sg679z
  $(Device/zte-xgpon-onu-nand-ubi)
  DEVICE_VENDOR := STAR
  DEVICE_MODEL := SG679Z
  DEVICE_DTS := zx279133-star-sg679z
  KERNEL_SIZE := 12288k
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
