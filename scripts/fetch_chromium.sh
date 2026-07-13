#!/usr/bin/env bash
#==============================================================================
# Open-Web-App - Chromium 源码获取脚本
# 下载 Chromium 源码及相关依赖
#==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
CHROMIUM_ROOT="${PROJECT_ROOT}/chromium"

# Chromium 版本配置（使用稳定分支）
CHROMIUM_TAG="${CHROMIUM_TAG:-134.0.6998.165}"  # 可通过环境变量覆盖

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
log_warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_error() { echo -e "${RED}[ERROR]${NC} $*"; }
log_step()  { echo -e "\n${BLUE}===== $* =====${NC}"; }

check_dependencies() {
    log_step "检查系统依赖"

    local missing=()

    # 检查基础工具
    for cmd in git python3 curl; do
        if ! command -v "${cmd}" &> /dev/null; then
            missing+=("${cmd}")
        fi
    done

    # macOS 特有检查
    if [[ "$(uname)" == "Darwin" ]]; then
        # Xcode Command Line Tools
        if ! xcode-select -p &> /dev/null; then
            log_warn "未安装 Xcode Command Line Tools，请运行: xcode-select --install"
            missing+=("xcode-select")
        fi
    else
        # Linux 依赖
        log_info "Linux 系统，确保安装了: build-essential, gperf, bison, flex, libgtk-3-dev 等"
    fi

    if [[ ${#missing[@]} -gt 0 ]]; then
        log_error "缺少以下依赖: ${missing[*]}"
        exit 1
    fi

    log_info "所有基础依赖已满足"
}

install_depot_tools() {
    log_step "安装 depot_tools"

    local DEPOT_TOOLS_DIR="${PROJECT_ROOT}/depot_tools"

    if [[ -d "${DEPOT_TOOLS_DIR}" ]]; then
        log_info "depot_tools 已存在，更新中..."
        cd "${DEPOT_TOOLS_DIR}"
        git fetch origin main
        git reset --hard origin/main
    else
        log_info "克隆 depot_tools..."
        git clone --depth 1 https://chromium.googlesource.com/chromium/tools/depot_tools.git "${DEPOT_TOOLS_DIR}"
    fi

    export PATH="${DEPOT_TOOLS_DIR}:${PATH}"
    log_info "depot_tools 已就绪: ${DEPOT_TOOLS_DIR}"
}

fetch_chromium_source() {
    log_step "获取 Chromium 源码 (${CHROMIUM_TAG})"

    if [[ -d "${CHROMIUM_ROOT}/src" ]]; then
        log_warn "Chromium 源码目录已存在: ${CHROMIUM_ROOT}/src"
        echo -n "是否强制重新获取？[y/N]: "
        read -r answer
        if [[ "${answer,,}" != "y" ]]; then
            log_info "跳过源码获取"
            return
        fi
        rm -rf "${CHROMIUM_ROOT}"
    fi

    mkdir -p "${CHROMIUM_ROOT}"
    cd "${CHROMIUM_ROOT}"

    # 方法1：使用 fetch 工具获取完整源码（推荐）
    log_info "正在获取 Chromium 源码（这可能需要数小时，约 40GB+）..."
    log_info "如果中断，可以使用 `gclient sync` 继续"

    # fetch 命令获取完整 chromium 源码（不带 --no-history 获取完整历史，如需节省空间可加该参数）
    fetch --nohooks chromium

    cd src

    # 切换到指定版本标签
    log_info "切换到标签: ${CHROMIUM_TAG}"
    git fetch --tags
    git checkout "tags/${CHROMIUM_TAG}" -b "open-web-app-${CHROMIUM_TAG}"

    # 同步依赖
    log_info "同步第三方依赖 (gclient sync)..."
    gclient sync -D

    log_info "Chromium 源码获取完成！"
}

run_hooks() {
    log_step "运行安装钩子"

    cd "${CHROMIUM_ROOT}/src"

    log_info "运行 gclient runhooks..."
    gclient runhooks

    log_info "源码准备就绪！"
}

#==============================================================================
# Tarball 方式获取源码（推荐：~7GB 下载，速度更快更稳定）
#==============================================================================
fetch_chromium_tarball() {
    log_step "通过 Tarball 方式获取 Chromium 源码 (${CHROMIUM_TAG})"

    local tarball="chromium-${CHROMIUM_TAG}.tar.xz"
    local tarball_path="${CHROMIUM_ROOT}/${tarball}"

    # 多个可用的 GCS 端点（自动选择可用的）
    local urls=(
        "https://storage.googleapis.com/chromium-browser-official/${tarball}"
        "https://chromium-browser-official.storage.googleapis.com/${tarball}"
    )

    # 检查是否已有缓存
    if [[ -f "${tarball_path}" ]]; then
        local size
        size=$(stat -f%z "${tarball_path}" 2>/dev/null || stat -c%s "${tarball_path}" 2>/dev/null || echo 0)
        if [[ ${size} -gt 6000000000 ]]; then  # 大于 6GB 认为完整
            log_info "发现已下载的 tarball（${size} bytes），跳过下载"
            log_info "如需重新下载，请删除: ${tarball_path}"
        else
            log_warn "已存在不完整的 tarball（${size} bytes），将断点续传"
            download_tarball "${tarball_path}"
        fi
    else
        download_tarball "${tarball_path}"
    fi

    # 解压
    extract_tarball "${tarball_path}"
}

download_tarball() {
    local output="$1"
    local tarball="chromium-${CHROMIUM_TAG}.tar.xz"

    log_info "下载 tarball（约 7GB，预计 30-60 分钟）..."

    for base_url in "${urls[@]}"; do
        log_info "尝试: ${base_url}"
        
        # 测试端点是否可达
        if curl -sI --connect-timeout 10 "${base_url}" > /dev/null 2>&1; then
            log_info "端点可达，开始下载..."
            
            curl -L -C - --progress-bar -o "${output}" "${base_url}"
            
            local size
            size=$(stat -f%z "${output}" 2>/dev/null || stat -c%s "${output}" 2>/dev/null || echo 0)
            if [[ ${size} -gt 6000000000 ]]; then
                log_info "下载完成！（${size} bytes）"
                return 0
            else
                log_warn "下载可能不完整（${size} bytes），尝试备用端点..."
            fi
        else
            log_warn "端点不可达，尝试下一个..."
        fi
    done

    log_error "所有端点均下载失败"
    return 1
}

extract_tarball() {
    local tarball_path="$1"

    log_step "解压源码（约 20-30 分钟）"

    # 如果源码目录已存在则跳过
    if [[ -d "${CHROMIUM_ROOT}/src/chrome" ]]; then
        log_warn "源码目录已存在，跳过解压"
        return
    fi

    cd "${CHROMIUM_ROOT}"

    # 使用 pigz 加速解压（如果可用）
    if command -v pigz &> /dev/null; then
        log_info "使用 pigz 并行解压..."
        tar -I pigz -xf "${tarball_path}"
    else
        log_info "使用系统 tar 解压..."
        tar -xf "${tarball_path}"
    fi

    # Chromium tarball 解压后目录名通常为 chromium-${TAG}
    local extracted_dir
    extracted_dir=$(ls -d chromium-*/ 2>/dev/null | head -1)
    
    if [[ -n "${extracted_dir}" && ! -d "src" ]]; then
        mv "${extracted_dir}" src
        log_info "源码已解压到: ${CHROMIUM_ROOT}/src"
    elif [[ -d "src" ]]; then
        log_info "源码目录 src/ 已存在"
    fi
}

show_usage() {
    cat << EOF
用法: $0 [选项]

选项:
    -t, --tag TAG       指定 Chromium 版本标签 (默认: ${CHROMIUM_TAG})
    -m, --method METHOD 获取方式: tarball(推荐) 或 git (默认: tarball)
    -f, --force         强制重新获取源码
    -h, --help          显示帮助信息

示例:
    $0                                # tarball 方式（推荐）
    $0 --method git                   # git 方式（慢，不推荐）
    $0 -t 130.0.6723.91              # 指定版本

注意事项:
    - tarball 方式: 下载 ~7GB，解压后 ~40GB，推荐网络不稳定时使用
    - git 方式: 需要 depot_tools，下载 ~70GB，仅推荐高速网络使用
    - 构建需要额外 50-80GB 空间
EOF
}

main() {
    local method="tarball"

    # 解析命令行参数
    while [[ $# -gt 0 ]]; do
        case $1 in
            -t|--tag)
                CHROMIUM_TAG="$2"
                shift 2
                ;;
            -m|--method)
                method="$2"
                shift 2
                ;;
            -f|--force)
                FORCE_FETCH=true
                shift
                ;;
            -h|--help)
                show_usage
                exit 0
                ;;
            *)
                log_error "未知选项: $1"
                show_usage
                exit 1
                ;;
        esac
    done

    echo "╔══════════════════════════════════════════════╗"
    echo "║      Open-Web-App - Chromium 源码获取       ║"
    echo "╠══════════════════════════════════════════════╣"
    echo "║  目标版本: ${CHROMIUM_TAG}"
    echo "║  获取方式: ${method}"
    echo "║  项目根目录: ${PROJECT_ROOT}"
    echo "╚══════════════════════════════════════════════╝"
    echo ""

    check_dependencies

    case "${method}" in
        tarball)
            fetch_chromium_tarball
            ;;
        git)
            install_depot_tools
            fetch_chromium_source
            run_hooks
            ;;
        *)
            log_error "不支持的获取方式: ${method}，可选: tarball, git"
            exit 1
            ;;
    esac

    echo ""
    log_info "══════════════════════════════════════════════════"
    log_info "  Chromium 源码已准备就绪！"
    log_info "  源码位置: ${CHROMIUM_ROOT}/src"
    log_info "  下一步: 运行 ./scripts/degoogle.sh 去除 Google 服务"
    log_info "          然后运行 ./scripts/build.sh 进行编译"
    log_info "══════════════════════════════════════════════════"
}

main "$@"
