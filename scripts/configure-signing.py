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

KOTLIN_LOADER = (
    'val keystoreProperties = java.util.Properties()\n'
    'val keystorePropertiesFile = rootProject.file("key.properties")\n'
    "if (keystorePropertiesFile.exists()) {\n"
    "    keystoreProperties.load(java.io.FileInputStream(keystorePropertiesFile))\n"
    "}\n\n"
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

    if "signingConfigs.release" in src or 'create("release")' in src:
        print("release signing already configured")
        sys.exit(0)

    loader = KOTLIN_LOADER if kotlin else GROOVY_LOADER
    old_block = KOTLIN_OLD_BLOCK if kotlin else GROOVY_OLD_BLOCK
    new_block = KOTLIN_NEW_BLOCK if kotlin else GROOVY_NEW_BLOCK

    if "keystoreProperties" not in src:
        src = src.replace("android {", loader + "android {", 1)

    if old_block not in src:
        print(
            f"ERROR: expected release buildTypes block not found in {path}",
            file=sys.stderr,
        )
        sys.exit(1)
    src = src.replace(old_block, new_block, 1)

    Path(path).write_text(src)
    print("release signing configured (upload keystore)")


if __name__ == "__main__":
    main()
