#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

STAMP="$(date +%Y%m%d-%H%M%S)"
OUT_DIR="$ROOT/artifacts/android/$STAMP"
mkdir -p "$OUT_DIR"

# Samsung Secure Folder / Work Profile may use a restricted user such as 150.
# ADB shell often cannot inspect that restricted profile. The main phone profile
# is user 0 and is therefore the safe default.
ANDROID_USER_ID="${DAYMARK_USER_ID:-0}"

find_adb() {
  local candidate

  candidate="$(command -v adb || true)"
  if [[ -n "$candidate" && -x "$candidate" ]]; then
    echo "$candidate"
    return 0
  fi

  for candidate in \
    "$HOME/.pyside6_android_deploy/android-sdk/platform-tools/adb" \
    "$HOME/Library/Android/sdk/platform-tools/adb"; do
    if [[ -x "$candidate" ]]; then
      echo "$candidate"
      return 0
    fi
  done

  return 1
}

ADB="$(find_adb || true)"
[[ -n "$ADB" && -x "$ADB" ]] || {
  echo "adb was not found. Android platform-tools must be installed." >&2
  exit 1
}

"$ADB" start-server >/dev/null

DEVICE_COUNT="$("$ADB" devices | awk 'NR>1 && $2=="device" {count++} END {print count+0}')"
if [[ "$DEVICE_COUNT" -eq 0 ]]; then
  "$ADB" devices -l
  echo "No authorized phone was found. Unlock the phone and allow USB debugging." >&2
  exit 1
fi

if [[ "$DEVICE_COUNT" -gt 1 && -z "${ANDROID_SERIAL:-}" ]]; then
  "$ADB" devices -l
  echo "More than one device is connected. Set ANDROID_SERIAL before running." >&2
  echo 'Example: ANDROID_SERIAL="DEVICE_SERIAL" ./scripts/03_collect_installed_app_evidence.sh' >&2
  exit 1
fi

echo "Step 1/4: Finding the installed Daymark app"
echo "Android user profile: $ANDROID_USER_ID"

# Record the visible Android users for diagnostics, but never fail because a
# protected Samsung profile cannot be inspected.
"$ADB" shell pm list users > "$OUT_DIR/android_users.txt" 2>&1 || true
"$ADB" shell am get-current-user > "$OUT_DIR/current_android_user.txt" 2>&1 || true

list_third_party_packages() {
  # Different Android versions accept the options in slightly different order.
  "$ADB" shell pm list packages -3 --user "$ANDROID_USER_ID" 2>/dev/null \
    || "$ADB" shell pm list packages --user "$ANDROID_USER_ID" -3 2>/dev/null \
    || "$ADB" shell cmd package list packages -3 --user "$ANDROID_USER_ID" 2>/dev/null \
    || "$ADB" shell cmd package list packages --user "$ANDROID_USER_ID" -3 2>/dev/null
}

package_path() {
  local package_name="$1"

  "$ADB" shell pm path --user "$ANDROID_USER_ID" "$package_name" 2>/dev/null \
    || "$ADB" shell pm path "$package_name" --user "$ANDROID_USER_ID" 2>/dev/null \
    || "$ADB" shell cmd package path --user "$ANDROID_USER_ID" "$package_name" 2>/dev/null
}

PACKAGE="${DAYMARK_PACKAGE:-}"

PACKAGE_LIST="$(list_third_party_packages | tr -d '\r' || true)"
printf '%s\n' "$PACKAGE_LIST" > "$OUT_DIR/third_party_packages_user_${ANDROID_USER_ID}.txt"

if [[ -z "$PACKAGE" ]]; then
  MATCHES="$(printf '%s\n' "$PACKAGE_LIST" \
    | sed 's/^package://' \
    | grep -i 'daymark' || true)"

  MATCH_COUNT="$(printf '%s\n' "$MATCHES" | awk 'NF {count++} END {print count+0}')"

  if [[ "$MATCH_COUNT" -eq 1 ]]; then
    PACKAGE="$(printf '%s\n' "$MATCHES" | awk 'NF {print; exit}')"
  elif [[ "$MATCH_COUNT" -gt 1 ]]; then
    echo "More than one Daymark-related package was found:"
    printf '%s\n' "$MATCHES"
    echo
    read -r -p "Enter the full package name of the installed app: " PACKAGE
  fi
fi

# Try common package IDs used by PySide6/Buildozer projects.
if [[ -z "$PACKAGE" ]]; then
  for candidate in \
    "org.test.daymark" \
    "org.qtproject.example.daymark" \
    "org.qtproject.example.Daymark" \
    "com.daymark.app" \
    "com.aliebrahiminiya.daymark"; do
    if package_path "$candidate" | grep -q '^package:'; then
      PACKAGE="$candidate"
      break
    fi
  done
fi

if [[ -z "$PACKAGE" ]]; then
  echo "The Daymark package was not found automatically for user $ANDROID_USER_ID."
  echo
  echo "The list of accessible packages was saved to:"
  echo "  $OUT_DIR/third_party_packages_user_${ANDROID_USER_ID}.txt"
  echo
  read -r -p "Enter the full package name of the Daymark app: " PACKAGE
fi

[[ -n "$PACKAGE" ]] || {
  echo "No package name was entered." >&2
  exit 1
}

PACKAGE_PATH="$(package_path "$PACKAGE" | tr -d '\r' || true)"
if ! printf '%s\n' "$PACKAGE_PATH" | grep -q '^package:'; then
  echo "The package is not installed for Android user $ANDROID_USER_ID, or its name is wrong:"
  echo "  $PACKAGE"
  echo
  echo "If the app is only installed in Secure Folder or a work profile,"
  echo "Samsung may block ADB access to that profile."
  echo "In that case the app must be installed in the main profile of the phone."
  exit 1
fi

printf '%s\n' "$PACKAGE_PATH" > "$OUT_DIR/installed_package_path.txt"
echo "Package: $PACKAGE"

echo "Step 2/4: Recording the initial state and launching the installed app"

"$ADB" logcat -c || true

resolve_activity() {
  "$ADB" shell cmd package resolve-activity \
    --brief \
    --user "$ANDROID_USER_ID" \
    "$PACKAGE" 2>/dev/null \
    | tr -d '\r' \
    | tail -n 1
}

COMPONENT="$(resolve_activity || true)"

if [[ "$COMPONENT" == */* ]]; then
  "$ADB" shell am force-stop --user "$ANDROID_USER_ID" "$PACKAGE" || true
  "$ADB" shell am start \
    --user "$ANDROID_USER_ID" \
    -W \
    -n "$COMPONENT" > "$OUT_DIR/launch_output.txt" 2>&1
else
  # Fallback for Android versions where resolve-activity returns no component.
  "$ADB" shell monkey \
    --user "$ANDROID_USER_ID" \
    -p "$PACKAGE" \
    -c android.intent.category.LAUNCHER \
    1 > "$OUT_DIR/launch_output.txt" 2>&1 || {
      echo "Launching the app automatically failed."
      echo "Open Daymark from the phone launcher, then press Enter."
      read -r
    }
fi

sleep 4

echo "Step 3/4: Collecting phone and app details"

"$ADB" devices -l > "$OUT_DIR/devices.txt"
"$ADB" shell getprop > "$OUT_DIR/android_getprop.txt"
"$ADB" shell wm size > "$OUT_DIR/screen_size.txt"
"$ADB" shell wm density > "$OUT_DIR/screen_density.txt"
"$ADB" shell dumpsys package "$PACKAGE" > "$OUT_DIR/installed_package_details.txt"
"$ADB" shell dumpsys window windows > "$OUT_DIR/window_state.txt" 2>/dev/null || true
"$ADB" shell dumpsys activity activities > "$OUT_DIR/activity_state.txt" 2>/dev/null || true
"$ADB" logcat -d > "$OUT_DIR/logcat_after_launch.txt" || true

echo "Step 4/4: Taking a screenshot and writing the report"

"$ADB" exec-out screencap -p > "$OUT_DIR/daymark_installed_app.png"

MANUFACTURER="$("$ADB" shell getprop ro.product.manufacturer | tr -d '\r')"
MODEL="$("$ADB" shell getprop ro.product.model | tr -d '\r')"
ANDROID_VERSION="$("$ADB" shell getprop ro.build.version.release | tr -d '\r')"
SDK_VERSION="$("$ADB" shell getprop ro.build.version.sdk | tr -d '\r')"
ABI="$("$ADB" shell getprop ro.product.cpu.abi | tr -d '\r')"
SCREEN_SIZE="$(tr -d '\r' < "$OUT_DIR/screen_size.txt" | tr '\n' ' ')"
SCREEN_DENSITY="$(tr -d '\r' < "$OUT_DIR/screen_density.txt" | tr '\n' ' ')"
VERSION_NAME="$("$ADB" shell dumpsys package "$PACKAGE" \
  | sed -n 's/^[[:space:]]*versionName=//p' \
  | head -n 1 \
  | tr -d '\r')"
VERSION_CODE="$("$ADB" shell dumpsys package "$PACKAGE" \
  | sed -n 's/.*versionCode=\([^[:space:]]*\).*/\1/p' \
  | head -n 1 \
  | tr -d '\r')"
COMMIT="$(git rev-parse --short HEAD 2>/dev/null || echo unknown)"
CURRENT_USER="$(tr -d '\r\n' < "$OUT_DIR/current_android_user.txt" 2>/dev/null || echo unknown)"

cat > "$OUT_DIR/INSTALLED_APP_DEVICE_REPORT.md" <<EOF
# Installed Daymark App and Android Device Report

- Collected at: $(date -Iseconds)
- Repository commit: $COMMIT
- Android user checked: $ANDROID_USER_ID
- Active Android user when connected: $CURRENT_USER
- Package: $PACKAGE
- App version: ${VERSION_NAME:-unknown}
- Version code: ${VERSION_CODE:-unknown}
- Device: $MANUFACTURER $MODEL
- Android: $ANDROID_VERSION
- Android SDK: $SDK_VERSION
- ABI: $ABI
- Screen size: $SCREEN_SIZE
- Screen density: $SCREEN_DENSITY

## Steps performed

- Confirmed that the package is installed for Android user $ANDROID_USER_ID.
- Launched the installed Daymark build without building or reinstalling it.
- Collected the package and device details.
- Saved Logcat after launching the app.
- Saved the activity and window state.
- Took a screenshot of the installed app.

## Evidence files

- \`android_users.txt\`
- \`current_android_user.txt\`
- \`devices.txt\`
- \`android_getprop.txt\`
- \`screen_size.txt\`
- \`screen_density.txt\`
- \`installed_package_path.txt\`
- \`installed_package_details.txt\`
- \`activity_state.txt\`
- \`window_state.txt\`
- \`logcat_after_launch.txt\`
- \`daymark_installed_app.png\`

## Result

The app that was already installed on the phone was found and launched, and the device and runtime evidence was collected without building or reinstalling an APK.
EOF

echo
echo "Evidence for the installed app was collected successfully."
echo "Report:"
echo "  $OUT_DIR/INSTALLED_APP_DEVICE_REPORT.md"
echo "Screenshot:"
echo "  $OUT_DIR/daymark_installed_app.png"
