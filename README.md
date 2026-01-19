# Claude Code Termux Setup

Termux 환경에서 Claude Code를 최적화하여 사용하기 위한 설정 모음입니다.

## 주요 기능

- **멀티에이전트 지원**: `/tmp` bind mount로 Task 도구 병렬 실행 가능
- **옵시디언 연동**: Termux 홈 디렉토리를 옵시디언 vault로 사용
- **자동화 권한**: su, sudo 등 루트 명령어 사전 승인
- **커스텀 스킬**: 멀티에이전트 활용 slash commands

## 요구사항

- Android 기기 (루팅 필수)
- [Termux](https://f-droid.org/packages/com.termux/) (F-Droid 버전 권장)
- [Magisk](https://github.com/topjohnwu/Magisk)
- [Claude Code](https://claude.ai/claude-code) CLI

## 설치

### 1. 자동 설치 (권장)

```bash
git clone https://github.com/shinjadong/claude-termux-setup.git
cd claude-termux-setup
chmod +x install.sh
./install.sh
```

### 2. 수동 설치

#### Step 1: /tmp 접근 문제 해결

Termux는 SELinux 정책 때문에 `/tmp`에 접근할 수 없습니다. Magisk 모듈로 bind mount 설정:

```bash
# Magisk 모듈 설치
su -c "mkdir -p /data/adb/modules/termux_tmp_fix"
su -c "cp magisk-modules/module.prop /data/adb/modules/termux_tmp_fix/"
su -c "cp magisk-modules/service.sh /data/adb/modules/termux_tmp_fix/"
su -c "chmod 755 /data/adb/modules/termux_tmp_fix/service.sh"

# 즉시 적용 (재부팅 없이)
su -c "mkdir -p /data/data/com.termux/files/usr/tmp/claude-tmp"
su -c "chmod 777 /data/data/com.termux/files/usr/tmp/claude-tmp"
su -c "mount --bind /data/data/com.termux/files/usr/tmp/claude-tmp /tmp"
```

#### Step 2: Claude Code 권한 설정

```bash
cp claude-config/settings.local.json ~/.claude/
```

#### Step 3: 커스텀 스킬 설치

```bash
mkdir -p ~/.claude/commands
cp skills/*.md ~/.claude/commands/
```

#### Step 4: Wrapper 스크립트 설치

```bash
mkdir -p ~/bin
cp scripts/claude-wrapper ~/bin/
chmod +x ~/bin/claude-wrapper
echo 'alias cc="~/bin/claude-wrapper"' >> ~/.bashrc
source ~/.bashrc
```

## 디렉토리 구조

```
claude-termux-setup/
├── README.md
├── install.sh              # 자동 설치 스크립트
├── magisk-modules/
│   ├── module.prop         # Magisk 모듈 정보
│   └── service.sh          # 부팅 시 실행 스크립트
├── claude-config/
│   └── settings.local.json # Claude Code 권한 설정
├── scripts/
│   └── claude-wrapper      # TMPDIR 설정 wrapper
└── skills/
    ├── scan.md             # /scan - 환경 빠른 스캔
    ├── investigate.md      # /investigate - 멀티에이전트 조사
    ├── deep-research.md    # /deep-research - 심층 리서치
    └── fix-all.md          # /fix-all - 에러 자동 수정
```

## 커스텀 스킬

### /scan
현재 개발 환경을 빠르게 스캔합니다.
- 시스템 정보 (OS, 개발 도구 버전)
- 프로젝트 구조 분석
- Git 상태 확인

### /investigate [주제]
3개의 에이전트를 병렬로 실행하여 다각도로 조사합니다.
- 코드/구조 분석
- 문서/설정 분석
- 의존성/환경 분석

### /deep-research [주제]
웹 검색과 코드베이스 분석을 병렬로 수행합니다.
- 웹 검색 (Perplexity/WebSearch)
- GitHub 검색
- 로컬 코드 분석
- 공식 문서 분석

### /fix-all
프로젝트의 lint/type/test 에러를 자동으로 수정합니다.

## 옵시디언 연동 (선택)

Termux 홈 디렉토리를 옵시디언 vault로 사용하려면:

```bash
# service.sh에 이미 포함되어 있음
# 재부팅 후 옵시디언에서 /storage/emulated/0/TermuxHome 선택
```

## 문제 해결

### Task 도구 permission denied 에러

```bash
# /tmp bind mount 확인
mount | grep /tmp

# 안 되어 있으면 수동 실행
su -c "mount --bind /data/data/com.termux/files/usr/tmp/claude-tmp /tmp"
```

### 스킬이 인식되지 않음

Claude Code 재시작 필요. 스킬 파일은 시작 시 로드됩니다.

## 라이선스

MIT License

## 기여

이슈와 PR 환영합니다!
