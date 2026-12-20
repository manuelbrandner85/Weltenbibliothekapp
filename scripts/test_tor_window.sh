#!/usr/bin/env bash
# Opens checked onion pages in DoorActivity on an emulator (root adb, the
# activity is not exported) and fails when no page comes up over Tor.
set -euo pipefail
mkdir -p torbilder
SDK="${ANDROID_HOME:-$ANDROID_SDK_ROOT}"
export PATH="$SDK/cmdline-tools/latest/bin:$SDK/platform-tools:$SDK/emulator:$PATH"
export ANDROID_AVD_HOME="$HOME/.android/avd"; mkdir -p "$ANDROID_AVD_HOME"
IMG='system-images;android-34;google_apis;x86_64'
yes | sdkmanager --licenses >/dev/null 2>&1 || true
sdkmanager 'emulator' 'platform-tools' "$IMG" >/dev/null
echo no | avdmanager create avd -n tor -k "$IMG" -d pixel_6 --force >/dev/null
emulator -avd tor -no-window -no-audio -no-boot-anim -no-snapshot -gpu swiftshader_indirect -memory 3072 >torbilder/emulator.txt 2>&1 &
timeout 300 adb wait-for-device
timeout 300 bash -c 'until [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d "\r")" = 1 ]; do sleep 2; done'
adb root; sleep 3; adb wait-for-device
adb install -r build/app/outputs/flutter-apk/app-release.apk
PKG=com.myapp.mobile
adb logcat -c

open_page() { # name url host title
  adb shell am force-stop $PKG
  adb shell "am start -n $PKG/.DoorActivity --es url '$2' --es title '$4' --esal hosts '$3'"
  for i in $(seq 1 60); do
    sleep 3
    adb shell uiautomator dump /sdcard/u.xml >/dev/null 2>&1 || true
    adb exec-out cat /sdcard/u.xml > "torbilder/$1.xml" 2>/dev/null || true
    if grep -q "Noch einmal versuchen" "torbilder/$1.xml"; then break; fi
    if grep -q "android.webkit.WebView" "torbilder/$1.xml" && ! grep -qE "Tor-Netz|Verbunden\." "torbilder/$1.xml"; then
      sleep 6
      adb exec-out screencap -p > "torbilder/$1.png"
      echo "[OK] $1 nach $((i * 3)) s"; return 0
    fi
    [ "$i" = 3 ] && adb exec-out screencap -p > "torbilder/$1_start.png"
  done
  adb exec-out screencap -p > "torbilder/$1_fehler.png"
  echo "[X] $1 ging nicht auf"; return 1
}

T=2gzyxa5ihm7nsggfxnu52rck2vv4rvmdlkiu3zzui5du4xyclen53wid.onion
D=dwnewsgngmhlplxy6o2twtfgjnrnjxbegbwqx6wnotdhkzt562tszfid.onion
good=0
open_page tor "http://$T/index.html" "$T" "Tor-Projekt" && good=$((good + 1)) || true
open_page dw "http://www.$D/de" "$D" "Deutsche Welle" && good=$((good + 1)) || true

# An address that is not on the list must not open at all.
adb shell am force-stop $PKG
adb shell "am start -n $PKG/.DoorActivity --es url 'https://example.com/' --es title 'X' --esal hosts '$T'"
sleep 4
if adb shell dumpsys activity activities | grep -E "ResumedActivity" | grep -q DoorActivity; then
  echo "[X] fremde Adresse wurde geoeffnet"; good=0
fi

# The main app starts next to it.
adb shell "am start -n $PKG/.MainActivity"; sleep 25
adb exec-out screencap -p > torbilder/app.png
adb logcat -d > torbilder/logcat.txt
grep -E "FATAL EXCEPTION" -A12 torbilder/logcat.txt && { echo "[X] Absturz"; exit 1; }
grep -iE "PhoneAccount|callkit" torbilder/logcat.txt | head -10 || true
[ "$good" -ge 1 ] || exit 1
