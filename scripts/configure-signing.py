"""Patch the Flutter-generated android/app/build.gradle so the release
build is signed with the upload keystore from android/key.properties.

Flutter 3.24's template signs release with the debug keys by default
("Signing with the debug keys for now") and does not generate the
keystoreProperties loader block at all, so writing key.properties
alone changes nothing. This script adds the loader and switches the
release build type to signingConfigs.release. It fails loudly if the
expected template text is not found, so a template change can never
silently ship a debug-signed release again.
"""
import sys

path = "android/app/build.gradle"
with open(path) as f:
    src = f.read()

if "signingConfigs.release" in src:
    print("release signing already configured")
    sys.exit(0)

if "keystoreProperties" not in src:
    loader = (
        "def keystoreProperties = new Properties()\n"
        "def keystorePropertiesFile = rootProject.file('key.properties')\n"
        "if (keystorePropertiesFile.exists()) {\n"
        "    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))\n"
        "}\n\n"
    )
    src = src.replace("android {", loader + "android {", 1)

old_block = (
    "    buildTypes {\n"
    "        release {\n"
    "            // TODO: Add your own signing config for the release build.\n"
    "            // Signing with the debug keys for now, so `flutter run --release` works.\n"
    "            signingConfig = signingConfigs.debug\n"
    "        }\n"
    "    }"
)
new_block = (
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
if old_block not in src:
    print("ERROR: expected release buildTypes block not found in android/app/build.gradle", file=sys.stderr)
    sys.exit(1)
src = src.replace(old_block, new_block, 1)

with open(path, "w") as f:
    f.write(src)
print("release signing configured (upload keystore)")
