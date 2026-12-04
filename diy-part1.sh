#!/bin/bash
# diy-part1.sh: OpenWrt DIY script part 1 (Before Update feeds)

# 添加 Vantage 主题 + 仪表盘源码仓库（官方推荐 src-git feed 方式）
echo 'src-git vantage https://github.com/anothaDev/luci-theme-vantage.git' >> feeds.conf.default

echo "diy-part1.sh 执行完成：已添加 Vantage（已移除 Lucky、Tailscale）。"
