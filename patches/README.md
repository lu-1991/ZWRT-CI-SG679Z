# patches/

在此目录放置需要在编译前覆盖到上游源码的文件。

目录结构必须与上游源码树一致，例如：

```
patches/target/linux/zte/patches-7.3/0999-my-fix.patch
```

构建脚本会把这里的文件复制到拉取下来的 `openwrt/` 对应路径后再开始编译。
不需要额外补丁时保持本目录为空即可。

## 当前包含的覆盖文件

### `target/linux/zte/`（SG679Z 机型适配，drop-in）

上游 `fxfall/ZWRT` 没有 STAR SG679Z，靠两份按相对路径注入的文件新增机型，无需改动上游源码树（上游 DTS Makefile 与 `image/Makefile` 均以 wildcard 自动拾取）：

- `files/arch/arm64/boot/dts/zte/zx279133-star-sg679z.dts`：SG679Z 的 Linux DTS，沿用 SG651H 式原厂分区（12 MiB FIT kernel @ 0x200000、224 MiB 拼接 UBI 绕过只读 parameter tags@0xa700000），同时声明 `&nand` 并口（boot-mode=1，主路径）与 `&spifc`（boot-mode=3）两份同源分区；11 个 LED、3 个按键、RTL8226@MDIO1、GN28L95 BOSA 均已按原厂 `stock_fdt.dts` 与 ZWRT U-Boot `sg679z.h` 核对；无线对标 SG659HZ，启用双 PCIe + MSI + WOE（32 MiB @ 0x93000000）挂 MT7916。
- `image/boards/community/star_sg679z.mk`：`Device/star_sg679z`，继承 `Device/zte-xgpon-onu-nand-ubi`，`KERNEL_SIZE := 12288k`，`DEVICE_DTS := zx279133-star-sg679z`，追加 MT7916 无线与 `zte-wlan-caldata` 包（从只读 wlan 分区提取 EEPROM）。

### `package/utils/fwupdate/files/`

固件更新（fwupdate）插件的定制覆盖文件，仅在编译时 `fwupdate=true` 时才会生效，默认不参与编译：

- `fwupdate.uc`：只修改检查更新与机型/分支识别逻辑——默认指向本仓库 `lu-1991/ZWRT-CI`，按编译时写入的 `/etc/zwrt-profile`、`/etc/zwrt-ref` 精确匹配 Release tag `zwrt-<profile>-<ref>`，用构建时间戳比对 Release 资产名以判断是否有新版本；下载、校验、安装流程与上游保持一致。
- `fwupdate.config`：默认 `repo` / `ref` 配置，指向 `lu-1991/ZWRT-CI`。

说明：有线 WAN 相关问题（G7615 / ZX279132 的 WAN DHCP、端口角色同步、PPU 指令槽翻译）上游已通过 `next` 分支提交 `ce48c36` 修复，本仓库不再覆盖 `package/zte/zte-core/src/wan_ports.c`，直接使用上游源码即可。
