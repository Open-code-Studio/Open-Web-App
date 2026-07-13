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
