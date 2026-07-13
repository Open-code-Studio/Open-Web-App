# Open-Web-App 项目

**项目目标**: 基于 Chromium 源码构建完全移除 Google 服务的独立浏览器内核。

**许可证**: GPLv3

## 关键文件

- `scripts/fetch_chromium.sh` - 获取 Chromium 源码（40GB+）
- `scripts/degoogle.sh` - 去 Google 化配置，生成 GN 构建参数
- `scripts/build.sh` - 编译脚本（autoninja）
- `build/args.gn` - GN 构建参数（禁用 25+ 项 Google 服务）
- `patches/CHANGES.md` - 去 Google 化变更清单

## 去 Google 化范围

禁用了: Google API Keys, Sync, Safe Browsing, Translate, 遥测/RLZ, Update, Captive Portal, GCM, Google Now, 受监管用户, Hangouts, Remote Desktop, Web Store, Widevine DRM, ARCore, 后台模式, mDNS

保留了: WebRTC, 扩展支持, 打印/PDF, DevTools, 拼写检查

## 构建方式

1. `./scripts/fetch_chromium.sh` - 获取源码
2. `./scripts/degoogle.sh` - 去 Google 化
3. `./scripts/build.sh chrome` - 编译
