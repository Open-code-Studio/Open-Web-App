# Open-Web-App — 超级 Chromium 内核

基于 Chromium 源码构建，**完全移除 Google 服务**的独立浏览器内核。

## 与普通 Chromium 的区别

| 对比项 | Chromium | Google Chrome | **Open-Web-App** |
|--------|----------|--------------|------------------|
| Google Sync | 可选 | ✅ | ❌ 完全移除 |
| Safe Browsing | 可选 | ✅ | ❌ 完全移除 |
| Google Translate | 可选 | ✅ | ❌ 完全移除 |
| 遥测/追踪 | 部分 | ✅ | ❌ 全部禁用 |
| Google API Keys | 空/可选 | 内置 | ❌ 全部清空 |
| Widevine DRM | 可选 | ✅ | ❌ 完全移除 |
| Chrome Web Store | 可选 | ✅ | ❌ 完全移除 |
| 后台模式 | 默认 | ✅ | ❌ 禁用 |
| RLZ 追踪 | ❌ | ✅ | ❌ 禁用 |
| Captive Portal | 默认 | ✅(Google) | ❌ 禁用 |

## 快速开始

### 1. 系统要求

- **磁盘空间**: 至少 150GB 空闲空间（源码 ~40GB，构建 ~80GB）
- **内存**: 建议 16GB+ RAM
- **操作系统**: macOS 11+ / Linux (Ubuntu 20.04+)
- **网络**: 稳定宽带连接（下载量大）

### 2. 获取 Chromium 源码

```bash
# 使用默认版本
./scripts/fetch_chromium.sh

# 或指定版本
./scripts/fetch_chromium.sh -t 132.0.6834.83
```

> ⚠️ 源码下载约 40GB+，首次可能需要 2-4 小时。

### 3. 去 Google 化

```bash
./scripts/degoogle.sh
```

该脚本会：
- 清空所有 Google API Keys
- 禁用 Safe Browsing、Sync、Translate 等服务
- 关闭所有遥测和追踪
- 生成优化的 GN 构建参数

### 4. 编译

```bash
# 构建浏览器
./scripts/build.sh chrome

# 构建所有目标
./scripts/build.sh all

# 使用更多 CPU 核心加速
CPUS=16 ./scripts/build.sh chrome
```

> ⚠️ 首次编译需 2-8 小时。

## 目录结构

```
Open-Web-App/
├── README.md                    # 项目说明
├── LICENSE                      # GPLv3 许可证
├── scripts/
│   ├── fetch_chromium.sh        # 源码获取脚本
│   ├── degoogle.sh              # 去 Google 化脚本
│   └── build.sh                 # 编译脚本
├── build/
│   └── args.gn                  # GN 构建参数
├── patches/
│   └── CHANGES.md               # 去 Google 化变更清单
├── chromium/                    # Chromium 源码（fetch 后生成）
│   └── src/
│       └── out/
│           └── OpenWebApp/      # 构建产物
└── depot_tools/                 # Google depot_tools（fetch 后生成）
```

## 许可证

GNU General Public License v3.0
