#!/usr/bin/env bash
# 외부 배포용(Direct/Homebrew) Release 빌드 -> Hardened Runtime 코드 서명 -> DMG 패키징/서명 -> Apple 공증(notarytool) -> 스테이플링(stapler) -> spctl 검증 통합 스크립트
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${ROOT_DIR}"

SIGN_IDENTITY="${CODESIGN_IDENTITY:-Developer ID Application: HEEJONG YANG (UKK72XM6LB)}"
NOTARY_PROFILE="${NOTARY_PROFILE:-notary-profile}"
BUILD_MODE="--release"
SKIP_NOTARIZE=false

for arg in "$@"; do
    case "${arg}" in
        --universal)
            BUILD_MODE="--universal"
            ;;
        --skip-notarize)
            SKIP_NOTARIZE=true
            ;;
    esac
done

echo "============================================================"
echo " NudgeLine 외부 배포 정식 서명 및 공증 파이프라인"
echo " - Sign Identity  : ${SIGN_IDENTITY}"
echo " - Notary Profile : ${NOTARY_PROFILE}"
echo " - Build Mode     : ${BUILD_MODE}"
echo "============================================================"

# 0. 인증서 존재 확인
if ! security find-identity -v -p codesigning | grep -Fq "${SIGN_IDENTITY}"; then
    echo "오류: 키체인에서 코드 서명 인증서를 찾을 수 없습니다: ${SIGN_IDENTITY}" >&2
    exit 1
fi

# 1. Release 빌드 및 Developer ID Hardened Runtime 코드 서명
echo ""
echo ">> [1/5] Release 빌드 및 Hardened Runtime 코드 서명..."
CODESIGN_IDENTITY="${SIGN_IDENTITY}" "${ROOT_DIR}/scripts/build_app.sh" "${BUILD_MODE}" --no-launch

APP_PATH="${ROOT_DIR}/build/NudgeLine.app"
echo ">> 앱 코드 서명 무결성 검증..."
codesign --verify --deep --strict --verbose=2 "${APP_PATH}"
codesign -dvv "${APP_PATH}" 2>&1 | grep -E "Authority|TeamIdentifier|Signature|Timestamp|flags=" || true

# 2. DMG 생성 및 코드 서명
echo ""
echo ">> [2/5] dist/NudgeLine.dmg 생성 및 코드 서명..."
mkdir -p "${ROOT_DIR}/dist"
DMG_PATH="${ROOT_DIR}/dist/NudgeLine.dmg"
BG_IMAGE="${ROOT_DIR}/Resources/dmg_background.png"
rm -f "${DMG_PATH}"

if command -v create-dmg >/dev/null 2>&1; then
    CREATE_DMG_ARGS=(
        --volname "NudgeLine"
        --window-pos 200 120
        --window-size 640 400
        --icon-size 180
        --icon "NudgeLine.app" 160 200
        --app-drop-link 480 200
        --hide-extension "NudgeLine.app"
        --no-internet-enable
    )
    [[ -f "${APP_PATH}/Contents/Resources/AppIcon.icns" ]] && CREATE_DMG_ARGS+=(--volicon "${APP_PATH}/Contents/Resources/AppIcon.icns")
    [[ -f "${BG_IMAGE}" ]] && CREATE_DMG_ARGS+=(--background "${BG_IMAGE}")
    create-dmg "${CREATE_DMG_ARGS[@]}" "${DMG_PATH}" "${APP_PATH}" || true
fi

if [[ ! -f "${DMG_PATH}" ]]; then
    TMP_DMG_DIR="$(mktemp -d /tmp/nudgeline_dmg.XXXXXX)"
    cp -R "${APP_PATH}" "${TMP_DMG_DIR}/"
    ln -s /Applications "${TMP_DMG_DIR}/Applications"
    if [[ -f "${BG_IMAGE}" ]]; then
        mkdir -p "${TMP_DMG_DIR}/.background"
        cp "${BG_IMAGE}" "${TMP_DMG_DIR}/.background/"
    fi
    hdiutil create -volname "NudgeLine" -srcfolder "${TMP_DMG_DIR}" -ov -format UDZO "${DMG_PATH}"
    rm -rf "${TMP_DMG_DIR}"
fi

codesign --force --timestamp -s "${SIGN_IDENTITY}" "${DMG_PATH}"
codesign --verify --verbose=2 "${DMG_PATH}"

if [[ "${SKIP_NOTARIZE}" == true ]]; then
    echo ""
    echo ">> [--skip-notarize] 공증 단계 생략. 서명된 DMG: ${DMG_PATH}"
    (cd "${ROOT_DIR}/dist" && shasum -a 256 "NudgeLine.dmg" > SHA256SUMS.txt)
    exit 0
fi

# 3. 키체인 공증 프로필 확인
echo ""
echo ">> [3/5] Apple 공증 프로필(${NOTARY_PROFILE}) 확인 및 제출..."
if ! xcrun notarytool history --keychain-profile "${NOTARY_PROFILE}" >/dev/null 2>&1; then
    cat << EOF
[안내] 키체인에 '${NOTARY_PROFILE}' 공증 프로필이 등록되어 있지 않습니다.
아래 명령을 터미널에서 실행해 Apple ID 및 앱 전용 암호를 등록한 뒤 이 스크립트를 다시 실행하세요:

  xcrun notarytool store-credentials "${NOTARY_PROFILE}" \\
    --apple-id "<APPLE_ID_EMAIL>" \\
    --team-id "UKK72XM6LB" \\
    --password "<APP_SPECIFIC_PASSWORD>"

EOF
    exit 2
fi

xcrun notarytool submit "${DMG_PATH}" --keychain-profile "${NOTARY_PROFILE}" --wait

# 4. 공증 티켓 스테이플링
echo ""
echo ">> [4/5] 공증 티켓 스테이플링(stapler)..."
xcrun stapler staple "${DMG_PATH}"
xcrun stapler validate "${DMG_PATH}"

# 5. Gatekeeper(spctl) 최종 검증 및 체크섬 생성
echo ""
echo ">> [5/5] Gatekeeper(spctl) 최종 검증 및 SHA256SUMS 갱신..."
spctl -a -t open --context context:primary-signature -v "${DMG_PATH}"

(cd "${ROOT_DIR}/dist" && shasum -a 256 "NudgeLine.dmg" > SHA256SUMS.txt)
echo ""
echo "=== 외부 배포 정식 서명 및 공증 완료 ==="
ls -lh "${DMG_PATH}" "${ROOT_DIR}/dist/SHA256SUMS.txt"
