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


def main():
    plugin = plugin_dir(pub_cache_dir())
    gradle = plugin / "android" / "build.gradle"
    namespace = plugin_namespace(plugin)
    src = gradle.read_text(encoding="utf-8")

    if re.search(
        r"(?m)^\s*namespace\s+['\"]" + re.escape(namespace) + r"['\"]", src
    ):
        print(f"pag namespace already set ('{namespace}') in {gradle}")
        return 0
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
    return 0


if __name__ == "__main__":
    sys.exit(main())
