#!/bin/bash
# diy-part2-closed-110m.sh: 闭源驱动版 110m 大分区 DIY script part 2

# ============ 110m 大分区机型注入（核心逻辑，必须保留） ============
DTS_SRC="${GITHUB_WORKSPACE:-..}/devices/ax6000-110m/mt7986a-xiaomi-redmi-router-ax6000-110m.dts"
MK_SRC="${GITHUB_WORKSPACE:-..}/devices/ax6000-110m/filogic-110m-device.mk"
cp "$DTS_SRC" target/linux/mediatek/dts/mt7986a-xiaomi-redmi-router-ax6000-110m.dts || { echo "110m DTS 注入失败"; exit 1; }
cat "$MK_SRC" >> target/linux/mediatek/image/filogic.mk || { echo "110m 机型定义注入失败"; exit 1; }
grep -q "xiaomi_redmi-router-ax6000-110m" target/linux/mediatek/image/filogic.mk || { echo "110m 机型定义未写入 filogic.mk"; exit 1; }
[ -f target/linux/mediatek/dts/mt7986a-xiaomi-redmi-router-ax6000-110m.dts ] || { echo "110m DTS 未就位"; exit 1; }
echo "110m 机型注入完成"

# 修改默认 IP、主机名
sed -i 's/192.168.1.1/192.168.2.1/g' package/base-files/files/bin/config_generate
sed -i 's/OpenWrt/Redmi-AX6000/g' package/base-files/files/bin/config_generate

# firewall4 FullCone 补丁适配检查
if grep -q "^PKG_SOURCE_DATE:=2026-11-08" package/network/config/firewall4/Makefile 2>/dev/null; then
  cp "${GITHUB_WORKSPACE:-..}/patches/001-firewall4-add-support-for-fullcone-nat.patch" package/network/config/firewall4/patches/001-firewall4-add-support-for-fullcone-nat.patch
  echo "已替换 firewall4 FullCone 补丁为适配新版（2026-11-08）的版本"
fi

# ==================== 注入你的定制配置（已移除原作者密码与拨号） ====================
mkdir -p package/base-files/files/etc/uci-defaults

cat << "EOF" > package/base-files/files/etc/uci-defaults/99-custom-settings
#!/bin/sh

# 1. 设置后台登录密码（按需修改，不需要可删除这两行，默认留空直接登录）
# echo -e "你的新密码\n你的新密码" | passwd root

# 2. 强制设置中文界面 + 上海时区
uci set luci.main.lang='zh_cn'
uci set system.@system[0].timezone='CST-8'
uci set system.@system[0].zonename='Asia/Shanghai'
uci commit luci
uci commit system

# 3. 重新加载系统配置使生效
/etc/init.d/system reload
/etc/init.d/uhttpd restart 2>/dev/null || true

echo "99-custom-settings 执行完成：中文界面与时区已就绪"
exit 0
EOF

# 给生成的脚本赋予执行权限
chmod +x package/base-files/files/etc/uci-defaults/99-custom-settings

echo "diy-part2-closed-110m.sh 执行完成：110m 机型与定制逻辑已就绪！"
