"""Prepares the Android project that `flutter create` generated.

Run from the project root AFTER `flutter create . --platforms=android ...`:
    python3 tools/setup_android.py

It is safe to run more than once. It:
  1. adds the notification permissions + receivers to AndroidManifest.xml
  2. enables core-library desugaring (needed by flutter_local_notifications)
  3. sets the app name and copies the launcher icons
  4. removes the default counter-app test that `flutter create` adds
"""
import pathlib
import re
import shutil
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
APP = ROOT / "android" / "app"


def fail(msg):
    sys.exit("setup_android.py: " + msg)


def patch_manifest():
    path = APP / "src" / "main" / "AndroidManifest.xml"
    if not path.exists():
        fail("AndroidManifest.xml not found - run `flutter create` first")
    txt = path.read_text()

    if "ScheduledNotificationReceiver" not in txt:
        perms = (
            '    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>\n'
            '    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>\n'
            '    <uses-permission android:name="android.permission.VIBRATE"/>\n'
        )
        receivers = (
            '        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />\n'
            '        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ActionBroadcastReceiver" />\n'
            '        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">\n'
            "            <intent-filter>\n"
            '                <action android:name="android.intent.action.BOOT_COMPLETED"/>\n'
            '                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>\n'
            '                <action android:name="android.intent.action.QUICKBOOT_POWERON"/>\n'
            '                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>\n'
            "            </intent-filter>\n"
            "        </receiver>\n"
        )
        if "<application" not in txt or "</application>" not in txt:
            fail("unexpected AndroidManifest.xml layout")
        txt = txt.replace("<application", perms + "    <application", 1)
        txt = txt.replace("</application>", receivers + "    </application>", 1)

    txt = re.sub(r'android:label="[^"]*"', 'android:label="Water Reminder"', txt, count=1)
    path.write_text(txt)
    print("manifest patched")


def patch_gradle():
    kts = APP / "build.gradle.kts"
    groovy = APP / "build.gradle"
    if kts.exists():
        f, is_kts = kts, True
    elif groovy.exists():
        f, is_kts = groovy, False
    else:
        fail("android/app/build.gradle(.kts) not found")

    s = f.read_text()
    if "coreLibraryDesugaring" in s:
        print("gradle already patched")
        return

    flag = (
        "isCoreLibraryDesugaringEnabled = true"
        if is_kts
        else "coreLibraryDesugaringEnabled true"
    )
    s, n = re.subn(r"(compileOptions\s*\{)", r"\1\n        " + flag, s, count=1)
    if n != 1:
        fail("compileOptions block not found in " + f.name)

    if is_kts:
        s += '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")\n}\n'
    else:
        s += "\ndependencies {\n    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.0.4'\n}\n"
    f.write_text(s)
    print("gradle patched:", f.name)


def copy_icons():
    src = ROOT / "tools" / "icons"
    if not src.exists():
        print("no custom icons found, keeping the Flutter default")
        return
    for folder in src.iterdir():
        dest = APP / "src" / "main" / "res" / folder.name
        if dest.exists():
            shutil.copy(folder / "ic_launcher.png", dest / "ic_launcher.png")
    print("icons copied")


def remove_default_test():
    t = ROOT / "test" / "widget_test.dart"
    if t.exists() and "MyApp" in t.read_text():
        t.unlink()
        print("removed default widget_test.dart")


if __name__ == "__main__":
    patch_manifest()
    patch_gradle()
    copy_icons()
    remove_default_test()
    print("done")
