#!/usr/bin/env bash
# Mac App Store(MAS) CLI 아카이브 및 App Store Connect 직접 업로드 스크립트
# 사용법:
#   ./scripts/upload_mas.sh                 # 아카이브 생성 + App Store Connect 업로드
#   ./scripts/upload_mas.sh --archive-only  # 아카이브(.xcarchive) 생성 및 검증만 수행
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${ROOT_DIR}"

ARCHIVE_ONLY=false
for arg in "$@"; do
    case "${arg}" in
        --archive-only)
            ARCHIVE_ONLY=true
            ;;
    esac
done

# 정식 안정판 Xcode.app 우선 사용 (App Store Connect 제출 필수 요건)
if [[ -d "/Applications/Xcode.app/Contents/Developer" ]]; then
    export DEVELOPER_DIR="/Applications/Xcode.app/Contents/Developer"
else
    echo "오류: /Applications/Xcode.app 정식판이 설치되어 있지 않습니다. Mac App Store 업로드는 정식 Xcode가 필요합니다." >&2
    exit 1
fi

echo "============================================================"
echo " NudgeLine Mac App Store CLI 아카이브 및 업로드"
echo " - Xcode          : $(xcodebuild -version | tr '\n' ' ')"
echo " - Mode           : $([[ "${ARCHIVE_ONLY}" == true ]] && echo "archive-only" || echo "archive + upload")"
echo "============================================================"

# 1. 최신 소스 및 version.json 기준 NudgeLineMAS.xcodeproj 동기화
echo ""
echo ">> [1/3] NudgeLineMAS.xcodeproj 동기화..."
python3 "${ROOT_DIR}/scripts/generate_mas_xcodeproj.py"

ARCHIVE_PATH="${ROOT_DIR}/build/NudgeLineMAS.xcarchive"
EXPORT_PATH="${ROOT_DIR}/dist/mas"
rm -rf "${ARCHIVE_PATH}" "${EXPORT_PATH}"

# 2. Universal Release Archive 생성
echo ""
echo ">> [2/3] Universal Release Archive 생성 (${ARCHIVE_PATH})..."
xcodebuild \
    -project "${ROOT_DIR}/NudgeLineMAS/NudgeLineMAS.xcodeproj" \
    -scheme "NudgeLine" \
    -configuration Release \
    -destination "generic/platform=macOS" \
    -archivePath "${ARCHIVE_PATH}" \
    -allowProvisioningUpdates \
    archive

echo ">> 아카이브 번들 및 App Sandbox 권한 검증..."
codesign -dvvv --entitlements - "${ARCHIVE_PATH}/Products/Applications/NudgeLine.app" 2>&1 | grep -E "Identifier|Format|Authority|TeamIdentifier|app-sandbox|calendars|reminders|user-selected" || true

if [[ "${ARCHIVE_ONLY}" == true ]]; then
    echo ""
    echo "=== [--archive-only] MAS 아카이브 생성 완료: ${ARCHIVE_PATH} ==="
    exit 0
fi

# 3. App Store Connect 업로드
echo ""
echo ">> [3/3] App Store Connect 업로드 중..."
mkdir -p "${EXPORT_PATH}"
xcodebuild \
    -exportArchive \
    -archivePath "${ARCHIVE_PATH}" \
    -exportOptionsPlist "${ROOT_DIR}/NudgeLineMAS/ExportOptions.plist" \
    -exportPath "${EXPORT_PATH}" \
    -allowProvisioningUpdates

echo ""
echo "=== App Store Connect 업로드 완료 ==="
echo "App Store Connect(appstoreconnect.apple.com)에서 5~15분 뒤 빌드가 표시되면 심사를 제출하세요."
