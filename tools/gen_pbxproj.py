#!/usr/bin/env python3
"""Regenerate ZekunKit.xcodeproj/project.pbxproj from the files on disk.

Keeps the original target skeleton (app + UI test bundle, CocoaPods integration)
but rebuilds every file reference, group, and compile list.
"""
import hashlib
import os
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PROJECT_NAME = "ZekunKit"
APP_TARGET = "ZekunDemo"
TEST_TARGET = "ZekunDemoUITests"


def uid(seed: str) -> str:
    """Deterministic 24-char hex id, so regenerating is stable."""
    return hashlib.md5(seed.encode("utf-8")).hexdigest()[:24].upper()


def objc_files(top: str):
    return sorted(
        p for p in (ROOT / top).rglob("*")
        if p.suffix in (".m", ".h", ".pch")
    )


# A CocoaPods build normally produces a workspace; the .xcodeproj itself only
# needs the Check-Manifest and Embed-Frameworks phases to be present.
PODS_APP = f"Pods-{APP_TARGET}"

lines = []
w = lines.append

# ---------------------------------------------------------------- file refs
app_files = objc_files("ZekunDemo")
test_files = objc_files("ZekunDemoUITests")

ref = {}           # relative posix path -> id
build = {}         # relative posix path -> build file id

for p in app_files + test_files:
    rel = p.relative_to(ROOT).as_posix()
    ref[rel] = uid("ref:" + rel)
    if p.suffix == ".m":
        build[rel] = uid("build:" + rel)

IDS = {k: uid("misc:" + k) for k in [
    "project", "mainGroup", "products", "frameworks",
    "appGroup", "testGroup", "supportGroup",
    "appTarget", "testTarget",
    "appSources", "appFrameworks", "appResources",
    "testSources", "testFrameworks", "testResources",
    "checkManifest", "embedFrameworks",
    "appProduct", "testProduct",
    "testDependency", "testContainerProxy",
    "projectConfigList", "appConfigList", "testConfigList",
    "projDebug", "projRelease", "appDebug", "appRelease",
    "testDebug", "testRelease",
    "assets", "storyboard", "stringsVariant", "stringsBase", "stringsEn", "stringsZh",
    "infoPlist",
    "devTeam",
]}


def fileref(rel: str, kind: str, name: str | None = None, path: str | None = None,
            tree: str = "<group>") -> str:
    """Helper kept for readability; unused paths fall back to the generic loop."""
    fid = ref.get(rel) or uid("ref:" + rel)
    ref[rel] = fid
    n = name or Path(rel).name
    p = path or n
    return f'\t\t{fid} /* {n} */ = {{isa = PBXFileReference; lastKnownFileType = {kind}; path = "{p}"; sourceTree = "{tree}"; }};'


def sourcecode_kind(suffix: str) -> str:
    return {".m": "sourcecode.c.objc", ".h": "sourcecode.c.h", ".pch": "sourcecode.c.h"}[suffix]


# ---------------------------------------------------------------- emit
w("// !$*UTF8*$!")
w("{")
w("\tarchiveVersion = 1;")
w("\tclasses = {")
w("\t};")
w("\tobjectVersion = 50;")
w("\tobjects = {")
w("")

# ---- PBXBuildFile
w(f"/* Begin PBXBuildFile section */")
for rel, bid in sorted(build.items()):
    name = Path(rel).name
    w(f"\t\t{bid} /* {name} in Sources */ = {{isa = PBXBuildFile; fileRef = {ref[rel]} /* {name} */; }};")
assets_build = uid("build:assets")
story_build = uid("build:storyboard")
strings_build = uid("build:strings")
w(f"\t\t{assets_build} /* Assets.xcassets in Resources */ = {{isa = PBXBuildFile; fileRef = {IDS['assets']} /* Assets.xcassets */; }};")
w(f"\t\t{story_build} /* LaunchScreen.storyboard in Resources */ = {{isa = PBXBuildFile; fileRef = {IDS['storyboard']} /* LaunchScreen.storyboard */; }};")
w(f"\t\t{strings_build} /* InfoPlist.strings in Resources */ = {{isa = PBXBuildFile; fileRef = {IDS['stringsVariant']} /* InfoPlist.strings */; }};")
w("/* End PBXBuildFile section */")
w("")

# ---- PBXContainerItemProxy
w("/* Begin PBXContainerItemProxy section */")
w(f"""\t\t{IDS['testContainerProxy']} /* PBXContainerItemProxy */ = {{
\t\t\tisa = PBXContainerItemProxy;
\t\t\tcontainerPortal = {IDS['project']} /* Project object */;
\t\t\tproxyType = 1;
\t\t\tremoteGlobalIDString = {IDS['appTarget']};
\t\t\tremoteInfo = {APP_TARGET};
\t\t}};""")
w("/* End PBXContainerItemProxy section */")
w("")

# ---- PBXFileReference
w("/* Begin PBXFileReference section */")
for rel in sorted(ref):
    suffix = Path(rel).suffix
    name = Path(rel).name
    w(f'\t\t{ref[rel]} /* {name} */ = {{isa = PBXFileReference; lastKnownFileType = {sourcecode_kind(suffix)}; path = "{name}"; sourceTree = "<group>"; }};')
w(f'\t\t{IDS["infoPlist"]} /* Info.plist */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = Info.plist; sourceTree = "<group>"; }};')
w(f'\t\t{IDS["assets"]} /* Assets.xcassets */ = {{isa = PBXFileReference; lastKnownFileType = folder.assetcatalog; path = Assets.xcassets; sourceTree = "<group>"; }};')
w(f'\t\t{IDS["storyboard"]} /* Base */ = {{isa = PBXFileReference; lastKnownFileType = file.storyboard; name = Base; path = Base.lproj/LaunchScreen.storyboard; sourceTree = "<group>"; }};')
w(f'\t\t{IDS["stringsBase"]} /* Base */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.strings; name = Base; path = Base.lproj/InfoPlist.strings; sourceTree = "<group>"; }};')
w(f'\t\t{IDS["stringsEn"]} /* en */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.strings; name = en; path = en.lproj/InfoPlist.strings; sourceTree = "<group>"; }};')
w(f'\t\t{IDS["stringsZh"]} /* zh-Hans */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.strings; name = "zh-Hans"; path = "zh-Hans.lproj/InfoPlist.strings"; sourceTree = "<group>"; }};')
w(f'\t\t{IDS["appProduct"]} /* {APP_TARGET}.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = "{APP_TARGET}.app"; sourceTree = BUILT_PRODUCTS_DIR; }};')
w(f'\t\t{IDS["testProduct"]} /* {TEST_TARGET}.xctest */ = {{isa = PBXFileReference; explicitFileType = wrapper.cfbundle; includeInIndex = 0; path = "{TEST_TARGET}.xctest"; sourceTree = BUILT_PRODUCTS_DIR; }};')
w("/* End PBXFileReference section */")
w("")

# ---- Frameworks build phases
w("/* Begin PBXFrameworksBuildPhase section */")
for key, label in (("appFrameworks", "Frameworks"), ("testFrameworks", "Frameworks")):
    w(f"""\t\t{IDS[key]} /* {label} */ = {{
\t\t\tisa = PBXFrameworksBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};""")
w("/* End PBXFrameworksBuildPhase section */")
w("")


# ---- groups
def group_contents(top: str):
    """Build nested groups mirroring the on-disk layout under `top`."""
    out = []       # (group lines, group id, child count)

    def walk(directory: Path) -> str:
        gid = uid("group:" + directory.relative_to(ROOT).as_posix())
        children = []
        # files directly inside
        for p in sorted(directory.iterdir()):
            if p.is_file() and p.suffix in (".m", ".h", ".pch"):
                rel = p.relative_to(ROOT).as_posix()
                children.append(f"\t\t\t\t{ref[rel]} /* {p.name} */,")
        # subdirectories
        for d in sorted(directory.iterdir()):
            if d.is_dir():
                sub_id = walk(d)
                children.append(f"\t\t\t\t{sub_id} /* {d.name} */,")
        # supporting files for app root
        if directory == ROOT / "ZekunDemo":
            children.append(f"\t\t\t\t{IDS['supportGroup']} /* Supporting Files */,")
        out.append((gid, directory.name, children))
        return gid

    walk(ROOT / top)
    return out


app_groups = group_contents("ZekunDemo")
test_groups = group_contents("ZekunDemoUITests")

w("/* Begin PBXGroup section */")

# Supporting Files (app)
w(f"""\t\t{IDS['supportGroup']} /* Supporting Files */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
\t\t\t\t{IDS['infoPlist']} /* Info.plist */,
\t\t\t\t{IDS['assets']} /* Assets.xcassets */,
\t\t\t\t{IDS['storyboard']} /* LaunchScreen.storyboard */,
\t\t\t\t{IDS['stringsVariant']} /* InfoPlist.strings */,
\t\t\t);
\t\t\tname = "Supporting Files";
\t\t\tsourceTree = "<group>";
\t\t}};""")

for gid, name, children in app_groups + test_groups:
    w(f"\t\t{gid} /* {name} */ = {{")
    w("\t\t\tisa = PBXGroup;")
    w("\t\t\tchildren = (")
    lines.extend(children)
    w("\t\t\t);")
    w(f'\t\t\tpath = "{name}";')
    w('\t\t\tsourceTree = "<group>";')
    w("\t\t};")

w(f"""\t\t{IDS['products']} /* Products */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
\t\t\t\t{IDS['appProduct']} /* {APP_TARGET}.app */,
\t\t\t\t{IDS['testProduct']} /* {TEST_TARGET}.xctest */,
\t\t\t);
\t\t\tname = Products;
\t\t\tsourceTree = "<group>";
\t\t}};""")

w(f"""\t\t{IDS['mainGroup']} = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
\t\t\t\t{uid('group:ZekunDemo')} /* ZekunDemo */,
\t\t\t\t{uid('group:ZekunDemoUITests')} /* {TEST_TARGET} */,
\t\t\t\t{IDS['products']} /* Products */,
\t\t\t);
\t\t\tsourceTree = "<group>";
\t\t}};""")
w("/* End PBXGroup section */")
w("")

# ---- native targets
w("/* Begin PBXNativeTarget section */")
w(f"""\t\t{IDS['appTarget']} /* {APP_TARGET} */ = {{
\t\t\tisa = PBXNativeTarget;
\t\t\tbuildConfigurationList = {IDS['appConfigList']} /* Build configuration list for PBXNativeTarget "{APP_TARGET}" */;
\t\t\tbuildPhases = (
\t\t\t\t{IDS['checkManifest']} /* [CP] Check Pods Manifest.lock */,
\t\t\t\t{IDS['appSources']} /* Sources */,
\t\t\t\t{IDS['appFrameworks']} /* Frameworks */,
\t\t\t\t{IDS['appResources']} /* Resources */,
\t\t\t\t{IDS['embedFrameworks']} /* [CP] Embed Pods Frameworks */,
\t\t\t);
\t\t\tbuildRules = (
\t\t\t);
\t\t\tdependencies = (
\t\t\t);
\t\t\tname = {APP_TARGET};
\t\t\tproductName = {APP_TARGET};
\t\t\tproductReference = {IDS['appProduct']} /* {APP_TARGET}.app */;
\t\t\tproductType = "com.apple.product-type.application";
\t\t}};""")
w(f"""\t\t{IDS['testTarget']} /* {TEST_TARGET} */ = {{
\t\t\tisa = PBXNativeTarget;
\t\t\tbuildConfigurationList = {IDS['testConfigList']} /* Build configuration list for PBXNativeTarget "{TEST_TARGET}" */;
\t\t\tbuildPhases = (
\t\t\t\t{IDS['testSources']} /* Sources */,
\t\t\t\t{IDS['testFrameworks']} /* Frameworks */,
\t\t\t\t{IDS['testResources']} /* Resources */,
\t\t\t);
\t\t\tbuildRules = (
\t\t\t);
\t\t\tdependencies = (
\t\t\t\t{IDS['testDependency']} /* PBXTargetDependency */,
\t\t\t);
\t\t\tname = {TEST_TARGET};
\t\t\tproductName = {TEST_TARGET};
\t\t\tproductReference = {IDS['testProduct']} /* {TEST_TARGET}.xctest */;
\t\t\tproductType = "com.apple.product-type.bundle.ui-testing";
\t\t}};""")
w("/* End PBXNativeTarget section */")
w("")

# ---- project
w("/* Begin PBXProject section */")
w(f"""\t\t{IDS['project']} /* Project object */ = {{
\t\t\tisa = PBXProject;
\t\t\tattributes = {{
\t\t\t\tBuildIndependentTargetsInParallel = 1;
\t\t\t\tLastUpgradeCheck = 1400;
\t\t\t\tTargetAttributes = {{
\t\t\t\t\t{IDS['appTarget']} = {{
\t\t\t\t\t\tCreatedOnToolsVersion = 14.0;
\t\t\t\t\t}};
\t\t\t\t\t{IDS['testTarget']} = {{
\t\t\t\t\t\tCreatedOnToolsVersion = 14.0;
\t\t\t\t\t\tTestTargetID = {IDS['appTarget']};
\t\t\t\t\t}};
\t\t\t\t}};
\t\t\t}};
\t\t\tbuildConfigurationList = {IDS['projectConfigList']} /* Build configuration list for PBXProject "{PROJECT_NAME}" */;
\t\t\tcompatibilityVersion = "Xcode 9.3";
\t\t\tdevelopmentRegion = en;
\t\t\thasScannedForEncodings = 0;
\t\t\tknownRegions = (
\t\t\t\ten,
\t\t\t\tBase,
\t\t\t\t"zh-Hans",
\t\t\t);
\t\t\tmainGroup = {IDS['mainGroup']};
\t\t\tproductRefGroup = {IDS['products']} /* Products */;
\t\t\tprojectDirPath = "";
\t\t\tprojectRoot = "";
\t\t\ttargets = (
\t\t\t\t{IDS['appTarget']} /* {APP_TARGET} */,
\t\t\t\t{IDS['testTarget']} /* {TEST_TARGET} */,
\t\t\t);
\t\t}};""")
w("/* End PBXProject section */")
w("")

# ---- resources
w("/* Begin PBXResourcesBuildPhase section */")
w(f"""\t\t{IDS['appResources']} /* Resources */ = {{
\t\t\tisa = PBXResourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t\t{assets_build} /* Assets.xcassets in Resources */,
\t\t\t\t{story_build} /* LaunchScreen.storyboard in Resources */,
\t\t\t\t{strings_build} /* InfoPlist.strings in Resources */,
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};""")
w(f"""\t\t{IDS['testResources']} /* Resources */ = {{
\t\t\tisa = PBXResourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};""")
w("/* End PBXResourcesBuildPhase section */")
w("")

# ---- shell scripts (CocoaPods)
w("/* Begin PBXShellScriptBuildPhase section */")
w(f"""\t\t{IDS['checkManifest']} /* [CP] Check Pods Manifest.lock */ = {{
\t\t\tisa = PBXShellScriptBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t);
\t\t\tinputFileListPaths = (
\t\t\t);
\t\t\tinputPaths = (
\t\t\t\t"${{PODS_PODFILE_DIR_PATH}}/Podfile.lock",
\t\t\t\t"${{PODS_ROOT}}/Manifest.lock",
\t\t\t);
\t\t\tname = "[CP] Check Pods Manifest.lock";
\t\t\toutputFileListPaths = (
\t\t\t);
\t\t\toutputPaths = (
\t\t\t\t"$(DERIVED_FILE_DIR)/Pods-{APP_TARGET}-checkManifestLockResult.txt",
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t\tshellPath = /bin/sh;
\t\t\tshellScript = "diff \\"${{PODS_PODFILE_DIR_PATH}}/Podfile.lock\\" \\"${{PODS_ROOT}}/Manifest.lock\\" > /dev/null\\nif [ $? != 0 ] ; then\\n    echo \\"error: The sandbox is not in sync with the Podfile.lock. Run 'pod install'.\\" >&2\\n    exit 1\\nfi\\n";
\t\t\tshowEnvVarsInLog = 0;
\t\t}};""")
w(f"""\t\t{IDS['embedFrameworks']} /* [CP] Embed Pods Frameworks */ = {{
\t\t\tisa = PBXShellScriptBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t);
\t\t\tinputFileListPaths = (
\t\t\t\t"${{PODS_ROOT}}/Target Support Files/{PODS_APP}/{PODS_APP}-frameworks-${{CONFIGURATION}}-input-files.xcfilelist",
\t\t\t);
\t\t\tname = "[CP] Embed Pods Frameworks";
\t\t\toutputFileListPaths = (
\t\t\t\t"${{PODS_ROOT}}/Target Support Files/{PODS_APP}/{PODS_APP}-frameworks-${{CONFIGURATION}}-output-files.xcfilelist",
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t\tshellPath = /bin/sh;
\t\t\tshellScript = "\\"${{PODS_ROOT}}/Target Support Files/{PODS_APP}/{PODS_APP}-frameworks.sh\\"\\n";
\t\t\tshowEnvVarsInLog = 0;
\t\t}};""")
w("/* End PBXShellScriptBuildPhase section */")
w("")

# ---- sources
w("/* Begin PBXSourcesBuildPhase section */")
w(f"""\t\t{IDS['appSources']} /* Sources */ = {{
\t\t\tisa = PBXSourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (""")
for rel, bid in sorted(build.items()):
    if rel.startswith("ZekunDemo/"):
        w(f"\t\t\t\t{bid} /* {Path(rel).name} in Sources */,")
w("""\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t};""")
w(f"""\t\t{IDS['testSources']} /* Sources */ = {{
\t\t\tisa = PBXSourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (""")
for rel, bid in sorted(build.items()):
    if rel.startswith("ZekunDemoUITests/"):
        w(f"\t\t\t\t{bid} /* {Path(rel).name} in Sources */,")
w("""\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t};""")
w("/* End PBXSourcesBuildPhase section */")
w("")

# ---- target dependency
w("/* Begin PBXTargetDependency section */")
w(f"""\t\t{IDS['testDependency']} /* PBXTargetDependency */ = {{
\t\t\tisa = PBXTargetDependency;
\t\t\ttarget = {IDS['appTarget']} /* {APP_TARGET} */;
\t\t\ttargetProxy = {IDS['testContainerProxy']} /* PBXContainerItemProxy */;
\t\t}};""")
w("/* End PBXTargetDependency section */")
w("")

# ---- variant group
w("/* Begin PBXVariantGroup section */")
w(f"""\t\t{IDS['stringsVariant']} /* InfoPlist.strings */ = {{
\t\t\tisa = PBXVariantGroup;
\t\t\tchildren = (
\t\t\t\t{IDS['stringsBase']} /* Base */,
\t\t\t\t{IDS['stringsEn']} /* en */,
\t\t\t\t{IDS['stringsZh']} /* zh-Hans */,
\t\t\t);
\t\t\tname = InfoPlist.strings;
\t\t\tsourceTree = "<group>";
\t\t}};""")
w("/* End PBXVariantGroup section */")
w("")

# ---- build configurations
COMMON = {
    "ALWAYS_SEARCH_USER_PATHS": "NO",
    "CLANG_ANALYZER_NONNULL": "YES",
    "CLANG_ENABLE_MODULES": "YES",
    "CLANG_ENABLE_OBJC_ARC": "YES",
    "CLANG_WARN_BOOL_CONVERSION": "YES",
    "CLANG_WARN_UNREACHABLE_CODE": "YES",
    "ENABLE_STRICT_OBJC_MSGSEND": "YES",
    "GCC_C_LANGUAGE_STANDARD": "gnu11",
    "GCC_NO_COMMON_BLOCKS": "YES",
    "IPHONEOS_DEPLOYMENT_TARGET": "12.0",
    "SDKROOT": "iphoneos",
}


def build_settings(target: str, configuration: str) -> str:
    base = dict(COMMON)
    if configuration == "Debug":
        base.update({
            "DEBUG_INFORMATION_FORMAT": "dwarf",
            "ENABLE_TESTABILITY": "YES",
            "GCC_DYNAMIC_NO_PIC": "NO",
            "GCC_OPTIMIZATION_LEVEL": "0",
            "GCC_PREPROCESSOR_DEFINITIONS": '(\n\t\t\t\t\t"DEBUG=1",\n\t\t\t\t\t"$(inherited)",\n\t\t\t\t)',
            "MTL_ENABLE_DEBUG_INFO": "INCLUDE_SOURCE",
            "ONLY_ACTIVE_ARCH": "YES",
        })
    else:
        base.update({
            "DEBUG_INFORMATION_FORMAT": '"dwarf-with-dsym"',
            "ENABLE_NS_ASSERTIONS": "NO",
            "MTL_ENABLE_DEBUG_INFO": "NO",
            "VALIDATE_PRODUCT": "YES",
        })

    lines_out = []
    for k in sorted(base):
        lines_out.append(f"\t\t\t\t{k} = {base[k]};")

    if target == "project":
        lines_out.append('\t\t\t\tCODE_SIGN_IDENTITY = "iPhone Developer";')
        lines_out.append('\t\t\t\tCODE_SIGN_STYLE = Automatic;')
    else:
        lines_out.append(f'\t\t\t\tCODE_SIGN_STYLE = Automatic;')
        lines_out.append(f'\t\t\t\tCURRENT_PROJECT_VERSION = 1;')
        lines_out.append(f'\t\t\t\tMARKETING_VERSION = 1.0;')
        lines_out.append(f'\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";')
        lines_out.append(f'\t\t\t\t"OTHER_LDFLAGS" = (\n\t\t\t\t\t"$(inherited)",\n\t\t\t\t\t"-ObjC",\n\t\t\t\t);')
        if target == "app":
            lines_out.append(f'\t\t\t\tGCC_PREFIX_HEADER = "{APP_TARGET}/PrefixHeader.pch";')
            lines_out.append(f'\t\t\t\tINFOPLIST_FILE = "{APP_TARGET}/Info.plist";')
            lines_out.append('\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.zekun.demo;')
            lines_out.append('\t\t\t\tASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;')
            lines_out.append('\t\t\t\tASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;')
            lines_out.append('\t\t\t\tTARGETED_DEVICE_FAMILY = "1,2";')
        else:
            lines_out.append('\t\t\t\tINFOPLIST_FILE = "ZekunDemoUITests/Info.plist";')
            lines_out.append('\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.zekun.demo.uitests;')
            lines_out.append(f'\t\t\t\tTEST_TARGET_NAME = {APP_TARGET};')

    return "\n".join(lines_out)


w("/* Begin XCBuildConfiguration section */")
configs = [
    ("projDebug", PROJECT_NAME, "Debug", "project"),
    ("projRelease", PROJECT_NAME, "Release", "project"),
    ("appDebug", APP_TARGET, "Debug", "app"),
    ("appRelease", APP_TARGET, "Release", "app"),
    ("testDebug", TEST_TARGET, "Debug", "test"),
    ("testRelease", TEST_TARGET, "Release", "test"),
]
for key, name, cfg, kind in configs:
    w(f"\t\t{IDS[key]} /* {cfg} */ = {{")
    w("\t\t\tisa = XCBuildConfiguration;")
    w("\t\t\tbuildSettings = {")
    w(build_settings(kind, cfg))
    w("\t\t\t};")
    w(f"\t\t\tname = {cfg};")
    w("\t\t};")
w("/* End XCBuildConfiguration section */")
w("")

# ---- configuration lists
w("/* Begin XCConfigurationList section */")
for key, name, dkey, rkey in [
    ("projectConfigList", PROJECT_NAME, "projDebug", "projRelease"),
    ("appConfigList", APP_TARGET, "appDebug", "appRelease"),
    ("testConfigList", TEST_TARGET, "testDebug", "testRelease"),
]:
    w(f"""\t\t{IDS[key]} /* Build configuration list for {"PBXProject" if key == "projectConfigList" else "PBXNativeTarget"} "{name}" */ = {{
\t\t\tisa = XCConfigurationList;
\t\t\tbuildConfigurations = (
\t\t\t\t{IDS[dkey]} /* Debug */,
\t\t\t\t{IDS[rkey]} /* Release */,
\t\t\t);
\t\t\tdefaultConfigurationIsVisible = 0;
\t\t\tdefaultConfigurationName = Release;
\t\t}};""")
w("/* End XCConfigurationList section */")
w("")

w("\t};")
w(f"\trootObject = {IDS['project']} /* Project object */;")
w("}")

out_path = ROOT / f"{PROJECT_NAME}.xcodeproj" / "project.pbxproj"
out_path.parent.mkdir(exist_ok=True)
out_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
print(f"wrote {out_path} ({len(lines)} lines)")
print(f"  app sources : {sum(1 for r in build if r.startswith('ZekunDemo/'))}")
print(f"  test sources: {sum(1 for r in build if r.startswith('ZekunDemoUITests/'))}")
