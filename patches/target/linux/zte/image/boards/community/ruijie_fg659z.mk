# SPDX-License-Identifier: GPL-2.0-only
#
# Ruijie FG659Z (ZX279133, 256 MiB Denali parallel NAND, 512 MiB DDR):
#  - OEM DTB "FG739 V1.0" / board_info_id 0x80005; ZWRT-PROBE confirms
#    Kioxia/Toshiba 98:da:90:15 parallel NAND, YT8821C @ MDIO1 addr 5,
#    ZX279201A (runtime-detected), MT7916 + MT7976DN Wi-Fi 6.
#  - Persistent layout follows the ZWRT U-Boot ZWPT contract (fg659z.h),
#    which /flash-combo actually flashes: kernel 6 MiB raw LZMA FIT @
#    0x00200000 + ubiconcat0/1/2 concatenated into a shared 230 MiB
#    "ubi" MTD (ubi0:rootfs + ubi0:rootfs_data), matching SG679Z.
#  - The 6 MiB kernel slot requires lzma FIT (gzip FIT does not fit);
#    KERNEL_SIZE = 6144k keeps the FIT under the partition budget.
#  - Wi-Fi driver/caldata packages mirror star_sg679z / star_sg659hz.
#  - FTTR is stock hardware (OEM olt_bob_type=0xf, br_fttr, UX3326 BoB);
#    bundle kmod-zte-zx279201 + zte-fttrd + luci-app-zte-fttr by default.

define Device/ruijie_fg659z
  $(Device/zte-xgpon-onu-nand-ubi)
  DEVICE_VENDOR := Ruijie
  DEVICE_MODEL := FG659Z
  DEVICE_DTS := zx279133-ruijie-fg659z
  KERNEL = kernel-bin | lzma | fit lzma $$(KDIR)/image-$$(firstword $$(DEVICE_DTS)).dtb
  KERNEL_SIZE := 6144k
  DEVICE_PACKAGES += \
	kmod-mt7915e \
	kmod-mt7916-firmware \
	kmod-zte-nnp-wed \
	zte-nnp-wed-diag \
	wpad-openssl \
	zte-wlan-caldata \
	kmod-zte-zx279201 \
	zte-fttrd \
	luci-app-zte-fttr \
	luci-i18n-zte-fttr-zh-cn \
	$(ZTE_WIFI_MESH_PACKAGES)
  SUPPORTED_DEVICES += ruijie,fg659z
endef
TARGET_DEVICES += ruijie_fg659z
