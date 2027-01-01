# patches/

在此目录放置需要在编译前覆盖到上游源码的文件。

目录结构必须与上游源码树一致，例如：

```
patches/target/linux/zte/patches-7.3/0999-my-fix.patch
```

构建脚本会把这里的文件复制到拉取下来的 `openwrt/` 对应路径后再开始编译。
不需要额外补丁时保持本目录为空即可。

## 当前包含的覆盖文件

### `target/linux/zte/`（SG679Z / FG659Z 机型适配，drop-in）

上游 `fxfall/ZWRT` 没有 STAR SG679Z 与 Ruijie FG659Z，靠按相对路径注入的文件新增机型，无需改动上游源码树（上游 DTS Makefile 与 `image/Makefile` 均以 wildcard 自动拾取）。两机统一采用 SG659HZ 式 230 MiB 共享 UBI：`ubiconcat0` 6 MiB @0x800000 + `ubiconcat1` 140 MiB @0x1b00000 + `ubiconcat2` 84 MiB @0xaa00000，经 `mtd-concat` 组成 `label="ubi"` / `compatible="linux,ubi"`（0x0e600000，内含 `rootfs` + `rootfs_data`），与 ZWRT U-Boot `sg679z.h` / `fg659z.h` 的 ZWPT 及 `/flash-combo` 的 `has_concat` 分支一一对应。

- `files/arch/arm64/boot/dts/zte/zx279133-star-sg679z.dts`：SG679Z Linux DTS；`&nand` 并口（boot-mode=1，主路径）与 `&spifc`（boot-mode=3）双同源分区；11 个 LED、3 个按键、RTL8226@MDIO1、GN28L95 BOSA 按原厂 `stock_fdt.dts` 与 `sg679z.h` 核对；双 PCIe + MSI + WOE（32 MiB @0x93000000）挂 MT7916。
- `image/boards/community/star_sg679z.mk`：`Device/star_sg679z`，继承 `Device/zte-xgpon-onu-nand-ubi`，`KERNEL = kernel-bin | lzma | fit lzma ...`（6 MiB 槽需 LZMA FIT），`KERNEL_SIZE := 6144k`，追加 MT7916 无线与 `zte-wlan-caldata`。
- `files/arch/arm64/boot/dts/zte/zx279133-ruijie-fg659z.dts`：FG659Z Linux DTS；按原厂 DTB（“FG739 V1.0”，id 0x80005）与 ZWRT-PROBE 核对：Denali 并口 NAND 98:da:90:15、YT8821C@MDIO1 addr5 + ZX279201A、GN28L95 BOSA、13 个 LED、3 个按键（reset=gpio0.0 / wps=gpio1.7 / wlan=gpio2.3）、双 USB + 双 PCIe + WOE 挂 MT7916/MT7976DN。`outerphy-reset-gpio` 极性未实测，暂不主动拉复位。FTTR 按上游 `zx279133-zte-g7716v6.dts` 模板绑定：`&ssp0` 下 `ethernet-switch@0`（`zte,zx279201`、`zte,miniolt-enable`、`zte,fttr-i2c`）、p0-8/p0-9 位操作 `fttr_i2c`（释放 PWM1 与硬件 i2c1）、`&nppt` 切 companion 模式（0x0701 mini-olt + 0x0702 fttr0）、OEM `zx279201-reset-gpio`→gpio1.6；UX3326 复位与 BoB 型号仍待真机确认。
- `image/boards/community/ruijie_fg659z.mk`：`Device/ruijie_fg659z`，同样采用 LZMA FIT + `KERNEL_SIZE := 6144k` + `sysupgrade-tar | append-metadata`；默认编入 FTTR 套件（`kmod-zte-zx279201` / `zte-fttrd` / `luci-app-zte-fttr` / `luci-i18n-zte-fttr-zh-cn`），`configs/ruijie_fg659z.config` 同步开启。
- `base-files/lib/upgrade/platform.sh`：`star,sg679z|ruijie,fg659z` 共用 `zte_sg679z_check_image()` / `zte_sg679z_do_upgrade()`——校验 sysupgrade-tar 中裸 FIT kernel（`d00dfeed`）与 SquashFS root（`hsqs`），裸写 FIT 到 `kernel`，`ubiformat ubi` 后建 `rootfs` + `rootfs_data -m` 卷并流式写入 SquashFS，使 Web 后台与 sysupgrade 均可直接升级且配置持久保存。

### `package/utils/fwupdate/files/`

固件更新（fwupdate）插件的定制覆盖文件，仅在编译时 `fwupdate=true` 时才会生效，默认不参与编译：

- `fwupdate.uc`：只修改检查更新与机型/分支识别逻辑——默认指向本仓库 `lu-1991/ZWRT-CI`，按编译时写入的 `/etc/zwrt-profile`、`/etc/zwrt-ref` 精确匹配 Release tag `zwrt-<profile>-<ref>`，用构建时间戳比对 Release 资产名以判断是否有新版本；下载、校验、安装流程与上游保持一致。
- `fwupdate.config`：默认 `repo` / `ref` 配置，指向 `lu-1991/ZWRT-CI`。

说明：有线 WAN 相关问题（G7615 / ZX279132 的 WAN DHCP、端口角色同步、PPU 指令槽翻译）上游已通过 `next` 分支提交 `ce48c36` 修复，本仓库不再覆盖 `package/zte/zte-core/src/wan_ports.c`，直接使用上游源码即可。
