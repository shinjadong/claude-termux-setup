#!/data/data/com.termux/files/usr/bin/bash
set -e

echo "=========================================="
echo " Claude Code Termux Setup Installer"
echo "=========================================="
echo ""

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 루트 권한 확인
check_root() {
    if ! su -c "echo 'root ok'" > /dev/null 2>&1; then
        echo -e "${RED}[ERROR] 루트 권한이 필요합니다. Magisk가 설치되어 있는지 확인하세요.${NC}"
        exit 1
    fi
    echo -e "${GREEN}[OK] 루트 권한 확인됨${NC}"
}

# Magisk 모듈 설치
install_magisk_module() {
    echo ""
    echo -e "${YELLOW}[1/4] Magisk 모듈 설치 중...${NC}"

    MODULE_PATH="/data/adb/modules/termux_claude_setup"

    su -c "mkdir -p $MODULE_PATH"
    su -c "cp $(pwd)/magisk-modules/module.prop $MODULE_PATH/"
    su -c "cp $(pwd)/magisk-modules/service.sh $MODULE_PATH/"
    su -c "chmod 755 $MODULE_PATH/service.sh"

    echo -e "${GREEN}[OK] Magisk 모듈 설치 완료${NC}"
}

# 즉시 /tmp 마운트
mount_tmp() {
    echo ""
    echo -e "${YELLOW}[2/4] /tmp 디렉토리 설정 중...${NC}"

    su -c "mkdir -p /data/data/com.termux/files/usr/tmp/claude-tmp"
    su -c "chmod 777 /data/data/com.termux/files/usr/tmp/claude-tmp"

    # 이미 마운트되어 있는지 확인
    if mount | grep -q "/tmp"; then
        echo -e "${GREEN}[OK] /tmp 이미 마운트됨${NC}"
    else
        su -c "mount --bind /data/data/com.termux/files/usr/tmp/claude-tmp /tmp"
        echo -e "${GREEN}[OK] /tmp 마운트 완료${NC}"
    fi
}

# Claude 설정 복사
install_claude_config() {
    echo ""
    echo -e "${YELLOW}[3/4] Claude Code 설정 중...${NC}"

    # settings.local.json 복사
    mkdir -p ~/.claude
    cp $(pwd)/claude-config/settings.local.json ~/.claude/

    # 스킬 복사
    mkdir -p ~/.claude/commands
    cp $(pwd)/skills/*.md ~/.claude/commands/

    echo -e "${GREEN}[OK] Claude 설정 완료${NC}"
}

# Wrapper 스크립트 설치
install_wrapper() {
    echo ""
    echo -e "${YELLOW}[4/4] Wrapper 스크립트 설치 중...${NC}"

    mkdir -p ~/bin
    cp $(pwd)/scripts/claude-wrapper ~/bin/
    chmod +x ~/bin/claude-wrapper

    # alias 추가 (중복 방지)
    if ! grep -q 'alias cc=' ~/.bashrc 2>/dev/null; then
        echo 'alias cc="~/bin/claude-wrapper"' >> ~/.bashrc
    fi

    echo -e "${GREEN}[OK] Wrapper 설치 완료${NC}"
}

# 메인 실행
main() {
    check_root
    install_magisk_module
    mount_tmp
    install_claude_config
    install_wrapper

    echo ""
    echo "=========================================="
    echo -e "${GREEN} 설치 완료!${NC}"
    echo "=========================================="
    echo ""
    echo "사용법:"
    echo "  1. 터미널 재시작 또는: source ~/.bashrc"
    echo "  2. Claude Code 실행: cc"
    echo ""
    echo "커스텀 스킬:"
    echo "  /scan          - 환경 빠른 스캔"
    echo "  /investigate   - 멀티에이전트 조사"
    echo "  /deep-research - 심층 리서치"
    echo "  /fix-all       - 에러 자동 수정"
    echo ""
}

main "$@"
