"""Patch the Flutter-generated android/app/build.gradle[.kts] so the
release build is signed with the upload keystore from
android/key.properties.

Flutter 3.24's Groovy template signs release with the debug keys by
default ("Signing with the debug keys for now") and does not generate
the keystoreProperties loader block at all, so writing key.properties
alone changes nothing. Flutter 3.50 generates a Kotlin DSL template
(build.gradle.kts) instead, with the same debug-signing default
(signingConfigs.getByName("debug")). This script supports both
templates: it adds the loader and switches the release build type to
signingConfigs.release. It fails loudly if the expected template text
is not found, so a template change can never silently ship a
debug-signed release again. It is idempotent: re-running it after a
successful patch exits 0 without changing the file.

Kotlin DSL notes (AGP 9, android.newDsl=true is the default):
- Fully-qualified `java.util.Properties()` / `java.io.FileInputStream`
  do NOT compile in a Gradle Kotlin DSL script: `java` resolves to
  the `java` plugin extension accessor, so `java.util` / `java.io`
  are "Unresolved reference". The classes must be imported and used
  unqualified instead.
- The `android { }` accessor is deprecated under AGP 9 and is
  replaced by configuring ApplicationExtension directly.
"""
import sys
from pathlib import Path

GROOVY_PATH = "android/app/build.gradle"
KOTLIN_PATH = "android/app/build.gradle.kts"

GROOVY_LOADER = (
    "def keystoreProperties = new Properties()\n"
    "def keystorePropertiesFile = rootProject.file('key.properties')\n"
    "if (keystorePropertiesFile.exists()) {\n"
    "    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))\n"
    "}\n\n"
)

GROOVY_OLD_BLOCK = (
    "    buildTypes {\n"
    "        release {\n"
    "            // TODO: Add your own signing config for the release build.\n"
    "            // Signing with the debug keys for now, so `flutter run --release` works.\n"
    "            signingConfig = signingConfigs.debug\n"
    "        }\n"
    "    }"
)

GROOVY_NEW_BLOCK = (
    "    signingConfigs {\n"
    "        release {\n"
    "            keyAlias keystoreProperties['keyAlias']\n"
    "            keyPassword keystoreProperties['keyPassword']\n"
    "            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null\n"
    "            storePassword keystoreProperties['storePassword']\n"
    "        }\n"
    "    }\n"
    "    buildTypes {\n"
    "        release {\n"
    "            signingConfig = signingConfigs.release\n"
    "        }\n"
    "    }"
)

# Imports for the Kotlin loader. They must sit at the top of the
# build.gradle.kts file (before `plugins { }`): fully-qualified
# `java.util.Properties()` / `java.io.FileInputStream` do not compile
# in a Gradle Kotlin DSL script (see the module docstring).
KOTLIN_IMPORTS = (
    "import java.io.FileInputStream\n"
    "import java.util.Properties\n"
)

KOTLIN_LOADER = (
    "val keystoreProperties = Properties()\n"
    'val keystorePropertiesFile = rootProject.file("key.properties")\n'
    "if (keystorePropertiesFile.exists()) {\n"
    "    keystoreProperties.load(FileInputStream(keystorePropertiesFile))\n"
    "}\n\n"
)

# AGP 9 (android.newDsl=true, the default) deprecates the `android { }`
# accessor in Kotlin DSL scripts. The template's android block is
# configured through ApplicationExtension directly instead.
KOTLIN_ANDROID_OPEN = (
    "configure<com.android.build.api.dsl.ApplicationExtension> {"
)

# Loader lines written by the pre-AGP-9 version of this script, which
# do not compile under AGP 9. Repaired in place if found.
KOTLIN_BROKEN_LOADER_LINES = (
    (
        "val keystoreProperties = java.util.Properties()",
        "val keystoreProperties = Properties()",
    ),
    (
        "keystoreProperties.load(java.io.FileInputStream(keystorePropertiesFile))",
        "keystoreProperties.load(FileInputStream(keystorePropertiesFile))",
    ),
)

KOTLIN_OLD_BLOCK = (
    "    buildTypes {\n"
    "        release {\n"
    "            // TODO: Add your own signing config for the release build.\n"
    "            // Signing with the debug keys for now, so `flutter run --release` works.\n"
    '            signingConfig = signingConfigs.getByName("debug")\n'
    "        }\n"
    "    }"
)

KOTLIN_NEW_BLOCK = (
    "    signingConfigs {\n"
    '        create("release") {\n'
    '            keyAlias = keystoreProperties["keyAlias"] as String\n'
    '            keyPassword = keystoreProperties["keyPassword"] as String\n'
    '            storeFile = keystoreProperties["storeFile"]?.let { file(it as String) }\n'
    '            storePassword = keystoreProperties["storePassword"] as String\n'
    "        }\n"
    "    }\n"
    "    buildTypes {\n"
    "        release {\n"
    '            signingConfig = signingConfigs.getByName("release")\n'
    "        }\n"
    "    }"
)


def main():
    if Path(KOTLIN_PATH).is_file():
        path, kotlin = KOTLIN_PATH, True
    elif Path(GROOVY_PATH).is_file():
        path, kotlin = GROOVY_PATH, False
    else:
        print(
            "ERROR: neither android/app/build.gradle.kts nor "
            "android/app/build.gradle found",
            file=sys.stderr,
        )
        sys.exit(1)

    src = Path(path).read_text()

    if kotlin:
        # Repair a loader written by the pre-AGP-9 version of this script.
        for broken, fixed in KOTLIN_BROKEN_LOADER_LINES:
            if broken in src:
                src = src.replace(broken, fixed, 1)
        # The imports must sit at the top of the file (before `plugins { }`).
        missing_imports = [
            line for line in KOTLIN_IMPORTS.splitlines() if line and line not in src
        ]
        if missing_imports:
            src = "\n".join(missing_imports) + "\n\n" + src

    if "signingConfigs.release" in src or 'create("release")' in src:
        # Already configured, unless this is a file patched by the old
        # version of this script: its deprecated `android { }` accessor
        # still needs converting, which the code below does before
        # writing. A second run of this version is a no-op.
        if not kotlin or KOTLIN_ANDROID_OPEN in src:
            print("release signing already configured")
            sys.exit(0)

    loader = KOTLIN_LOADER if kotlin else GROOVY_LOADER
    old_block = KOTLIN_OLD_BLOCK if kotlin else GROOVY_OLD_BLOCK
    new_block = KOTLIN_NEW_BLOCK if kotlin else GROOVY_NEW_BLOCK

    if kotlin:
        # The template's android block is configured through
        # ApplicationExtension directly (AGP 9 deprecates `android { }`
        # in Kotlin DSL scripts). The loader goes immediately before it.
        if "keystoreProperties" not in src:
            if "android {" not in src:
                print(
                    f"ERROR: expected 'android {{' block not found in {path}",
                    file=sys.stderr,
                )
                sys.exit(1)
            src = src.replace("android {", loader + KOTLIN_ANDROID_OPEN, 1)
        elif KOTLIN_ANDROID_OPEN not in src:
            if "android {" not in src:
                print(
                    f"ERROR: expected 'android {{' block not found in {path}",
                    file=sys.stderr,
                )
                sys.exit(1)
            src = src.replace("android {", KOTLIN_ANDROID_OPEN, 1)
    elif "keystoreProperties" not in src:
        src = src.replace("android {", loader + "android {", 1)

    if old_block in src:
        src = src.replace(old_block, new_block, 1)
    elif new_block not in src:
        # Neither the template block nor an already-patched block: the
        # template changed in a way this script does not understand.
        print(
            f"ERROR: expected release buildTypes block not found in {path}",
            file=sys.stderr,
        )
        sys.exit(1)
    # else: the release block is already patched (e.g. by the old version
    # of this script) — nothing more to do there.

    Path(path).write_text(src)
    print("release signing configured (upload keystore)")


if __name__ == "__main__":
    main()
