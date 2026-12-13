# Deployment and DevOps in Daymark

## 1. Deployment

Daymark has been installed and run as an Android app on a real phone. The app does not need a server or a network
connection for normal use and keeps its data in a local SQLite database.

On Android, the running app checks for due reminders locally and displays an in-app message.
Reminders do not appear in the system notification tray or wake the app after it has closed.

### Build an ARM64 debug APK

Use a Linux or macOS build host with Python 3.11, JDK 21, and the
[Buildozer host prerequisites](https://buildozer.readthedocs.io/en/latest/installation.html).
For this Qt 6.11.1 configuration, use Android SDK Platform 36, Build-Tools 36.0.0, Platform-Tools,
and NDK 27.2.12479018 (r27c). The [Qt 6.11 Android guide](https://doc.qt.io/qt-6.11/android-configure-dev-environment.html)
covers SDK and NDK setup.

Obtain matching PySide6 and Shiboken6 **6.11.1** wheels for Android **aarch64** from the
[Qt for Python Android deployment guide](https://doc.qt.io/qtforpython-6.11/deployment/deployment-pyside6-android-deploy.html).
The Android wheels are inputs to the packaging tool. Install the desktop PySide6 package in the build
environment.

From the clone root, next to `main.py`:

```bash
python3.11 -m venv ../daymark-android-env
source ../daymark-android-env/bin/activate
python -m pip install PySide6==6.11.1 buildozer==1.5.0 cython==0.29.33

sdk_dir=/absolute/path/to/Android/sdk
ndk_dir="$sdk_dir/ndk/27.2.12479018"
pyside_wheel=/absolute/path/to/the/android/PySide6-wheel.whl
shiboken_wheel=/absolute/path/to/the/android/Shiboken6-wheel.whl

python tools/patch_android_deploy.py
python tools/write_pysidedeploy_spec.py \
  --project "$PWD" --python "$(command -v python)" \
  --pyside-wheel "$pyside_wheel" --shiboken-wheel "$shiboken_wheel" \
  --sdk "$sdk_dir" --ndk "$ndk_dir"

DAYMARK_OFFLINE_ANDROID_SDK=1 pyside6-android-deploy --config-file pysidedeploy.spec \
  --sdk-path "$sdk_dir" --ndk-path "$ndk_dir" --keep-deployment-files
python tools/verify_apk.py --project "$PWD"
```

The patch pins the APK to CPython 3.11.15 and Android API 36 with a minimum of API 28.
The deployment command uses the installed SDK. A first build may still need Internet access for the
Python-for-Android, Gradle, and native build dependencies.

The verifier writes `dist-android/Daymark-debug-arm64-v8a.apk`. On an ARM64 Android device with
USB debugging enabled, run:

```bash
"$sdk_dir/platform-tools/adb" install -r dist-android/Daymark-debug-arm64-v8a.apk
```

## 2. Startup sequence

- `main.py` starts the app.
- The Qt application and its event filters are set up.
- The database is opened in the app's data folder.
- The schema is created and migrations are applied.
- The main window and the views are shown.
- Unhandled crashes are written to a log file.

## 3. Device evidence

The script `scripts/03_collect_installed_app_evidence.sh` finds the installed Daymark app on a connected phone,
launches it and records:

- Package name
- Version name and version code
- Phone model
- Android version
- ABI
- Screen size and density
- Logcat
- Activity state
- Window state
- A screenshot of the app

This works on the already installed app; it does not build or reinstall anything.

## 4. Continuous integration

GitHub Actions runs the compile, quality, test, coverage and security checks. The local script
`scripts/02_verify_project.sh` runs the same checks in the development environment.

## 5. Monitoring and logging

- Crash logs are written to the app's data folder.
- Logcat is collected to inspect Android runtime behaviour.
- Test and coverage results are saved as local artifacts.
- Device evidence is stored with a timestamp.

## 6. Maintenance

- Migrations apply schema changes to existing databases.
- Indexes and `PRAGMA optimize` keep SQLite fast.
- Transactions prevent partially written data.
- Regression tests prevent fixed bugs from coming back.
- The repository keeps source, tests, documentation and CI in one place.

## 7. Result

The Android build ran on a phone, data was preserved, and all functional and manual scenarios passed.
