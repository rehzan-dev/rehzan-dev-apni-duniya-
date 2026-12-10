"""Patch the `pag` plugin's android/build.gradle so the CI release build
configures under Android Gradle Plugin 9.x.

pag 1.0.7 is the latest version on pub.dev (checked 2026-12-09; no newer
release exists), and it ships an android/build.gradle written for the
AGP 4.1.0 era, so AGP 9 refuses to configure the ':pag' module in
several independent ways. This script fixes all of them in one pass,
so a single CI run is not burned per legacy item:

1. No `namespace`: AGP 8+ refuses to configure the module:

       A problem occurred configuring project ':pag'.
       > Could not create an instance of type
         com.android.build.api.variant.impl.LibraryVariantBuilderImpl.
       > Namespace not specified. Specify a namespace in the module's
         build file.

   Adds `namespace '<package>'` inside the plugin's `android {`
   block, using the package declared in the plugin's own
   AndroidManifest.xml (com.example.flutter_pag_plugin).

2. JVM targets disagree: the stock file compiles Java at 1.8 while
   its Kotlin compilation defaults to JVM target 17, and AGP refuses
   to build the module when the two disagree:

       'compileReleaseJavaWithJavac' task (current target is 1.8) and
       'compileReleaseKotlin' task (current target is 17) jvm target
       compatibility should be set to the same Java version.

   compileOptions source/targetCompatibility are set to
   JavaVersion.VERSION_17. The Kotlin target is set with the
   top-level `kotlin { compilerOptions { jvmTarget = ... } }` block
   (the form the Flutter 3.50 plugin template uses), NOT the legacy
   `android { kotlinOptions { } }` block: AGP 9's built-in Kotlin
   (see 6) does not provide the `kotlinOptions` extension, so the
   old block would fail configuration. A `kotlinOptions` block left
   by an earlier version of this script is removed by the migration.

3. compileSdkVersion 30: the plugin's own resources use
   `android:attr/lStar`, which only exists from Android API 31
   onward, so resource linking (`:pag:verifyReleaseResources`)
   fails when the module compiles against SDK 30. Raised to 36:
   the lStar fix needs >= 31, and
   flutter_plugin_android_lifecycle 2.0.26 requires its consumers
   to compile against 36+, so 36 keeps the AGP consumer rule
   (consumers must use the same or higher compile SDK than the
   library) satisfied for every plugin. The app itself compiles
   against SDK 36 (Flutter 3.50 template).

4. `jcenter()` in the buildscript `repositories` block and in the
   `rootProject.allprojects` `repositories` block: JCenter was
   removed in Gradle 8+, so configuration of ':pag' dies with:

       Could not find method jcenter() for arguments [] on
       repository container

   The jcenter() line is deleted where mavenCentral() is already
   present (buildscript block) and replaced with mavenCentral()
   where it is not (allprojects block), matching the Flutter 3.50
   plugin template, whose repositories are google() + mavenCentral().

5. `classpath 'com.android.tools.build:gradle:4.1.0'`: AGP 4.1.0
   requires Gradle <= 6.5 and cannot run under Gradle 9.x. Raised
   to the version the root project uses (9.3.1, from the Flutter
   3.50 template; read from the generated
   android/settings.gradle.kts when available, and the script fails
   loudly if that file declares a different version).

6. `apply plugin: 'kotlin-android'` plus
   `classpath "org.jetbrains.kotlin:kotlin-gradle-plugin:1.6.10"`:
   AGP 9.0 states the `org.jetbrains.kotlin.android` plugin "is not
   compatible with the new DSL", and AGP 9 ships built-in Kotlin
   support (KGP 2.2.10 bundled) so the plugin no longer has to be
   applied at all. The `apply plugin: 'kotlin-android'` line is
   removed, and the KGP classpath is raised to 2.4.20, the version
   the Flutter 3.50 template uses (read from
   android/settings.gradle.kts when available; fails loudly if it
   declares a different version).

7. `buildToolsVersion '28.0.3'`: AGP 9 requires SDK Build Tools
   36.0.0 minimum. The Flutter 3.50 template sets no
   buildToolsVersion at all and lets AGP pick its default, so the
   line is removed.

8. Every other hosted plugin that hardcodes a compileSdk below
   36: CI run #50 failed on `:file_picker:checkReleaseAarMetadata`
   because flutter_plugin_android_lifecycle 2.0.26 requires its
   consumers to compile against Android 36+, while file_picker
   compiled against 34. The same check fails for any plugin below
   36, so the script sweeps every hosted package in pubspec.lock
   with an android/build.gradle and raises a hardcoded numeric
   compileSdk (any of `compileSdk`, `compileSdkVersion`, with or
   without `=`) below 36 to 36. Plugins already at 36+, plugins
   that follow the app via `flutter.compileSdkVersion`, and
   pure-Dart plugins are left alone; an unrecognised compileSdk
   form fails loudly instead of guessing.

Deliberately NOT changed: `minSdkVersion 19` and the absent
`targetSdkVersion`. The AGP 9.0 release notes state no minimum
minSdk build requirement (the only minSdk < 24 item is an R8
keep-rules/desugaring edge case that does not apply to this
plugin), and a library's lower minSdk merges cleanly under the
app's minSdk 24. If a future CI run proves otherwise, raising
minSdkVersion 19 -> 24 is the one-line follow-up.

Vendored path plugin: since the pag 1.0.7 Java source itself uses
the removed v1 embedding API (PluginRegistry.Registrar,
FlutterNativeView, ViewDestroyListener), no build.gradle patch
can make it compile under Flutter 3.29+. The plugin is therefore
vendored into the repo at plugins/pag/ with its Java migrated to
the v2 embedding and the AGP 9 fixes baked into its build.gradle.
When the app's pubspec declares pag as that local path plugin,
there is no pub-cache copy to patch: the script raises the
vendored copy's compileSdk to 36 (step 3) and then runs the
generic sweep (step 8), so the unchanged CI workflow step stays
green.

Every step is idempotent: re-running the script after a successful
patch exits 0 without changing the file, and it fails loudly if
the plugin or the expected content is not found, so a future pag
release that changes its layout can never silently pass.

Run after `flutter pub get` (which populates the pub cache) and
after `flutter create` (which generates android/settings.gradle.kts),
before `flutter build apk`. The pub cache is located the same way
Flutter locates it: $PUB_CACHE if set, otherwise ~/.pub-cache.
No username or home path is hardcoded.
"""

import os
import re
import sys
from pathlib import Path

PLUGIN = "pag"

# Versions the Flutter 3.50 template uses (verified from a fresh
# `flutter create` with Flutter 3.50.2: settings.gradle.kts declares
# com.android.application 9.3.1 and org.jetbrains.kotlin.android
# 2.4.20). The script reads the generated android/settings.gradle.kts
# when it exists and fails loudly if it declares anything else, so a
# future Flutter upgrade can never silently patch for the wrong AGP.
EXPECTED_AGP_VERSION = "9.3.1"
EXPECTED_KOTLIN_VERSION = "2.4.20"

# Every Android plugin must compile against at least this API
# level: flutter_plugin_android_lifecycle 2.0.26 requires its
# consumers to compile against 36+ (CI run #50 failed on
# ":file_picker is currently compiled against android-34" in its
# checkReleaseAarMetadata task). The app itself compiles against
# 36 (Flutter 3.50 template), so 36 also satisfies the AGP
# consumer rule for every plugin.
TARGET_COMPILE_SDK = 36


def decode_generated_assets(app_dir):
    """Decode generated artwork for the release build (v1.7.0).

    The generated .webp images (assets/generated/*.webp) are binary
    and cannot travel through the text-only push route, so the repo
    stores them as base64 text in assets/generated-b64/*.b64. This
    step (run in CI after `flutter pub get`, before
    `flutter build apk`) decodes each .b64 back to
    assets/generated/<name>.webp. Idempotent: a .webp that already
    decodes to the same bytes is left alone; a missing
    assets/generated-b64/ directory (e.g. a local checkout that
    already has the .webp files) is a silent no-op. Fails loudly on
    a corrupt base64 file instead of shipping a broken image.
    """
    import base64

    src_dir = app_dir / "assets" / "generated-b64"
    dst_dir = app_dir / "assets" / "generated"
    if not src_dir.is_dir():
        print("no assets/generated-b64/ directory; skipping artwork decode")
        return 0
    dst_dir.mkdir(parents=True, exist_ok=True)
    decoded = 0
    for b64_path in sorted(src_dir.glob("*.b64")):
        # "gift_x.b64" -> "gift_x.webp" (strip ".b64", add ".webp").
        dst_path = dst_dir / (b64_path.name[:-4] + ".webp")
        try:
            data = base64.b64decode(
                b64_path.read_text(encoding="utf-8"), validate=True
            )
        except Exception as exc:
            fail(f"cannot base64-decode {b64_path}: {exc}")
        if dst_path.is_file() and dst_path.read_bytes() == data:
            continue
        dst_path.write_bytes(data)
        decoded += 1
    print(
        f"decoded generated artwork: {decoded} file(s) written to {dst_dir}"
    )
    return 0


def fail(msg):
    print(f"ERROR: {msg}", file=sys.stderr)
    sys.exit(1)


def pub_cache_dir():
    env = os.environ.get("PUB_CACHE")
    if env:
        return Path(env)
    return Path.home() / ".pub-cache"


def resolved_version(app_dir):
    """Read the resolved pag version from pubspec.lock, if present."""
    lock = app_dir / "pubspec.lock"
    if not lock.is_file():
        return None
    in_pag = False
    for line in lock.read_text(encoding="utf-8").splitlines():
        if line == "  pag:":
            in_pag = True
            continue
        if in_pag:
            if line.startswith("  ") and not line.startswith("    "):
                break
            m = re.match(r'    version: "([^"]+)"', line)
            if m:
                return m.group(1)
    return None


def plugin_dir(cache):
    """Find the pag plugin directory in the pub cache.

    Prefer the version pinned in pubspec.lock; otherwise take any
    pag-* directory that contains an android/build.gradle.
    """
    hosted = cache / "hosted" / "pub.dev"
    candidates = []
    version = resolved_version(Path.cwd())
    if version:
        candidates.append(hosted / f"{PLUGIN}-{version}")
    candidates += sorted(hosted.glob(f"{PLUGIN}-*"))
    for candidate in candidates:
        if (candidate / "android" / "build.gradle").is_file():
            return candidate
    fail(
        f"pag plugin not found under {hosted} "
        f"(looked for {PLUGIN}-* with android/build.gradle). "
        f"Run `flutter pub get` first."
    )


def read_package(manifest_path, source_name):
    text = manifest_path.read_text(encoding="utf-8")
    m = re.search(r'package\s*=\s*"([^"]+)"', text)
    if not m:
        fail(f"no package attribute found in {manifest_path} ({source_name})")
    return m.group(1)


def plugin_namespace(plugin):
    """Namespace = the Android package declared in the plugin manifest.

    Cross-checked against the android package in the plugin's pubspec;
    a mismatch fails loudly instead of guessing.
    """
    manifest = plugin / "android" / "src" / "main" / "AndroidManifest.xml"
    if not manifest.is_file():
        fail(f"AndroidManifest.xml not found at {manifest}")
    namespace = read_package(manifest, "AndroidManifest.xml")

    pubspec = plugin / "pubspec.yaml"
    if pubspec.is_file():
        text = pubspec.read_text(encoding="utf-8")
        m = re.search(
            r"android:\s*\n\s*package:\s*([A-Za-z0-9_.]+)", text
        )
        if m and m.group(1) != namespace:
            fail(
                f"plugin package mismatch: AndroidManifest.xml says "
                f"'{namespace}' but pubspec.yaml says '{m.group(1)}'"
            )
    return namespace


def expected_versions(app_dir):
    """AGP / KGP versions the root project uses.

    Read from the Flutter-generated android/settings.gradle.kts when
    it exists (CI generates it with `flutter create` before this
    script runs). The file must agree with the versions this script
    was written and verified for; a different version fails loudly
    instead of silently patching for an untested AGP. When the file
    is absent (e.g. a local run without the generated android/
    scaffold), the hardcoded template versions are used.
    """
    settings = app_dir / "android" / "settings.gradle.kts"
    if not settings.is_file():
        return EXPECTED_AGP_VERSION, EXPECTED_KOTLIN_VERSION
    text = settings.read_text(encoding="utf-8")
    agp_m = re.search(
        r'id\("com\.android\.application"\)\s+version\s+"([^"]+)"', text
    )
    kgp_m = re.search(
        r'id\("org\.jetbrains\.kotlin\.android"\)\s+version\s+"([^"]+)"',
        text,
    )
    if agp_m and agp_m.group(1) != EXPECTED_AGP_VERSION:
        fail(
            f"root project uses AGP {agp_m.group(1)} in {settings}, "
            f"but this script is written for AGP "
            f"{EXPECTED_AGP_VERSION}; update the script's "
            f"EXPECTED_AGP_VERSION and re-verify before building"
        )
    if kgp_m and kgp_m.group(1) != EXPECTED_KOTLIN_VERSION:
        fail(
            f"root project uses Kotlin Gradle plugin "
            f"{kgp_m.group(1)} in {settings}, but this script is "
            f"written for {EXPECTED_KOTLIN_VERSION}; update the "
            f"script's EXPECTED_KOTLIN_VERSION and re-verify "
            f"before building"
        )
    return EXPECTED_AGP_VERSION, EXPECTED_KOTLIN_VERSION


def _block_span(src, start_match):
    """Char span (start, end) of the {...} block opened by start_match.

    start_match must end just after the opening '{'. Braces nest, so
    depth is tracked. The plugin's Gradle blocks contain no strings
    or comments with braces, so plain brace counting is exact here.
    Returns None if the block never closes.
    """
    depth = 1
    i = start_match.end()
    while i < len(src):
        c = src[i]
        if c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0:
                return start_match.start(), i + 1
        i += 1
    return None


def _repositories_span(src, outer_start_re, gradle):
    """Char span of the `repositories { ... }` block inside the block
    matched by outer_start_re (e.g. `buildscript {`)."""
    outer = re.search(outer_start_re, src)
    if not outer:
        fail(f"expected block matching {outer_start_re!r} not found in {gradle}")
    outer_span = _block_span(src, outer)
    if outer_span is None:
        fail(f"unterminated block matching {outer_start_re!r} in {gradle}")
    body = src[outer_span[0]:outer_span[1]]
    inner = re.search(r"(?m)^\s*repositories\s*\{\s*$", body)
    if not inner:
        fail(
            f"expected 'repositories {{' block inside "
            f"{outer_start_re!r} in {gradle}"
        )
    inner_span = _block_span(body, inner)
    if inner_span is None:
        fail(f"unterminated repositories block in {gradle}")
    return (
        outer_span[0] + inner_span[0],
        outer_span[0] + inner_span[1],
    )


def _fix_one_repositories(src, outer_start_re, gradle, label):
    """Drop jcenter() from one repositories block.

    If mavenCentral() is already in the block, the jcenter() line is
    deleted; otherwise jcenter() is replaced with mavenCentral().
    Already clean (no jcenter, mavenCentral present) is a no-op.
    Fails loudly if the block has neither.
    Returns (new_src, changed).
    """
    start, end = _repositories_span(src, outer_start_re, gradle)
    body = src[start:end]
    if "jcenter()" not in body:
        if "mavenCentral()" not in body:
            fail(
                f"{label} repositories block in {gradle} has neither "
                f"jcenter() nor mavenCentral(); refusing to guess"
            )
        return src, False
    if "mavenCentral()" in body:
        new_body = re.sub(
            r"(?m)^[ \t]*jcenter\(\)[ \t]*\n", "", body, count=1
        )
        action = "removed jcenter()"
    else:
        new_body = body.replace("jcenter()", "mavenCentral()", 1)
        action = "replaced jcenter() with mavenCentral()"
    print(f"{label} repositories in {gradle}: {action}")
    return src[:start] + new_body + src[end:], True


def _align_compile_options(src, gradle):
    """Set compileOptions source/targetCompatibility to Java 17.

    Returns (new_src, changed). Creates the block (just inside
    `android {`) if the file lacks it; fails loudly if the block
    exists without the expected lines or with an unexpected version.
    """
    m = re.search(r"(?m)^\s*compileOptions\s*\{\s*$", src)
    if not m:
        open_m = re.search(r"(?m)^android\s*\{\s*$", src)
        if not open_m:
            fail(f"expected 'android {{' block not found in {gradle}")
        block = (
            "\n    compileOptions {\n"
            "        sourceCompatibility JavaVersion.VERSION_17\n"
            "        targetCompatibility JavaVersion.VERSION_17\n"
            "    }"
        )
        return src[: open_m.end()] + block + src[open_m.end():], True

    span = _block_span(src, m)
    if span is None:
        fail(f"unterminated compileOptions block in {gradle}")
    body = src[span[0]:span[1]]
    changed = False
    for key in ("sourceCompatibility", "targetCompatibility"):
        km = re.search(
            rf"{key}\s*=?\s*JavaVersion\.VERSION_([0-9_]+)", body
        )
        if not km:
            fail(
                f"expected '{key} JavaVersion.VERSION_...' line inside "
                f"compileOptions in {gradle}"
            )
        ver = km.group(1)
        if ver == "17":
            continue
        if ver != "1_8":
            fail(
                f"unexpected {key} version 'VERSION_{ver}' in {gradle}; "
                f"expected 1_8 or 17"
            )
        body = (
            body[: km.start()]
            + body[km.start(): km.end()].replace(
                "VERSION_1_8", "VERSION_17"
            )
            + body[km.end():]
        )
        changed = True
    return src[: span[0]] + body + src[span[1]:], changed


def _migrate_kotlin_options(src, gradle):
    """Set the Kotlin JVM target to 17 via `kotlin { compilerOptions }`.

    AGP 9 ships built-in Kotlin and the legacy
    `android { kotlinOptions { jvmTarget = ... } }` extension (which
    an earlier version of this script inserted) no longer exists once
    the `kotlin-android` plugin is removed, so that block is deleted
    when present and the target is set with the top-level `kotlin`
    block, the form the Flutter 3.50 plugin template uses:

        kotlin {
            compilerOptions {
                jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
            }
        }

    Returns (new_src, changed). Fails loudly on an unexpected
    jvmTarget value in either the old or the new block.
    """
    changed = False

    # 1. Remove a legacy kotlinOptions block inside android { }.
    m = re.search(r"(?m)^\s*kotlinOptions\s*\{\s*$", src)
    if m:
        span = _block_span(src, m)
        if span is None:
            fail(f"unterminated kotlinOptions block in {gradle}")
        body = src[span[0]:span[1]]
        jm = re.search(r"jvmTarget\s*=?\s*['\"]([^'\"]+)['\"]", body)
        if not jm:
            fail(f"expected jvmTarget line inside kotlinOptions in {gradle}")
        if jm.group(1) not in ("17", "1.8"):
            fail(
                f"unexpected jvmTarget '{jm.group(1)}' in kotlinOptions "
                f"in {gradle}; expected '1.8' or '17'"
            )
        end = span[1]
        if end < len(src) and src[end] == "\n":
            end += 1
        src = src[: span[0]] + src[end:]
        changed = True
        print(f"removed legacy kotlinOptions block from {gradle}")

    # 2. Ensure a top-level kotlin { compilerOptions { jvmTarget } }.
    km = re.search(r"(?m)^kotlin\s*\{\s*$", src)
    if km:
        span = _block_span(src, km)
        if span is None:
            fail(f"unterminated kotlin block in {gradle}")
        body = src[span[0]:span[1]]
        if not re.search(r"compilerOptions\s*\{", body):
            fail(f"kotlin block without compilerOptions in {gradle}")
        jm = re.search(r"jvmTarget\s*=?\s*([A-Za-z0-9_.]+)", body)
        if not jm:
            fail(f"expected jvmTarget inside kotlin compilerOptions in {gradle}")
        val = jm.group(1)
        if "JVM_17" in val:
            return src, changed
        if "JVM_1_8" in val:
            body = body[: jm.start(1)] + val.replace(
                "JVM_1_8", "JVM_17"
            ) + body[jm.end(1):]
            return src[: span[0]] + body + src[span[1]:], True
        fail(
            f"unexpected jvmTarget '{val}' in kotlin compilerOptions "
            f"in {gradle}; expected a JvmTarget JVM_1_8 or JVM_17 value"
        )

    # 3. No kotlin block yet: insert one right after the android { } block.
    am = re.search(r"(?m)^android\s*\{\s*$", src)
    if not am:
        fail(f"expected 'android {{' block not found in {gradle}")
    span = _block_span(src, am)
    if span is None:
        fail(f"unterminated android block in {gradle}")
    block = (
        "\n\nkotlin {\n"
        "    compilerOptions {\n"
        "        jvmTarget = "
        "org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17\n"
        "    }\n"
        "}"
    )
    return src[: span[1]] + block + src[span[1]:], True


def _raise_compile_sdk_in_text(src, gradle):
    """Raise a hardcoded numeric compileSdk to TARGET_COMPILE_SDK.

    Handles `compileSdk 34`, `compileSdkVersion 34`,
    `compileSdk = 34` and `compileSdkVersion = 34`. A value that
    follows the app (`flutter.compileSdkVersion`) is left alone;
    a value already >= TARGET_COMPILE_SDK is a no-op. Returns
    (new_src, changed). Fails loudly on more than one compileSdk
    line, or on a value in a form this function does not
    understand. A file with no compileSdk line at all is left
    untouched (some plugins set it elsewhere, or not at all).
    """
    pattern = re.compile(
        r"(?m)^(\s*compileSdk(?:Version)?\s*=?\s*)(.+?)\s*$"
    )
    matches = list(pattern.finditer(src))
    if not matches:
        return src, False
    if len(matches) > 1:
        fail(
            f"more than one compileSdk line in {gradle}; "
            f"refusing to guess"
        )
    m = matches[0]
    value = m.group(2).strip()
    vm = re.fullmatch(r'"?(\d+)"?', value)
    if vm:
        ver = int(vm.group(1))
        if ver >= TARGET_COMPILE_SDK:
            return src, False
        return (
            src[: m.start(2)] + str(TARGET_COMPILE_SDK) + src[m.end(2):],
            True,
        )
    if value.startswith("flutter."):
        return src, False
    fail(
        f"unexpected compileSdk value '{value}' in {gradle}; "
        f"expected a number, or flutter.compileSdkVersion"
    )


def _raise_compile_sdk(src, gradle):
    """Set compileSdkVersion to TARGET_COMPILE_SDK (lStar + lifecycle).

    The plugin's resources use android:attr/lStar (API 31+), so
    compiling against SDK 30 fails resource linking
    (:pag:verifyReleaseResources); flutter_plugin_android_lifecycle
    2.0.26 additionally requires consumers to compile against 36+.
    Delegates to the generic raiser: any hardcoded number below
    TARGET_COMPILE_SDK goes to TARGET_COMPILE_SDK.
    """
    return _raise_compile_sdk_in_text(src, gradle)


def raise_compile_sdk_file(gradle):
    """Raise the compileSdk in one build.gradle(.kts) to TARGET_COMPILE_SDK.

    Returns True when the file changed. Idempotent: a second run
    changes nothing.
    """
    src = gradle.read_text(encoding="utf-8")
    new_src, changed = _raise_compile_sdk_in_text(src, gradle)
    if not changed:
        return False
    _write_if_changed(
        gradle, src, new_src,
        f"raised compileSdk to {TARGET_COMPILE_SDK}",
    )
    return True


def _write_if_changed(gradle, src, new_src, message):
    if new_src == src:
        return False
    if not os.access(gradle, os.W_OK):
        os.chmod(gradle, 0o644)
    gradle.write_text(new_src, encoding="utf-8")
    print(f"{message} in {gradle}")
    return True


def raise_compile_sdk(gradle):
    """Raise the plugin's compileSdkVersion to TARGET_COMPILE_SDK.

    Idempotent: a second run changes nothing and exits 0.
    """
    src = gradle.read_text(encoding="utf-8")
    src, changed = _raise_compile_sdk(src, gradle)
    if changed:
        _write_if_changed(gradle, gradle.read_text(encoding="utf-8"), src,
                          f"raised compileSdkVersion to {TARGET_COMPILE_SDK}")
    else:
        print(f"compileSdk already >= {TARGET_COMPILE_SDK} in {gradle}")
    return 0


def locked_hosted_plugins(app_dir):
    """(name, version) for every hosted package in pubspec.lock.

    Returns a sorted list of unique pairs. Fails loudly if
    pubspec.lock is missing (the sweep needs resolved versions;
    run `flutter pub get` first).
    """
    lock = app_dir / "pubspec.lock"
    if not lock.is_file():
        fail(f"pubspec.lock not found at {lock}; run `flutter pub get` first")
    plugins = []
    in_packages = False
    name = None
    source = None
    version = None
    for line in lock.read_text(encoding="utf-8").splitlines():
        if line == "packages:":
            in_packages = True
            continue
        if not in_packages:
            continue
        m = re.match(r"  ([A-Za-z0-9_]+):$", line)
        if m:
            if name and source == "hosted" and version:
                plugins.append((name, version))
            name, source, version = m.group(1), None, None
            continue
        if name is None:
            continue
        sm = re.match(r"    source: (\S+)\s*$", line)
        if sm:
            source = sm.group(1)
            continue
        vm = re.match(r'    version: "([^"]+)"\s*$', line)
        if vm:
            version = vm.group(1)
    if name and source == "hosted" and version:
        plugins.append((name, version))
    return sorted(set(plugins))


def sweep_plugins_compile_sdk(app_dir):
    """Raise every lagging hosted plugin's compileSdk to TARGET_COMPILE_SDK.

    CI run #50 failed on `:file_picker:checkReleaseAarMetadata`
    because flutter_plugin_android_lifecycle 2.0.26 requires its
    consumers to compile against Android 36+, while file_picker
    compiled against 34. The same check fails for any plugin below
    36, so every hosted package in pubspec.lock with an
    android/build.gradle (or build.gradle.kts) is checked and a
    hardcoded numeric compileSdk below 36 is raised. Plugins
    already at 36+, plugins that follow the app via
    flutter.compileSdkVersion, and pure-Dart plugins (no android/
    dir) are left alone. Idempotent: a second run changes nothing.
    """
    cache = pub_cache_dir()
    hosted = cache / "hosted" / "pub.dev"
    raised = []
    checked = 0
    for name, version in locked_hosted_plugins(app_dir):
        gradle = None
        for fname in ("build.gradle", "build.gradle.kts"):
            candidate = hosted / f"{name}-{version}" / "android" / fname
            if candidate.is_file():
                gradle = candidate
                break
        if gradle is None:
            continue
        checked += 1
        if raise_compile_sdk_file(gradle):
            raised.append(f"{name}-{version}")
    print(
        f"compileSdk sweep: checked {checked} Android plugin(s), "
        f"raised {len(raised)} to {TARGET_COMPILE_SDK}"
        + (f": {', '.join(raised)}" if raised else "")
    )
    return 0


def align_jvm_targets(gradle):
    """Align the plugin's JVM targets to Java 17 (AGP 9.x / JDK 17 CI).

    compileOptions source/targetCompatibility go to Java 17, and the
    Kotlin JVM target goes to 17 via the top-level kotlin
    compilerOptions block (a legacy kotlinOptions block is removed
    by the migration). Idempotent: a second run changes nothing.
    """
    src = gradle.read_text(encoding="utf-8")
    changed_any = False
    src, changed = _align_compile_options(src, gradle)
    changed_any = changed_any or changed
    src, changed = _migrate_kotlin_options(src, gradle)
    changed_any = changed_any or changed
    if changed_any:
        _write_if_changed(gradle, gradle.read_text(encoding="utf-8"), src,
                          "aligned JVM targets to 17")
    else:
        print(f"JVM targets already 17 in {gradle}")
    return 0


def fix_repositories(gradle):
    """Drop jcenter() from the plugin's repositories blocks (AGP 9).

    buildscript repositories: the jcenter() line is deleted
    (mavenCentral() is already there). rootProject.allprojects
    repositories: jcenter() is replaced with mavenCentral().
    Idempotent: a second run changes nothing and exits 0.
    """
    src = gradle.read_text(encoding="utf-8")
    changed_any = False
    src, changed = _fix_one_repositories(
        src, r"(?m)^buildscript\s*\{\s*$", gradle, "buildscript"
    )
    changed_any = changed_any or changed
    src, changed = _fix_one_repositories(
        src, r"(?m)^rootProject\.allprojects\s*\{\s*$", gradle,
        "rootProject.allprojects",
    )
    changed_any = changed_any or changed
    if changed_any:
        _write_if_changed(gradle, gradle.read_text(encoding="utf-8"), src,
                          "fixed repositories")
    else:
        print(f"repositories already clean in {gradle}")
    return 0


def bump_agp_classpath(gradle, agp_version):
    """Raise the AGP buildscript classpath to the root project's AGP.

    Idempotent: a second run changes nothing and exits 0. Fails
    loudly if the classpath line is missing or names an unexpected
    version (anything other than the stock 4.1.0 or the target).
    """
    src = gradle.read_text(encoding="utf-8")
    m = re.search(
        r"(?m)^(\s*classpath\s+['\"]com\.android\.tools\.build:gradle:)"
        r"([^'\"]+)(['\"]\s*)$",
        src,
    )
    if not m:
        fail(f"expected AGP classpath line not found in {gradle}")
    ver = m.group(2)
    if ver == agp_version:
        print(f"AGP classpath already {agp_version} in {gradle}")
        return 0
    if ver != "4.1.0":
        fail(
            f"unexpected AGP classpath version '{ver}' in {gradle}; "
            f"expected 4.1.0 or {agp_version}"
        )
    new_src = src[: m.start(2)] + agp_version + src[m.end(2):]
    _write_if_changed(gradle, src, new_src,
                      f"raised AGP classpath to {agp_version}")
    return 0


def bump_kotlin_classpath(gradle, kotlin_version):
    """Raise the Kotlin Gradle plugin classpath to the root's version.

    Idempotent: a second run changes nothing and exits 0. Fails
    loudly if the classpath line is missing or names an unexpected
    version (anything other than the stock 1.6.10 or the target).
    """
    src = gradle.read_text(encoding="utf-8")
    m = re.search(
        r"(?m)^(\s*classpath\s+['\"]org\.jetbrains\.kotlin:"
        r"kotlin-gradle-plugin:)([^'\"]+)(['\"]\s*)$",
        src,
    )
    if not m:
        fail(f"expected Kotlin classpath line not found in {gradle}")
    ver = m.group(2)
    if ver == kotlin_version:
        print(f"Kotlin classpath already {kotlin_version} in {gradle}")
        return 0
    if ver != "1.6.10":
        fail(
            f"unexpected Kotlin classpath version '{ver}' in {gradle}; "
            f"expected 1.6.10 or {kotlin_version}"
        )
    new_src = src[: m.start(2)] + kotlin_version + src[m.end(2):]
    _write_if_changed(gradle, src, new_src,
                      f"raised Kotlin classpath to {kotlin_version}")
    return 0


def remove_kotlin_android_apply(gradle):
    """Remove `apply plugin: 'kotlin-android'` (AGP 9 built-in Kotlin).

    The org.jetbrains.kotlin.android plugin is not compatible with
    the AGP 9 new DSL; AGP 9 compiles Kotlin sources itself, so the
    apply line is deleted. Idempotent: a second run (line already
    gone) changes nothing and exits 0.
    """
    src = gradle.read_text(encoding="utf-8")
    m = re.search(
        r"(?m)^[ \t]*apply plugin:\s*['\"]kotlin-android['\"][ \t]*\n",
        src,
    )
    if not m:
        print(f"no kotlin-android apply line in {gradle}")
        return 0
    new_src = src[: m.start()] + src[m.end():]
    _write_if_changed(gradle, src, new_src,
                      "removed apply plugin: 'kotlin-android'")
    return 0


def remove_build_tools_version(gradle):
    """Remove `buildToolsVersion '28.0.3'` (AGP 9 needs build tools 36).

    The Flutter 3.50 template sets no buildToolsVersion and lets AGP
    pick its default (36.0.0 under AGP 9). Idempotent: a second run
    (line already gone) changes nothing and exits 0. Fails loudly
    if the line names any other version.
    """
    src = gradle.read_text(encoding="utf-8")
    m = re.search(
        r"(?m)^[ \t]*buildToolsVersion\s+['\"]([^'\"]+)['\"][ \t]*\n",
        src,
    )
    if not m:
        print(f"no buildToolsVersion line in {gradle}")
        return 0
    if m.group(1) != "28.0.3":
        fail(
            f"unexpected buildToolsVersion '{m.group(1)}' in {gradle}; "
            f"expected 28.0.3 (or no buildToolsVersion line)"
        )
    new_src = src[: m.start()] + src[m.end():]
    _write_if_changed(gradle, src, new_src,
                      "removed buildToolsVersion '28.0.3'")
    return 0


def is_path_plugin(app_dir):
    """True when pag is vendored as a local path plugin (plugins/pag).

    The vendored plugin already carries the AGP 9 fixes and the v2
    embedding, so there is no pub-cache copy to patch.
    """
    return (app_dir / "plugins" / "pag" / "android" / "build.gradle").is_file()


def main():
    app_dir = Path.cwd()
    # Generated artwork (v1.7.0): decode the base64 .webp images first
    # so the rest of the build sees the real asset files.
    decode_generated_assets(app_dir)
    if is_path_plugin(app_dir):
        # No pub-cache pag copy to patch, but the vendored copy's
        # compileSdk (34) is below the 36 floor that
        # flutter_plugin_android_lifecycle requires of consumers,
        # so raise the vendored copy too, then sweep the rest.
        vendored = app_dir / "plugins" / "pag" / "android" / "build.gradle"
        if raise_compile_sdk_file(vendored):
            print(f"raised vendored pag compileSdk to {TARGET_COMPILE_SDK}")
        else:
            print(
                f"vendored pag compileSdk already >= {TARGET_COMPILE_SDK}; "
                f"pub-cache pag steps skipped (path plugin)"
            )
        sweep_plugins_compile_sdk(app_dir)
        return 0
    plugin = plugin_dir(pub_cache_dir())
    gradle = plugin / "android" / "build.gradle"
    namespace = plugin_namespace(plugin)
    agp_version, kotlin_version = expected_versions(Path.cwd())
    src = gradle.read_text(encoding="utf-8")

    if re.search(
        r"(?m)^\s*namespace\s+['\"]" + re.escape(namespace) + r"['\"]", src
    ):
        print(f"pag namespace already set ('{namespace}') in {gradle}")
    else:
        if re.search(r"(?m)^\s*namespace\s+", src):
            fail(
                f"a different namespace is already set in {gradle}; "
                f"refusing to change it"
            )

        m = re.search(r"(?m)^android\s*\{\s*$", src)
        if not m:
            fail(f"expected 'android {{' block not found in {gradle}")

        src = src[: m.end()] + f"\n    namespace '{namespace}'" + src[m.end():]
        if not os.access(gradle, os.W_OK):
            os.chmod(gradle, 0o644)
        gradle.write_text(src, encoding="utf-8")
        print(f"patched {gradle}: namespace '{namespace}'")

    fix_repositories(gradle)
    bump_agp_classpath(gradle, agp_version)
    bump_kotlin_classpath(gradle, kotlin_version)
    remove_kotlin_android_apply(gradle)
    align_jvm_targets(gradle)
    remove_build_tools_version(gradle)
    raise_compile_sdk(gradle)
    sweep_plugins_compile_sdk(app_dir)
    return 0


if __name__ == "__main__":
    sys.exit(main())
