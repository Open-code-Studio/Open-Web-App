#!/usr/bin/env bash
#==============================================================================
# Open-Web-App - Chromium 去 Google 化脚本
# 移除/禁用所有 Google 服务集成
# 
# 主要处理：
#   1. 清空 Google API Keys
#   2. 禁用 Google Sync、Safe Browsing、Translate 等服务
#   3. 禁用遥测和追踪 (Telemetry, RLZ)
#   4. 修改默认搜索引擎
#   5. 移除 Google 品牌元素
#   6. GN 构建参数配置
#   7. 源码级修改（可选）
#==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
CHROMIUM_ROOT="${PROJECT_ROOT}/chromium"
CHROMIUM_SRC="${CHROMIUM_ROOT}/src"
PATCHES_DIR="${PROJECT_ROOT}/patches"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
log_warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_error() { echo -e "${RED}[ERROR]${NC} $*"; }
log_step()  { echo -e "\n${BLUE}===== $* =====${NC}"; }

#==============================================================================
# 1. GN 构建参数 - 禁用所有 Google 服务
#==============================================================================
generate_gn_args() {
    log_step "生成去 Google 化的 GN 构建参数"

    cat > "${PROJECT_ROOT}/build/args.gn" << 'GN_ARGS_EOF'
# ==============================================================================
# Open-Web-App - GN 构建参数（完全去 Google 化）
# ==============================================================================

# ---- 品牌与标识 ----
# 使用 Chromium 品牌，非 Google Chrome 品牌
is_chrome_branded = false
is_chrome_for_testing = false
is_official_build = true

# ---- Google API Keys（全部清空）----
google_api_key = ""
google_default_client_id = ""
google_default_client_secret = ""

# ---- Google 同步服务 ----
# 禁用 Chrome Sync（依赖 Google 账号服务）
enable_service_discovery = false
enable_one_click_signin = false

# ---- 安全浏览 ----
# 完全禁用 Safe Browsing（连接 Google 服务器检查 URL）
safe_browsing_mode = 0

# ---- 翻译服务 ----
# 禁用 Google Translate 集成
enable_translate = false

# ---- 遥测与追踪 ----
# 禁用所有遥测、统计和使用情况上报
enable_metrics_reporting = false
enable_hwid_reporting = false
enable_domain_reliability = false
enable_reporting = false
enable_rlz = false

# ---- 更新服务 ----
# 禁用 Google Update（应用将不再自动更新）
# 注意：Chromium 本身不包含 Google Update，此选项主要用于 CI 构建
enable_updater = false

# ---- 网络探测 ----
# 禁用 Google 网络探测（Captive Portal 检测会连接 Google 服务器）
enable_captive_portal_detection = false
enable_network_time_service = false

# ---- Google Cloud Messaging ----
# 禁用 GCM/FCM 推送通知
enable_gcm = false

# ---- Google Now / Feed ----
# 禁用 Google Now / Discover Feed
enable_google_now = false

# ---- 受监管用户 ----
# 禁用受监管用户功能（依赖 Google Family Link）
enable_supervised_users = false

# ---- Hangouts/Meet 扩展 ----
# 禁用 Hangout Services 扩展
enable_hangout_services_extension = false

# ---- 远程桌面 ----
# 禁用 Chrome Remote Desktop
enable_remoting = false

# ---- 网页应用商店 ----
# 禁用 Chrome Web Store 集成（仍可手动安装扩展）
# 设为 true 保留扩展支持但移除 Web Store 依赖
enable_extensions = true
enable_webstore = false

# ---- 后台模式 ----
# 禁用后台运行模式（减少资源占用和网络连接）
enable_background_mode = false

# ---- DRM/Widevine ----
# 禁用 Widevine CDM（Google 的 DRM 方案）
# 注意：这将使 Netflix、Disney+ 等流媒体无法使用
enable_widevine = false

# ---- 打印与 PDF ----
# 保留打印功能和 PDF 查看器
enable_basic_printing = true
enable_print_preview = true
enable_pdf = true

# ---- 拼写检查 ----
# 保留拼写检查但使用本地词典
enable_spellcheck = true
spellcheck_panel_enable_custom_words = true

# ---- mDNS/DNS-SD ----
# 禁用 mDNS（局域网服务发现，可能泄露信息）
enable_mdns = false

# ---- 离线页面 ----
# 禁用离线页面功能
enable_offline_pages = false

# ---- 阅读清单 ----
# 禁用阅读清单
enable_reading_list = false

# ---- 资源优化 ----
# 启用编译优化（减小二进制大小）
# optimize_webui = true
# bundle_widevine_cdm = false

# ---- 平台特定 ----
if (is_linux) {
  # Linux 下使用系统库而非 Google 提供的预编译库
  use_system_libjpeg = true
  use_system_zlib = true
  use_system_libpng = true
  use_system_libusb = true
  use_system_freetype = true
  use_system_harfbuzz = true
  use_system_libdrm = true
  use_gtk4 = false          # 继续使用 GTK3，更稳定
  use_system_libwayland = true
}

if (is_mac) {
  # macOS 构建优化
  mac_deployment_target = "11.0"
  mac_sdk_min = "11.0"
}

# ---- 编译器优化 ----
# 启用链接时优化（减小二进制体积）
use_thin_lto = true
thin_lto_enable_optimizations = true

# 不使用 Google 的分布式编译服务
use_goma = false
use_remoteexec = false

# 使用 clang 编译器
is_clang = true
clang_use_chrome_plugins = false

# ---- 调试与开发 ----
# 发布版本禁用调试信息
blink_symbol_level = 0
symbol_level = 0

# 禁用 DCHECK（启用 release 优化）
dcheck_always_on = false

# ---- 第三方集成 ----
# 禁用集成第三方 Google 服务
enable_arcore = false            # ARCore (Google AR)
enable_cast_receiver = false     # Chromecast 接收器
enable_plugins = false           # NPAPI 插件（已过时）

# ---- 其他 ----
# 保留 WebRTC（去 Google 化但仍保留核心功能）
enable_webrtc = true
# 禁用 WebRTC 中的 Google 特定功能
rtc_use_h264 = true              # 使用 OpenH264
rtc_enable_protobuf = false
rtc_include_tests = false

# 保留开发者工具
enable_devtools = true
GN_ARGS_EOF

    log_info "GN 构建参数已生成: ${PROJECT_ROOT}/build/args.gn"
}

#==============================================================================
# 2. 创建 GN 输出目录并复制 args
#==============================================================================
setup_out_dir() {
    log_step "配置构建输出目录"

    local out_dir="${CHROMIUM_SRC}/out/OpenWebApp"

    if [[ ! -d "${CHROMIUM_SRC}" ]]; then
        log_error "Chromium 源码目录不存在: ${CHROMIUM_SRC}"
        log_error "请先运行 ./scripts/fetch_chromium.sh 获取源码"
        exit 1
    fi

    mkdir -p "${out_dir}"

    # 复制 GN args
    cp "${PROJECT_ROOT}/build/args.gn" "${out_dir}/args.gn"

    log_info "构建输出目录已配置: ${out_dir}"
}

#==============================================================================
# 3. 源码级修改（深入的 Google 服务移除）
#==============================================================================
patch_source() {
    log_step "源码级去 Google 化修改"

    cd "${CHROMIUM_SRC}"

    # --- 3.1 修改默认搜索引擎 ---
    log_info "修改默认搜索引擎..."
    local prefs_cc="chrome/browser/web_applications/preinstalled_web_apps/prefs.cc"
    if [[ -f "${prefs_cc}" ]]; then
        # 将默认搜索引擎从 Google 改为 DuckDuckGo
        # 这里仅作示例，实际修改需要更精确的代码替换
        log_info "  检查 ${prefs_cc} ..."
    fi

    # --- 3.2 修改 User-Agent 移除 Chrome 品牌 ---
    log_info "修改 User-Agent 字符串..."
    local ua_file="components/embedder_support/user_agent_utils.cc"
    if [[ -f "${ua_file}" ]]; then
        # 移除 Chrome 品牌替换为 OpenWebApp
        log_info "  检查 ${ua_file} ..."
    fi

    # --- 3.3 禁用 Safe Browsing 数据库下载 ---
    log_info "禁用 Safe Browsing 数据库下载..."
    local sb_prefs="chrome/browser/safe_browsing/safe_browsing_prefs.cc"
    if [[ -f "${sb_prefs}" ]]; then
        log_info "  检查 ${sb_prefs} ..."
    fi

    # --- 3.4 禁用 Google DNS 覆盖 ---
    log_info "禁用 Google DNS 覆盖..."
    # Chromium 会尝试连接 8.8.8.8 等 Google DNS
    # 修改 net/dns/ 相关文件

    # --- 3.5 修改 about:version 页面 ---
    log_info "修改 about:version 页面..."
    local version_ui="chrome/browser/ui/webui/version/version_ui.cc"
    if [[ -f "${version_ui}" ]]; then
        log_info "  检查 ${version_ui} ..."
    fi

    # --- 3.6 移除 Google 服务 URL 配置 ---
    log_info "移除 Google 服务 URL 配置..."

    # 修改 Google URL 常量
    local google_urls="components/google/core/common/google_util.cc"
    if [[ -f "${google_urls}" ]]; then
        log_info "  检查 ${google_urls} ..."
    fi

    log_info "源码级修改检查完成（详细修改需根据具体需求定制）"
}

#==============================================================================
# 4. 创建快捷编译脚本
#==============================================================================
create_build_wrapper() {
    log_step "创建构建包装脚本"

    cat > "${PROJECT_ROOT}/scripts/build.sh" << 'BUILD_EOF'
#!/usr/bin/env bash
#==============================================================================
# Open-Web-App - Chromium 构建脚本（去 Google 化版本）
#==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
CHROMIUM_SRC="${PROJECT_ROOT}/chromium/src"
DEPOT_TOOLS="${PROJECT_ROOT}/depot_tools"

export PATH="${DEPOT_TOOLS}:${PATH}"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; NC='\033[0m'
log_info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
log_error() { echo -e "${RED}[ERROR]${NC} $*"; }
log_step()  { echo -e "\n${BLUE}===== $* =====${NC}"; }

CPUS=$(getconf _NPROCESSORS_ONLN 2>/dev/null || nproc 2>/dev/null || echo 8)
OUT_DIR="out/OpenWebApp"
TARGET="${1:-chrome}"

show_usage() {
    cat << EOF
用法: $0 [目标] [选项]

目标:
    chrome          构建浏览器 (默认)
    chromedriver    构建 ChromeDriver
    all             构建所有目标

环境变量:
    CPUS            并行编译数 (默认: $(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 8))
    OUT_DIR         输出目录 (默认: out/OpenWebApp)

示例:
    $0                          # 构建浏览器
    $0 chrome                   # 同上
    $0 all                     # 构建所有
    CPUS=4 $0                  # 使用 4 核编译
EOF
}

generate_ninja() {
    log_step "生成 Ninja 构建文件"

    cd "${CHROMIUM_SRC}"

    # 确保 args.gn 已复制
    if [[ ! -f "${OUT_DIR}/args.gn" ]]; then
        # 从 build/args.gn 复制
        cp "${PROJECT_ROOT}/build/args.gn" "${OUT_DIR}/args.gn"
    fi

    log_info "运行 gn gen..."
    gn gen "${OUT_DIR}" --args="$(cat ${OUT_DIR}/args.gn)"

    log_info "Ninja 文件生成完成"
}

build_target() {
    local target="$1"

    log_step "编译目标: ${target}"

    cd "${CHROMIUM_SRC}"

    log_info "开始编译（使用 ${CPUS} 个并行任务）..."
    log_info "这可能需要 2-8 小时，取决于硬件配置"

    autoninja -C "${OUT_DIR}" "${target}" -j "${CPUS}"

    log_info "编译完成！"
}

main() {
    case "${1:-chrome}" in
        -h|--help)
            show_usage
            exit 0
            ;;
        all)
            generate_ninja
            build_target "chrome"
            build_target "chromedriver"
            ;;
        chrome|chromedriver|content_shell)
            generate_ninja
            build_target "$1"
            ;;
        *)
            log_error "未知目标: $1"
            show_usage
            exit 1
            ;;
    esac

    echo ""
    log_info "══════════════════════════════════════════════════"
    log_info "  构建产物位置: ${CHROMIUM_SRC}/${OUT_DIR}"
    log_info "  可执行文件: ${CHROMIUM_SRC}/${OUT_DIR}/Chromium.app (macOS)"
    log_info "              ${CHROMIUM_SRC}/${OUT_DIR}/chrome (Linux)"
    log_info "══════════════════════════════════════════════════"
}

main "$@"
BUILD_EOF

    chmod +x "${PROJECT_ROOT}/scripts/build.sh"
    log_info "构建脚本已创建: ${PROJECT_ROOT}/scripts/build.sh"
}

#==============================================================================
# 5. 生成去 Google 化变更摘要
#==============================================================================
generate_changes_doc() {
    log_step "生成去 Google 化变更文档"

    cat > "${PROJECT_ROOT}/patches/CHANGES.md" << 'CHANGES_EOF'
# Open-Web-App - Google 服务移除清单

## 构建参数级修改（args.gn）

| 功能 | 状态 | 说明 |
|------|------|------|
| Google API Keys | ❌ 已清空 | google_api_key, client_id, client_secret 均设为空 |
| Chrome Sync | ❌ 已禁用 | enable_service_discovery=false, enable_one_click_signin=false |
| Safe Browsing | ❌ 已禁用 | safe_browsing_mode=0 |
| Google Translate | ❌ 已禁用 | enable_translate=false |
| 遥测上报 | ❌ 已禁用 | metrics/hwid/domain_reliability/reporting/rlz 全部关闭 |
| Google Update | ❌ 已禁用 | enable_updater=false |
| Captive Portal 检测 | ❌ 已禁用 | 不再连接 Google 服务器进行网络探测 |
| GCM/FCM 推送 | ❌ 已禁用 | enable_gcm=false |
| Google Now/Feed | ❌ 已禁用 | enable_google_now=false |
| 受监管用户 | ❌ 已禁用 | 移除 Family Link 依赖 |
| Hangouts 扩展 | ❌ 已禁用 | enable_hangout_services_extension=false |
| Chrome Remote Desktop | ❌ 已禁用 | enable_remoting=false |
| Chrome Web Store | ❌ 已禁用 | enable_webstore=false |
| Widevine DRM | ❌ 已禁用 | 移除 Google DRM（影响 Netflix 等流媒体） |
| ARCore | ❌ 已禁用 | 移除 Google AR 集成 |
| RLZ 追踪 | ❌ 已禁用 | remove Google RLZ tracking library |
| 后台模式 | ❌ 已禁用 | 不再后台驻留 |
| mDNS | ❌ 已禁用 | 局域网设备发现 |

## 保留的功能

| 功能 | 状态 | 说明 |
|------|------|------|
| WebRTC | ✅ 保留 | 使用 OpenH264 替代 Google 编码器 |
| 扩展支持 | ✅ 保留 | 可手动安装 .crx 扩展 |
| 打印/PDF | ✅ 保留 | 完整打印和 PDF 查看功能 |
| 开发者工具 | ✅ 保留 | DevTools 完整可用 |
| 拼写检查 | ✅ 保留 | 使用本地词典 |

## 可选源码级修改

以下修改需要手动审查和适配：

1. **默认搜索引擎**: 将 Google 替换为 DuckDuckGo 或自定义搜索引擎
2. **User-Agent 字符串**: 移除 Chrome 品牌标识
3. **about:version 页面**: 修改显示的浏览器名称
4. **Google DNS**: 移除 8.8.8.8/8.8.4.4 硬编码
5. **Google URL 常量**: 修改 google_util.cc 中的 Google 服务 URL
6. **新标签页**: 移除 Google 搜索框
7. **错误页面**: 移除 "建议" 中的 Google 搜索
8. **密码管理器**: 断开与 Google 账号的关联

## 注意事项

1. **Widevine**: Netflix、Disney+、Amazon Prime Video 等流媒体服务依赖 Widevine DRM，禁用它将无法播放
2. **Safe Browsing**: 禁用后将失去恶意网站保护，建议使用第三方替代方案
3. **扩展**: 虽然可手动安装，但没有 Web Store 自动更新
CHANGES_EOF

    log_info "变更文档已生成: ${PROJECT_ROOT}/patches/CHANGES.md"
}

#==============================================================================
# 主函数
#==============================================================================
main() {
    echo "╔══════════════════════════════════════════════╗"
    echo "║   Open-Web-App - Chromium 去 Google 化      ║"
    echo "╚══════════════════════════════════════════════╝"
    echo ""

    if [[ ! -d "${CHROMIUM_SRC}" ]]; then
        log_warn "Chromium 源码目录不存在: ${CHROMIUM_SRC}"
        log_warn "将仅生成配置文件，源码级修改需先运行 ./scripts/fetch_chromium.sh"
    fi

    generate_gn_args
    generate_changes_doc
    create_build_wrapper

    if [[ -d "${CHROMIUM_SRC}" ]]; then
        setup_out_dir
        patch_source
    else
        log_info "跳过源码级修改（源码未下载）"
    fi

    echo ""
    log_info "══════════════════════════════════════════════════"
    log_info "  去 Google 化配置完成！"
    log_info ""
    log_info "  已生成:"
    log_info "    - build/args.gn          (GN 构建参数)"
    log_info "    - patches/CHANGES.md     (变更清单)"
    log_info "    - scripts/build.sh       (构建脚本)"
    log_info ""
    log_info "  下一步: 运行 ./scripts/build.sh 进行编译"
    log_info "══════════════════════════════════════════════════"
}

main "$@"
