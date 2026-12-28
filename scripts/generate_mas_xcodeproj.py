#!/usr/bin/env python3
"""Generates NudgeLineMAS/NudgeLineMAS.xcodeproj for Mac App Store Archive & Upload
while keeping the root Package.swift 100% untouched.
"""

from __future__ import annotations

import hashlib
import json
import pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
MAS_DIR = ROOT / "NudgeLineMAS"
PROJ_DIR = MAS_DIR / "NudgeLineMAS.xcodeproj"
SOURCES_DIR = ROOT / "Sources" / "NudgeLine"
RESOURCES_DIR = ROOT / "Resources"


def make_id(seed: str) -> str:
    return hashlib.sha1(seed.encode("utf-8")).hexdigest()[:24].upper()


def read_version() -> tuple[str, str]:
    vf = ROOT / "version.json"
    if vf.is_file():
        data = json.loads(vf.read_text(encoding="utf-8"))
        return str(data.get("version", "0.6")), str(data.get("build", "1"))
    return "0.6", "1"


def main() -> None:
    marketing_version, build_number = read_version()
    swift_files = sorted(SOURCES_DIR.rglob("*.swift"))

    # Fixed deterministic IDs
    ID_PROJECT = make_id("project")
    ID_MAIN_GROUP = make_id("main_group")
    ID_SRC_GROUP = make_id("src_group")
    ID_RES_GROUP = make_id("res_group")
    ID_PROD_GROUP = make_id("prod_group")
    ID_APP_PRODUCT = make_id("app_product")
    ID_TARGET = make_id("target_nudgeline_mas")
    ID_PHASE_SOURCES = make_id("phase_sources")
    ID_PHASE_FRAMEWORKS = make_id("phase_frameworks")
    ID_PHASE_RESOURCES = make_id("phase_resources")
    ID_PHASE_LPROJ_SCRIPT = make_id("phase_lproj_script")
    ID_PROJ_CFG_LIST = make_id("proj_cfg_list")
    ID_TGT_CFG_LIST = make_id("tgt_cfg_list")
    ID_PROJ_DEBUG = make_id("proj_debug")
    ID_PROJ_RELEASE = make_id("proj_release")
    ID_TGT_DEBUG = make_id("tgt_debug")
    ID_TGT_RELEASE = make_id("tgt_release")

    file_refs: list[str] = []
    build_files: list[str] = []
    src_group_children: list[str] = []
    res_group_children: list[str] = []
    source_build_ids: list[str] = []
    resource_build_ids: list[str] = []

    # 1. Swift sources from ../Sources/NudgeLine
    for sf in swift_files:
        rel_from_mas = pathlib.Path("..") / sf.relative_to(ROOT)
        fid = make_id(f"file:{rel_from_mas.as_posix()}")
        bid = make_id(f"build:{rel_from_mas.as_posix()}")
        name = sf.name
        file_refs.append(
            f'\t\t{fid} /* {name} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; name = "{name}"; path = "{rel_from_mas.as_posix()}"; sourceTree = "<group>"; }};'
        )
        build_files.append(
            f'\t\t{bid} /* {name} in Sources */ = {{isa = PBXBuildFile; fileRef = {fid} /* {name} */; }};'
        )
        src_group_children.append(f'\t\t\t\t{fid} /* {name} */,')
        source_build_ids.append(f'\t\t\t\t{bid} /* {name} in Sources */,')

    # 2. Core resources (AppIcon.icns, PrivacyInfo.xcprivacy, Info-MAS.plist, NudgeLine.entitlements)
    static_resources = [
        ("AppIcon.icns", "../Resources/AppIcon.icns", "image.icns", True),
        ("PrivacyInfo.xcprivacy", "../Resources/PrivacyInfo.xcprivacy", "text.xml", True),
        ("Info-MAS.plist", "Info-MAS.plist", "text.plist.xml", False),
        ("NudgeLine.entitlements", "../Resources/NudgeLine.entitlements", "text.plist.entitlements", False),
    ]
    for name, rel_path, ftype, copy_to_bundle in static_resources:
        fid = make_id(f"res:{rel_path}")
        file_refs.append(
            f'\t\t{fid} /* {name} */ = {{isa = PBXFileReference; lastKnownFileType = {ftype}; name = "{name}"; path = "{rel_path}"; sourceTree = "<group>"; }};'
        )
        res_group_children.append(f'\t\t\t\t{fid} /* {name} */,')
        if copy_to_bundle:
            bid = make_id(f"resbuild:{rel_path}")
            build_files.append(
                f'\t\t{bid} /* {name} in Resources */ = {{isa = PBXBuildFile; fileRef = {fid} /* {name} */; }};'
            )
            resource_build_ids.append(f'\t\t\t\t{bid} /* {name} in Resources */,')

    # Product reference
    file_refs.append(
        f'\t\t{ID_APP_PRODUCT} /* NudgeLine.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = NudgeLine.app; sourceTree = BUILT_PRODUCTS_DIR; }};'
    )

    # Shell script phase to copy 10 *.lproj bundles (and strip NSAppleEventsUsageDescription for MAS)
    raw_lproj_script = """set -e
SRC_RES="${PROJECT_DIR}/../Resources"
DST_RES="${BUILT_PRODUCTS_DIR}/${UNLOCALIZED_RESOURCES_FOLDER_PATH}"
for lproj in "${SRC_RES}/"*.lproj; do
  if [ -d "${lproj}" ]; then
    base="$(basename "${lproj}")"
    rm -rf "${DST_RES}/${base}"
    cp -R "${lproj}" "${DST_RES}/${base}"
    if [ -f "${DST_RES}/${base}/InfoPlist.strings" ]; then
      grep -v NSAppleEventsUsageDescription "${DST_RES}/${base}/InfoPlist.strings" > "${DST_RES}/${base}/InfoPlist.strings.tmp" || true
      mv "${DST_RES}/${base}/InfoPlist.strings.tmp" "${DST_RES}/${base}/InfoPlist.strings"
    fi
  fi
done
SRC_ASSETS="${PROJECT_DIR}/../Sources/NudgeLine/Resources/Assets"
if [ -d "${SRC_ASSETS}" ]; then
  rm -rf "${DST_RES}/Assets"
  cp -R "${SRC_ASSETS}" "${DST_RES}/Assets"
fi
"""
    lproj_script = raw_lproj_script.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")

    pbxproj = f"""// !$*UTF8*$!
{{
\tarchiveVersion = 1;
\tclasses = {{
\t}};
\tobjectVersion = 56;
\tobjects = {{

/* Begin PBXBuildFile section */
{chr(10).join(build_files)}
/* End PBXBuildFile section */

/* Begin PBXFileReference section */
{chr(10).join(file_refs)}
/* End PBXFileReference section */

/* Begin PBXFrameworksBuildPhase section */
\t\t{ID_PHASE_FRAMEWORKS} /* Frameworks */ = {{
\t\t\tisa = PBXFrameworksBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
/* End PBXFrameworksBuildPhase section */

/* Begin PBXGroup section */
\t\t{ID_MAIN_GROUP} = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
\t\t\t\t{ID_SRC_GROUP} /* Sources */,
\t\t\t\t{ID_RES_GROUP} /* Resources */,
\t\t\t\t{ID_PROD_GROUP} /* Products */,
\t\t\t);
\t\t\tsourceTree = "<group>";
\t\t}};
\t\t{ID_SRC_GROUP} /* Sources */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
{chr(10).join(src_group_children)}
\t\t\t);
\t\t\tname = Sources;
\t\t\tsourceTree = "<group>";
\t\t}};
\t\t{ID_RES_GROUP} /* Resources */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
{chr(10).join(res_group_children)}
\t\t\t);
\t\t\tname = Resources;
\t\t\tsourceTree = "<group>";
\t\t}};
\t\t{ID_PROD_GROUP} /* Products */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
\t\t\t\t{ID_APP_PRODUCT} /* NudgeLine.app */,
\t\t\t);
\t\t\tname = Products;
\t\t\tsourceTree = "<group>";
\t\t}};
/* End PBXGroup section */

/* Begin PBXNativeTarget section */
\t\t{ID_TARGET} /* NudgeLine */ = {{
\t\t\tisa = PBXNativeTarget;
\t\t\tbuildConfigurationList = {ID_TGT_CFG_LIST} /* Build configuration list for PBXNativeTarget "NudgeLine" */;
\t\t\tbuildPhases = (
\t\t\t\t{ID_PHASE_SOURCES} /* Sources */,
\t\t\t\t{ID_PHASE_FRAMEWORKS} /* Frameworks */,
\t\t\t\t{ID_PHASE_RESOURCES} /* Resources */,
\t\t\t\t{ID_PHASE_LPROJ_SCRIPT} /* Copy Localized Resources */,
\t\t\t);
\t\t\tbuildRules = (
\t\t\t);
\t\t\tdependencies = (
\t\t\t);
\t\t\tname = NudgeLine;
\t\t\tproductName = NudgeLine;
\t\t\tproductReference = {ID_APP_PRODUCT} /* NudgeLine.app */;
\t\t\tproductType = "com.apple.product-type.application";
\t\t}};
/* End PBXNativeTarget section */

/* Begin PBXProject section */
\t\t{ID_PROJECT} /* Project object */ = {{
\t\t\tisa = PBXProject;
\t\t\tattributes = {{
\t\t\t\tBuildIndependentTargetsInParallel = 1;
\t\t\t\tLastSwiftUpdateCheck = 1600;
\t\t\t\tLastUpgradeCheck = 1600;
\t\t\t\tTargetAttributes = {{
\t\t\t\t\t{ID_TARGET} = {{
\t\t\t\t\t\tCreatedOnToolsVersion = 16.0;
\t\t\t\t\t}};
\t\t\t\t}};
\t\t\t}};
\t\t\tbuildConfigurationList = {ID_PROJ_CFG_LIST} /* Build configuration list for PBXProject "NudgeLineMAS" */;
\t\t\tcompatibilityVersion = "Xcode 15.0";
\t\t\tdevelopmentRegion = en;
\t\t\thasScannedForEncodings = 0;
\t\t\tknownRegions = (
\t\t\t\ten,
\t\t\t\tko,
\t\t\t\tja,
\t\t\t\t"zh-Hans",
\t\t\t\t"zh-Hant",
\t\t\t\tde,
\t\t\t\tes,
\t\t\t\tfr,
\t\t\t\tnl,
\t\t\t\tru,
\t\t\t);
\t\t\tmainGroup = {ID_MAIN_GROUP};
\t\t\tproductRefGroup = {ID_PROD_GROUP} /* Products */;
\t\t\tprojectDirPath = "";
\t\t\tprojectRoot = "";
\t\t\ttargets = (
\t\t\t\t{ID_TARGET} /* NudgeLine */,
\t\t\t);
\t\t}};
/* End PBXProject section */

/* Begin PBXResourcesBuildPhase section */
\t\t{ID_PHASE_RESOURCES} /* Resources */ = {{
\t\t\tisa = PBXResourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
{chr(10).join(resource_build_ids)}
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
/* End PBXResourcesBuildPhase section */

/* Begin PBXShellScriptBuildPhase section */
\t\t{ID_PHASE_LPROJ_SCRIPT} /* Copy Localized Resources */ = {{
\t\t\tisa = PBXShellScriptBuildPhase;
\t\t\talwaysOutOfDate = 1;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t);
\t\t\tinputFileListPaths = (
\t\t\t);
\t\t\tinputPaths = (
\t\t\t);
\t\t\tname = "Copy Localized Resources";
\t\t\toutputFileListPaths = (
\t\t\t);
\t\t\toutputPaths = (
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t\tshellPath = /bin/sh;
\t\t\tshellScript = "{lproj_script}";
\t\t}};
/* End PBXShellScriptBuildPhase section */

/* Begin PBXSourcesBuildPhase section */
\t\t{ID_PHASE_SOURCES} /* Sources */ = {{
\t\t\tisa = PBXSourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
{chr(10).join(source_build_ids)}
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
/* End PBXSourcesBuildPhase section */

/* Begin XCBuildConfiguration section */
\t\t{ID_PROJ_DEBUG} /* Debug */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {{
\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;
\t\t\t\tCLANG_ENABLE_MODULES = YES;
\t\t\t\tCOPY_PHASE_STRIP = NO;
\t\t\t\tDEBUG_INFORMATION_FORMAT = dwarf;
\t\t\t\tENABLE_TESTABILITY = YES;
\t\t\t\tMACOSX_DEPLOYMENT_TARGET = 15.0;
\t\t\t\tONLY_ACTIVE_ARCH = YES;
\t\t\t\tSDKROOT = macosx;
\t\t\t\tSWIFT_ACTIVE_COMPILATION_CONDITIONS = "DEBUG APP_STORE";
\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = "-Onone";
\t\t\t\tSWIFT_VERSION = 5.0;
\t\t\t}};
\t\t\tname = Debug;
\t\t}};
\t\t{ID_PROJ_RELEASE} /* Release */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {{
\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;
\t\t\t\tCLANG_ENABLE_MODULES = YES;
\t\t\t\tCOPY_PHASE_STRIP = NO;
\t\t\t\tDEBUG_INFORMATION_FORMAT = "dwarf-with-dsym";
\t\t\t\tENABLE_NS_ASSERTIONS = NO;
\t\t\t\tMACOSX_DEPLOYMENT_TARGET = 15.0;
\t\t\t\tSDKROOT = macosx;
\t\t\t\tSWIFT_ACTIVE_COMPILATION_CONDITIONS = "APP_STORE";
\t\t\t\tSWIFT_COMPILATION_MODE = wholemodule;
\t\t\t\tSWIFT_VERSION = 5.0;
\t\t\t}};
\t\t\tname = Release;
\t\t}};
\t\t{ID_TGT_DEBUG} /* Debug */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {{
\t\t\t\tCODE_SIGN_ENTITLEMENTS = "../Resources/NudgeLine.entitlements";
\t\t\t\tCODE_SIGN_IDENTITY = "Apple Development";
\t\t\t\tCODE_SIGN_STYLE = Automatic;
\t\t\t\tCOMBINE_HIDPI_IMAGES = YES;
\t\t\t\tCURRENT_PROJECT_VERSION = {build_number};
\t\t\t\tDEVELOPMENT_TEAM = UKK72XM6LB;
\t\t\t\tENABLE_APP_SANDBOX = YES;
\t\t\t\tENABLE_HARDENED_RUNTIME = YES;
\t\t\t\tGENERATE_INFOPLIST_FILE = NO;
\t\t\t\tINFOPLIST_FILE = "Info-MAS.plist";
\t\t\t\tMARKETING_VERSION = {marketing_version};
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.rareram.NudgeLine.mas;
\t\t\t\tPRODUCT_NAME = NudgeLine;
\t\t\t\tSWIFT_EMIT_LOC_STRINGS = NO;
\t\t\t}};
\t\t\tname = Debug;
\t\t}};
\t\t{ID_TGT_RELEASE} /* Release */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {{
\t\t\t\tCODE_SIGN_ENTITLEMENTS = "../Resources/NudgeLine.entitlements";
\t\t\t\tCODE_SIGN_IDENTITY = "Apple Development";
\t\t\t\tCODE_SIGN_STYLE = Automatic;
\t\t\t\tCOMBINE_HIDPI_IMAGES = YES;
\t\t\t\tCURRENT_PROJECT_VERSION = {build_number};
\t\t\t\tDEVELOPMENT_TEAM = UKK72XM6LB;
\t\t\t\tENABLE_APP_SANDBOX = YES;
\t\t\t\tENABLE_HARDENED_RUNTIME = YES;
\t\t\t\tGENERATE_INFOPLIST_FILE = NO;
\t\t\t\tINFOPLIST_FILE = "Info-MAS.plist";
\t\t\t\tMARKETING_VERSION = {marketing_version};
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.rareram.NudgeLine.mas;
\t\t\t\tPRODUCT_NAME = NudgeLine;
\t\t\t\tSWIFT_EMIT_LOC_STRINGS = NO;
\t\t\t}};
\t\t\tname = Release;
\t\t}};
/* End XCBuildConfiguration section */

/* Begin XCConfigurationList section */
\t\t{ID_PROJ_CFG_LIST} /* Build configuration list for PBXProject "NudgeLineMAS" */ = {{
\t\t\tisa = XCConfigurationList;
\t\t\tbuildConfigurations = (
\t\t\t\t{ID_PROJ_DEBUG} /* Debug */,
\t\t\t\t{ID_PROJ_RELEASE} /* Release */,
\t\t\t);
\t\t\tdefaultConfigurationIsVisible = 0;
\t\t\tdefaultConfigurationName = Release;
\t\t}};
\t\t{ID_TGT_CFG_LIST} /* Build configuration list for PBXNativeTarget "NudgeLine" */ = {{
\t\t\tisa = XCConfigurationList;
\t\t\tbuildConfigurations = (
\t\t\t\t{ID_TGT_DEBUG} /* Debug */,
\t\t\t\t{ID_TGT_RELEASE} /* Release */,
\t\t\t);
\t\t\tdefaultConfigurationIsVisible = 0;
\t\t\tdefaultConfigurationName = Release;
\t\t}};
/* End XCConfigurationList section */
\t}};
\trootObject = {ID_PROJECT} /* Project object */;
}}
"""

    PROJ_DIR.mkdir(parents=True, exist_ok=True)
    (PROJ_DIR / "project.pbxproj").write_text(pbxproj, encoding="utf-8")

    # Shared Scheme 생성 (Xcode GUI / xcodebuild archive -scheme NudgeLine 즉시 사용 가능)
    scheme_dir = PROJ_DIR / "xcshareddata" / "xcschemes"
    scheme_dir.mkdir(parents=True, exist_ok=True)
    scheme_xml = f"""<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "1600"
   version = "1.7">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "YES"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{ID_TARGET}"
               BuildableName = "NudgeLine.app"
               BlueprintName = "NudgeLine"
               ReferencedContainer = "container:NudgeLineMAS.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <LaunchAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      launchStyle = "0"
      useCustomWorkingDirectory = "NO"
      ignoresPersistentStateOnLaunch = "NO"
      debugDocumentVersioning = "YES"
      debugServiceExtension = "internal"
      allowLocationSimulation = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{ID_TARGET}"
            BuildableName = "NudgeLine.app"
            BlueprintName = "NudgeLine"
            ReferencedContainer = "container:NudgeLineMAS.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
   <ArchiveAction
      buildConfiguration = "Release"
      revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
"""
    (scheme_dir / "NudgeLine.xcscheme").write_text(scheme_xml, encoding="utf-8")
    print(f"Generated {PROJ_DIR} + NudgeLine.xcscheme ({len(swift_files)} Swift files, v{marketing_version} build {build_number})")


if __name__ == "__main__":
    main()
