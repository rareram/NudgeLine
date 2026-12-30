#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

# Xcode 및 개발자 도구 환경변수 자동 감지 및 보정
if [[ -z "${DEVELOPER_DIR:-}" || ! -d "${DEVELOPER_DIR}" || "${DEVELOPER_DIR}" == "/Library/Developer/CommandLineTools" ]]; then
    if [[ -d "/Applications/Xcode.app/Contents/Developer" ]]; then
        export DEVELOPER_DIR="/Applications/Xcode.app/Contents/Developer"
    elif [[ -d "/Library/Developer/CommandLineTools" ]]; then
        export DEVELOPER_DIR="/Library/Developer/CommandLineTools"
    elif command -v xcode-select >/dev/null 2>&1; then
        DETECTED_DIR="$(xcode-select -p 2>/dev/null || true)"
        if [[ -n "${DETECTED_DIR}" && -d "${DETECTED_DIR}" ]]; then
            export DEVELOPER_DIR="${DETECTED_DIR}"
        fi
    fi
fi

# CLT 독립 환경 빌드 시스템 및 SDK 보정
BUILD_SYSTEM_ARGS=()
if [[ ! -d "/Applications/Xcode.app" ]]; then
    BUILD_SYSTEM_ARGS+=(--build-system native)
    if [[ -z "${SDKROOT:-}" ]]; then
        if [[ -d "/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk" ]]; then
            export SDKROOT="/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk"
        elif [[ -d "/Library/Developer/CommandLineTools/SDKs/MacOSX26.sdk" ]]; then
            export SDKROOT="/Library/Developer/CommandLineTools/SDKs/MacOSX26.sdk"
        else
            DETECTED_SDK="$(xcrun --show-sdk-path 2>/dev/null || true)"
            if [[ -n "${DETECTED_SDK}" && -d "${DETECTED_SDK}" ]]; then
                export SDKROOT="${DETECTED_SDK}"
            fi
        fi
    fi
fi

echo "=== NudgeLine 빌드 시작 ==="

cd "${ROOT_DIR}"

CONFIGURATION="release"
BUILD_UNIVERSAL=false
IS_DEV=true
IS_MAS=false
NO_LAUNCH=false

for arg in "$@"; do
    case "${arg}" in
        --debug)
            CONFIGURATION="debug"
            ;;
        --no-launch)
            NO_LAUNCH=true
            ;;
        --mas|--appstore)
            IS_MAS=true
            IS_DEV=false
            ;;
        --universal|--release|--prod)
            IS_DEV=false
            if [[ "${arg}" == "--universal" ]]; then
                BUILD_UNIVERSAL=true
            fi
            ;;
    esac
done

if [[ "${IS_MAS}" == true ]]; then
    echo ">> [Mac App Store 모드] 샌드박스 배포 빌드 (NudgeLine, BUNDLE_ID: com.rareram.NudgeLine.mas, APP_STORE=1)..."
    SWIFT_FLAGS=(-Xswiftc -DAPP_STORE)
    APP_NAME="NudgeLine"
    BUNDLE_ID="com.rareram.NudgeLine.mas"
elif [[ "${IS_DEV}" == true ]]; then
    echo ">> [개발 모드] 로컬 개발 빌드 (NudgeLine (Dev), BUNDLE_ID: com.rareram.NudgeLine.dev)..."
    SWIFT_FLAGS=(-Xswiftc -DLOCAL_DEV)
    APP_NAME="NudgeLine (Dev)"
    BUNDLE_ID="com.rareram.NudgeLine.dev"
else
    echo ">> [릴리즈 모드] 정식 배포 빌드 (NudgeLine, BUNDLE_ID: com.rareram.NudgeLine)..."
    SWIFT_FLAGS=()
    APP_NAME="NudgeLine"
    BUNDLE_ID="com.rareram.NudgeLine"
fi

if [[ "${BUILD_UNIVERSAL}" == true ]]; then
    echo ">> 1. Swift Package Manager 유니버설 빌드 (arm64 + x86_64, ${CONFIGURATION})..."
    swift build ${BUILD_SYSTEM_ARGS[@]+"${BUILD_SYSTEM_ARGS[@]}"} -c "${CONFIGURATION}" ${SWIFT_FLAGS[@]+"${SWIFT_FLAGS[@]}"} --triple arm64-apple-macosx15.0
    swift build ${BUILD_SYSTEM_ARGS[@]+"${BUILD_SYSTEM_ARGS[@]}"} -c "${CONFIGURATION}" ${SWIFT_FLAGS[@]+"${SWIFT_FLAGS[@]}"} --triple x86_64-apple-macosx15.0
    
    mkdir -p "${ROOT_DIR}/.build/universal/${CONFIGURATION}"
    lipo -create \
        "${ROOT_DIR}/.build/arm64-apple-macosx/${CONFIGURATION}/NudgeLine" \
        "${ROOT_DIR}/.build/x86_64-apple-macosx/${CONFIGURATION}/NudgeLine" \
        -output "${ROOT_DIR}/.build/universal/${CONFIGURATION}/NudgeLine"
        
    BIN_PATH="${ROOT_DIR}/.build/universal/${CONFIGURATION}/NudgeLine"
else
    echo ">> 1. Swift Package Manager 빌드 (${CONFIGURATION})..."
    swift build ${BUILD_SYSTEM_ARGS[@]+"${BUILD_SYSTEM_ARGS[@]}"} -c "${CONFIGURATION}" ${SWIFT_FLAGS[@]+"${SWIFT_FLAGS[@]}"}
    BIN_PATH="${ROOT_DIR}/.build/${CONFIGURATION}/NudgeLine"
fi

APP_DIR="${ROOT_DIR}/build/${APP_NAME}.app"
CONTENTS_DIR="${APP_DIR}/Contents"
MACOS_DIR="${CONTENTS_DIR}/MacOS"
RESOURCES_DIR="${CONTENTS_DIR}/Resources"

echo ">> 2. 버전 및 빌드 번호 동기화 (version.json)..."
VERSION_FILE="${ROOT_DIR}/version.json"
if [[ -f "${VERSION_FILE}" ]]; then
    CURRENT_VERSION=$(osascript -l JavaScript -e "JSON.parse($.NSString.stringWithContentsOfFileEncodingError('${VERSION_FILE}', $.NSUTF8StringEncoding, null).js).version" 2>/dev/null || echo "0.1")
    CURRENT_BUILD=$(osascript -l JavaScript -e "JSON.parse($.NSString.stringWithContentsOfFileEncodingError('${VERSION_FILE}', $.NSUTF8StringEncoding, null).js).build" 2>/dev/null || echo "150")
    
    if [[ "${IS_DEV}" == true ]]; then
        TARGET_BUILD=$((CURRENT_BUILD + 1))
        cat << EOF > "${VERSION_FILE}"
{
  "version": "${CURRENT_VERSION}",
  "build": ${TARGET_BUILD}
}
EOF
        echo "   • Version: ${CURRENT_VERSION}"
        echo "   • Build: ${TARGET_BUILD} (개발 빌드 누적 증가)"
    else
        TARGET_BUILD="${CURRENT_BUILD}"
        echo "   • Version: ${CURRENT_VERSION}"
        echo "   • Build: ${TARGET_BUILD} (릴리즈 고정)"
    fi
else
    CURRENT_VERSION="0.1"
    TARGET_BUILD="1"
fi

echo ">> 3. App 번들 생성: ${APP_DIR}..."
rm -rf "${APP_DIR}"
mkdir -p "${MACOS_DIR}"
mkdir -p "${RESOURCES_DIR}"

cp "${BIN_PATH}" "${MACOS_DIR}/NudgeLine"
cp "${ROOT_DIR}/Resources/Info.plist" "${CONTENTS_DIR}/Info.plist"

/usr/libexec/PlistBuddy -c "Set :CFBundleName ${APP_NAME}" "${CONTENTS_DIR}/Info.plist" 2>/dev/null || \
/usr/libexec/PlistBuddy -c "Add :CFBundleName string ${APP_NAME}" "${CONTENTS_DIR}/Info.plist"

/usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName ${APP_NAME}" "${CONTENTS_DIR}/Info.plist" 2>/dev/null || \
/usr/libexec/PlistBuddy -c "Add :CFBundleDisplayName string ${APP_NAME}" "${CONTENTS_DIR}/Info.plist"

/usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier ${BUNDLE_ID}" "${CONTENTS_DIR}/Info.plist" 2>/dev/null || \
/usr/libexec/PlistBuddy -c "Add :CFBundleIdentifier string ${BUNDLE_ID}" "${CONTENTS_DIR}/Info.plist"

/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString ${CURRENT_VERSION}" "${CONTENTS_DIR}/Info.plist" 2>/dev/null || \
/usr/libexec/PlistBuddy -c "Add :CFBundleShortVersionString string ${CURRENT_VERSION}" "${CONTENTS_DIR}/Info.plist"

/usr/libexec/PlistBuddy -c "Set :CFBundleVersion ${TARGET_BUILD}" "${CONTENTS_DIR}/Info.plist" 2>/dev/null || \
/usr/libexec/PlistBuddy -c "Add :CFBundleVersion string ${TARGET_BUILD}" "${CONTENTS_DIR}/Info.plist"

# 아이콘 탑재 (DEV 모드 시 DEV 리본 배지 합성)
if [[ "${IS_DEV}" == true ]]; then
    DEV_ICNS="${ROOT_DIR}/build/AppIcon_Dev.icns"
    if [[ -f "${ROOT_DIR}/Resources/icon_1024.png" ]]; then
        echo ">> DEV 앱 아이콘 배지 합성 중..."
        mkdir -p "${ROOT_DIR}/build/icon_dev.iconset"
        swift "${ROOT_DIR}/scripts/generate_dev_icon.swift" "${ROOT_DIR}/Resources/icon_1024.png" "/tmp/icon_dev_1024.png"
        
        sips -z 16 16     "/tmp/icon_dev_1024.png" --out "${ROOT_DIR}/build/icon_dev.iconset/icon_16x16.png" >/dev/null
        sips -z 32 32     "/tmp/icon_dev_1024.png" --out "${ROOT_DIR}/build/icon_dev.iconset/icon_16x16@2x.png" >/dev/null
        sips -z 32 32     "/tmp/icon_dev_1024.png" --out "${ROOT_DIR}/build/icon_dev.iconset/icon_32x32.png" >/dev/null
        sips -z 64 64     "/tmp/icon_dev_1024.png" --out "${ROOT_DIR}/build/icon_dev.iconset/icon_32x32@2x.png" >/dev/null
        sips -z 128 128   "/tmp/icon_dev_1024.png" --out "${ROOT_DIR}/build/icon_dev.iconset/icon_128x128.png" >/dev/null
        sips -z 256 256   "/tmp/icon_dev_1024.png" --out "${ROOT_DIR}/build/icon_dev.iconset/icon_128x128@2x.png" >/dev/null
        sips -z 256 256   "/tmp/icon_dev_1024.png" --out "${ROOT_DIR}/build/icon_dev.iconset/icon_256x256.png" >/dev/null
        sips -z 512 512   "/tmp/icon_dev_1024.png" --out "${ROOT_DIR}/build/icon_dev.iconset/icon_256x256@2x.png" >/dev/null
        sips -z 512 512   "/tmp/icon_dev_1024.png" --out "${ROOT_DIR}/build/icon_dev.iconset/icon_512x512.png" >/dev/null
        sips -z 1024 1024 "/tmp/icon_dev_1024.png" --out "${ROOT_DIR}/build/icon_dev.iconset/icon_512x512@2x.png" >/dev/null
        
        iconutil -c icns "${ROOT_DIR}/build/icon_dev.iconset" -o "${DEV_ICNS}"
        rm -rf "${ROOT_DIR}/build/icon_dev.iconset" "/tmp/icon_dev_1024.png"
    fi
    if [[ -f "${DEV_ICNS}" ]]; then
        cp "${DEV_ICNS}" "${RESOURCES_DIR}/AppIcon.icns"
    elif [[ -f "${ROOT_DIR}/Resources/AppIcon.icns" ]]; then
        cp "${ROOT_DIR}/Resources/AppIcon.icns" "${RESOURCES_DIR}/AppIcon.icns"
    fi
else
    if [[ -f "${ROOT_DIR}/Resources/AppIcon.icns" ]]; then
        cp "${ROOT_DIR}/Resources/AppIcon.icns" "${RESOURCES_DIR}/AppIcon.icns"
    fi
fi

# 프라이버시 매니페스트(PrivacyInfo.xcprivacy) 탑재
if [[ -f "${ROOT_DIR}/Resources/PrivacyInfo.xcprivacy" ]]; then
    cp "${ROOT_DIR}/Resources/PrivacyInfo.xcprivacy" "${RESOURCES_DIR}/"
fi

# 다국어 InfoPlist.strings 및 lproj 리소스 번들 복사
for lproj in "${ROOT_DIR}/Resources/"*.lproj; do
    if [[ -d "${lproj}" ]]; then
        cp -R "${lproj}" "${RESOURCES_DIR}/"
    fi
done

# 내장 PNG 에셋(pets, effects, accessories) 번들 복사
if [[ -d "${ROOT_DIR}/Sources/NudgeLine/Resources/Assets" ]]; then
    rm -rf "${RESOURCES_DIR}/Assets"
    cp -R "${ROOT_DIR}/Sources/NudgeLine/Resources/Assets" "${RESOURCES_DIR}/Assets"
fi

# AppIntents 메타데이터(Metadata.appintents) 생성 — macOS 단축어 및 집중 모드 필터 노출 필수
APPINTENTS_PROCESSOR=""
APPINTENTS_TOOLCHAIN=""
for candidate_xcode in "/Applications/Xcode.app" "/Applications/Xcode-beta.app"; do
    candidate_tc="${candidate_xcode}/Contents/Developer/Toolchains/XcodeDefault.xctoolchain"
    if [[ -x "${candidate_tc}/usr/bin/appintentsmetadataprocessor" ]]; then
        APPINTENTS_PROCESSOR="${candidate_tc}/usr/bin/appintentsmetadataprocessor"
        APPINTENTS_TOOLCHAIN="${candidate_tc}"
        APPINTENTS_SDK="${candidate_xcode}/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk"
        break
    fi
done
if [[ -z "${APPINTENTS_PROCESSOR}" ]]; then
    FOUND_PROC="$(xcrun --find appintentsmetadataprocessor 2>/dev/null || true)"
    if [[ -n "${FOUND_PROC}" && -x "${FOUND_PROC}" ]]; then
        APPINTENTS_PROCESSOR="${FOUND_PROC}"
        APPINTENTS_TOOLCHAIN="$(cd "$(dirname "${FOUND_PROC}")/../.." && pwd)"
        APPINTENTS_SDK="${SDKROOT:-$(xcrun --show-sdk-path 2>/dev/null || true)}"
    fi
fi

if [[ -n "${APPINTENTS_PROCESSOR}" && -d "${APPINTENTS_SDK:-}" ]]; then
    echo ">> AppIntents 메타데이터(Metadata.appintents) 추출 중..."
    AI_TMP_DIR="$(mktemp -d)"
    cat << 'JSON' > "${AI_TMP_DIR}/protocols.json"
["AppIntent","AppEntity","AppEnum","AppShortcutsProvider","EntityQuery","SetFocusFilterIntent","DynamicOptionsProvider","IntentValueQuery","TransientEntity"]
JSON

    AI_PRIMARY="${ROOT_DIR}/Sources/NudgeLine/Services/NudgeLineShortcuts.swift"
    AI_OTHER_SOURCES=()
    while IFS= read -r src_file; do
        AI_OTHER_SOURCES+=("${src_file}")
    done < <(find "${ROOT_DIR}/Sources/NudgeLine" -name "*.swift" \
        ! -name "NudgeLineShortcuts.swift" \
        ! -name "*PetAsset.swift" \
        ! -name "*EffectAsset.swift" \
        ! -name "Localization+*.swift" | sort)

    "${APPINTENTS_TOOLCHAIN}/usr/bin/swiftc" \
        -frontend -typecheck \
        -primary-file "${AI_PRIMARY}" \
        "${AI_OTHER_SOURCES[@]}" \
        -module-name NudgeLine \
        -target arm64-apple-macosx15.0 \
        -sdk "${APPINTENTS_SDK}" \
        -emit-const-values-path "${AI_TMP_DIR}/NudgeLineShortcuts.swiftconstvalues" \
        -const-gather-protocols-file "${AI_TMP_DIR}/protocols.json" >/dev/null 2>&1 || true

    if [[ -s "${AI_TMP_DIR}/NudgeLineShortcuts.swiftconstvalues" ]]; then
        echo "${AI_PRIMARY}" > "${AI_TMP_DIR}/sources.txt"
        echo "${AI_TMP_DIR}/NudgeLineShortcuts.swiftconstvalues" > "${AI_TMP_DIR}/constvals.txt"
        "${APPINTENTS_PROCESSOR}" \
            --output "${RESOURCES_DIR}" \
            --toolchain-dir "${APPINTENTS_TOOLCHAIN}" \
            --module-name NudgeLine \
            --sdk-root "${APPINTENTS_SDK}" \
            --xcode-version 16A242d \
            --platform-family macOS \
            --deployment-target 15.0 \
            --target-triple arm64-apple-macosx15.0 \
            --source-file-list "${AI_TMP_DIR}/sources.txt" \
            --swift-const-vals-list "${AI_TMP_DIR}/constvals.txt" \
            --force >/dev/null 2>&1 && \
            echo "   • Metadata.appintents 번들링 완료" || \
            echo "   • 경고: appintentsmetadataprocessor 실행 실패 (단축어 메타데이터 생략)"
    else
        echo "   • 경고: .swiftconstvalues 생성 실패 (단축어 메타데이터 생략)"
    fi
    rm -rf "${AI_TMP_DIR}"
else
    echo "   • 안내: Xcode appintentsmetadataprocessor 미발견 (단축어 메타데이터 생략)"
fi

if [[ "${IS_MAS}" == true ]]; then
    # MAS 샌드박스에서는 NSAppleScript를 사용하지 않으므로 미사용 AppleEvents 권한 설명 제거
    /usr/libexec/PlistBuddy -c "Delete :NSAppleEventsUsageDescription" "${APP_DIR}/Contents/Info.plist" 2>/dev/null || true
    for strings_file in "${RESOURCES_DIR}/"*.lproj/InfoPlist.strings; do
        if [[ -f "${strings_file}" ]]; then
            sed -i '' '/"NSAppleEventsUsageDescription"/d' "${strings_file}"
        fi
    done

    ENTITLEMENTS_FILE="${ROOT_DIR}/Resources/NudgeLine.entitlements"
    if [[ -n "${CODESIGN_IDENTITY:-}" ]]; then
        echo ">> 4. Mac App Store 정식 코드 서명 적용 (${CODESIGN_IDENTITY})..."
        codesign --force --options runtime --timestamp --entitlements "${ENTITLEMENTS_FILE}" -s "${CODESIGN_IDENTITY}" "${MACOS_DIR}/NudgeLine"
        codesign --force --options runtime --timestamp --entitlements "${ENTITLEMENTS_FILE}" -s "${CODESIGN_IDENTITY}" "${APP_DIR}"
    else
        echo ">> 4. Mac App Store 샌드박스 Ad-hoc 서명 적용 (${ENTITLEMENTS_FILE})..."
        codesign --force --deep --entitlements "${ENTITLEMENTS_FILE}" -s - -r="designated => identifier \"${BUNDLE_ID}\"" "${APP_DIR}"
    fi
elif [[ -n "${CODESIGN_IDENTITY:-}" ]]; then
    DIRECT_ENTITLEMENTS="${ROOT_DIR}/Resources/NudgeLine-Direct.entitlements"
    echo ">> 4. Developer ID Hardened Runtime 코드 서명 적용 (${CODESIGN_IDENTITY})..."
    codesign --force --options runtime --timestamp --entitlements "${DIRECT_ENTITLEMENTS}" -s "${CODESIGN_IDENTITY}" "${MACOS_DIR}/NudgeLine"
    codesign --force --options runtime --timestamp --entitlements "${DIRECT_ENTITLEMENTS}" -s "${CODESIGN_IDENTITY}" "${APP_DIR}"
else
    echo ">> 4. Ad-hoc 코드 서명 적용 (안정적 식별자 지정)..."
    codesign --force --deep -s - -r="designated => identifier \"${BUNDLE_ID}\"" "${APP_DIR}"
fi

if [[ "${IS_DEV}" == true ]]; then
    /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "${APP_DIR}" 2>/dev/null || true
    echo ">> 5. LaunchServices 등록: ${APP_NAME} 런치패드/Spotlight 등록 완료"
fi

if [[ "${NO_LAUNCH}" == false ]]; then
    echo ">> 6. 기존 실행 중인 NudgeLine 프로세스 종료 및 재실행..."
    killall "NudgeLine" 2>/dev/null || true
    killall "NudgeLine (Dev)" 2>/dev/null || true
    pkill -x "NudgeLine" 2>/dev/null || true
    pkill -x "NudgeLine (Dev)" 2>/dev/null || true
    sleep 0.5

    echo ">> 7. 새로 빌드된 앱 실행: ${APP_DIR}..."
    open "${APP_DIR}"
else
    echo ">> 6. --no-launch 지정으로 자동 실행 생략"
fi

echo "=== 빌드 및 실행 완료 (${APP_NAME} v${CURRENT_VERSION} Build ${TARGET_BUILD}) ==="
echo "실행된 앱 경로: ${APP_DIR}"

