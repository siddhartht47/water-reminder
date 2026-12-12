# Water Reminder

A simple, private water-drinking reminder for Android.

- First launch asks for gender, age, height, weight and activity, then sets a daily goal. You can change the goal any time.
- Reminders between your wake-up and bedtime, with **Done** and **Remind in 10 min** buttons right on the notification (works with the app closed).
- Tracks daily intake with a 7-day history.
- No logins, no payments, no internet. Everything is stored on the phone.

## Get the APK from GitHub (no Flutter install needed)

1. Create a new GitHub repository and upload everything in this folder (keep the `.github` folder).
2. Open the **Actions** tab, choose **Build Android APK**, and click **Run workflow**. It takes about 5-8 minutes.
3. When it finishes, open the run and download **water-reminder-apk** from "Artifacts". Unzip it and send `water-reminder.apk` to your phone.
4. To publish a download link for others: create a tag such as `v1.0.0` (Releases > "Draft a new release" > new tag). The workflow attaches the APK to that release.
5. On the phone, open the APK and allow "Install unknown apps" when asked.

If the build fails, open the failed step in Actions, copy the error text and send it to Claude to fix.

Note: the APK is signed with a temporary debug key that changes on each build, so to install a newer build over an older one you must uninstall the old one first (your data is lost). Add a permanent signing key later if you want smooth updates.

## Run it on your own computer (optional)

1. Install Flutter 3.27.x and Android Studio (or just the Android SDK).
2. In this folder run:

```
flutter create . --platforms=android --org io.github.waterreminder --project-name water_reminder
python3 tools/setup_android.py
flutter pub get
flutter run
```

Test notifications on a real phone, not an emulator.

## How it works

| File | What it does |
|---|---|
| `lib/goal.dart` | Daily goal estimate (weight x amount per kg + activity, 1500-4000 ml) |
| `lib/storage.dart` | Profile and daily log saved on the device |
| `lib/notifications.dart` | Schedules reminders and handles the Done / Remind-in-10-min buttons |
| `lib/controller.dart` | Connects storage, notifications and the screens |
| `lib/screens/` | Onboarding, Today, History, Settings |
| `tools/setup_android.py` | Adds permissions, receivers and icons to the generated Android project |
| `tools/make_icons.py` | Redraws the app icon |

After today's goal is reached, reminders pause until tomorrow.

The goal is a general estimate and not medical advice.

## If reminders arrive late

Some phone makers (Xiaomi, Oppo, Vivo, Samsung) stop background apps. Set the app's battery usage to "Unrestricted" in the phone's settings.
