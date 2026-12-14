# Isolated development build

Use a verified SDK android.jar and R8/D8 jar, local AAPT, Java, zipalign and apksigner. The script requires explicit file hashes and source revision. Build locally, keep the development key private, and inspect receipts before any TV installation. This is not a Gradle build or release-signing process. No automatic install, upload or device commands.

The Android SDK platform 35 archive and R8 8.9.35 were acquired from Google's official repository and checked against provider checksums. Use local measured SHA-256 of android.jar (not the enclosing archive) for --sdk-sha256. Keep the firmware reserve at least 6 GiB before builds.
