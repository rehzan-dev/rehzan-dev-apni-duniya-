"""Patch the `pag` plugin's android/build.gradle so the CI release build
configures under Android Gradle Plugin 8.x.

pag 1.0.7 is the latest version on pub.dev (checked 2026-12-09; no newer
release exists), and it ships an android/build.gradle with no `namespace`,
so AGP 8.x refuses to configure the ':pag' module:

    A problem occurred configuring project ':pag'.
    > Could not create an instance of type
      com.android.build.api.variant.impl.LibraryVariantBuilderImpl.
    > Namespace not specified. Specify a namespace in the module's
      build file.

This script adds `namespace '<package>'` inside the plugin's `android {`
block, using the package declared in the plugin's own
AndroidManifest.xml (com.example.flutter_pag_plugin). It is idempotent:
re-running it after a successful patch exits 0 without changing the
file, and it fails loudly if the plugin or the expected content is
not found, so a future pag release that changes its layout can never
silently pass.

Run after `flutter pub get` (which populates the pub cache), before
`flutter build apk`. The pub cache is located the same way Flutter
locates it: $PUB_CACHE if set, otherwise ~/.pub-cache. No username
or home path is hardcoded.

It also aligns the plugin's JVM targets to Java 17: the stock pag
1.0.7 build.gradle compiles Java at 1.8 while its Kotlin compilation
defaults to JVM target 17, and AGP refuses to build the module when
the two disagree:

    'compileReleaseJavaWithJavac' task (current target is 1.8) and
    'compileReleaseKotlin' task (current target is 17) jvm target
    compatibility should be set to the same Java version.

So compileOptions source/targetCompatibility are set to
JavaVersion.VERSION_17 and a kotlinOptions block with
jvmTarget = '17' is added (or updated) inside `android {`. Both
steps are idempotent and fail loudly on unexpected layouts.

It also raises the plugin's compileSdkVersion from 30 to 34: the
plugin's own resources use `android:attr/lStar`, which only exists
from Android API 31 onward, so resource linking
(`:pag:verifyReleaseResources`) fails when the module compiles
against SDK 30:

    ERROR: .../build/pag/intermediates/merged_res/release/values/
    values.xml:195: AAPT: error: resource android:attr/lStar
    not found.

34 matches the app project's compile SDK (Flutter 3.24.5
default). This step is idempotent and fails loudly if the
compileSdkVersion line is missing or says something unexpected.
"""

import os
import re
import sys
from pathlib import Path

PLUGIN = "pag"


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


def _align_kotlin_options(src, gradle):
    """Set kotlinOptions jvmTarget to '17'.

    Returns (new_src, changed). Creates the block (just inside
    `android {`) if the file lacks it; fails loudly if the block
    exists without a jvmTarget line or with an unexpected value.
    """
    m = re.search(r"(?m)^\s*kotlinOptions\s*\{\s*$", src)
    if not m:
        open_m = re.search(r"(?m)^android\s*\{\s*$", src)
        if not open_m:
            fail(f"expected 'android {{' block not found in {gradle}")
        block = "\n    kotlinOptions {\n        jvmTarget = '17'\n    }"
        return src[: open_m.end()] + block + src[open_m.end():], True

    span = _block_span(src, m)
    if span is None:
        fail(f"unterminated kotlinOptions block in {gradle}")
    body = src[span[0]:span[1]]
    jm = re.search(r"jvmTarget\s*=?\s*['\"]([^'\"]+)['\"]", body)
    if not jm:
        fail(f"expected jvmTarget line inside kotlinOptions in {gradle}")
    val = jm.group(1)
    if val == "17":
        return src, False
    if val != "1.8":
        fail(
            f"unexpected jvmTarget '{val}' in {gradle}; "
            f"expected '1.8' or '17'"
        )
    body = body[: jm.start(1)] + "17" + body[jm.end(1):]
    return src[: span[0]] + body + src[span[1]:], True


def _raise_compile_sdk(src, gradle):
    """Set compileSdkVersion 30 -> 34.

    Returns (new_src, changed). The plugin's resources use
    android:attr/lStar (API 31+), so compiling against SDK 30
    fails resource linking (:pag:verifyReleaseResources). Fails
    loudly if the compileSdkVersion line is missing or says
    something other than 30 or 34.
    """
    m = re.search(r"(?m)^(\s*compileSdkVersion\s+)(\d+)\s*$", src)
    if not m:
        fail(f"expected 'compileSdkVersion <n>' line not found in {gradle}")
    ver = m.group(2)
    if ver == "34":
        return src, False
    if ver != "30":
        fail(
            f"unexpected compileSdkVersion '{ver}' in {gradle}; "
            f"expected 30 or 34"
        )
    return src[: m.start(2)] + "34" + src[m.end(2):], True


def raise_compile_sdk(gradle):
    """Raise the plugin's compileSdkVersion to 34 (lStar fix).

    Idempotent: a second run changes nothing and exits 0.
    """
    src = gradle.read_text(encoding="utf-8")
    src, changed = _raise_compile_sdk(src, gradle)
    if changed:
        if not os.access(gradle, os.W_OK):
            os.chmod(gradle, 0o644)
        gradle.write_text(src, encoding="utf-8")
        print(f"raised compileSdkVersion to 34 in {gradle}")
    else:
        print(f"compileSdkVersion already 34 in {gradle}")
    return 0


def align_jvm_targets(gradle):
    """Align the plugin's JVM targets to Java 17 (AGP 8.x / JDK 17 CI).

    Idempotent: a second run changes nothing and exits 0.
    """
    src = gradle.read_text(encoding="utf-8")
    changed_any = False
    src, changed = _align_compile_options(src, gradle)
    changed_any = changed_any or changed
    src, changed = _align_kotlin_options(src, gradle)
    changed_any = changed_any or changed
    if changed_any:
        if not os.access(gradle, os.W_OK):
            os.chmod(gradle, 0o644)
        gradle.write_text(src, encoding="utf-8")
        print(f"aligned JVM targets to 17 in {gradle}")
    else:
        print(f"JVM targets already 17 in {gradle}")
    return 0


def main():
    plugin = plugin_dir(pub_cache_dir())
    gradle = plugin / "android" / "build.gradle"
    namespace = plugin_namespace(plugin)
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

    align_jvm_targets(gradle)
    raise_compile_sdk(gradle)
    return 0


if __name__ == "__main__":
    sys.exit(main())
