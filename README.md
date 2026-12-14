# আমার হিসাব (Amar Hisab) — Daily Expense & Income Tracker for Android

A personal daily expense and income tracking app with a Bengali UI.
It is **fully offline** — the app requests no internet permission, and all
data is stored only on the phone (WebView `localStorage`). There are no
accounts, no ads, and no tracking.

- **Package:** `com.mohammad.amarhisab`
- **Version:** 1.0 (versionCode 1)
- **minSdk:** 24 · **targetSdk:** 34
- **Status:** Working personal app, built and used on a real device.
  The app starts empty — it ships with no sample or personal data.

## Features

- **Dashboard** — total wealth (cash + bank + FDR + DPS), this month's
  income / expense / balance, today's expense, and receivable/payable totals
- **Income tracking** — record income by source, with a month filter
- **Daily expenses** — grouped by day, Bengali categories
  (বাজার, ঔষধ, ডাক্তার, দান-সদকা, গাড়ি ভাড়া, ফোন বিল, …), with a month filter
  and monthly totals
- **Accounts** — manage cash, bank accounts, FDR and DPS balances
- **পাওনা-দেনা (receivables & payables)** — who owes you and whom you owe,
  with names and a settle toggle
- **JSON backup & restore** — export a backup through the Android share
  sheet and import it back, so data can be moved to a new phone

## Tech stack

- **App UI/logic:** a single-file HTML/CSS/JavaScript app
  (`app/src/main/assets/index.html`), no frameworks, no build step
- **Android shell:** one Java activity
  (`app/src/main/java/com/mohammad/amarhisab/MainActivity.java`) that hosts
  the UI in a `WebView` and exposes a small `Android.shareText` JavaScript
  bridge used for sharing the JSON backup
- **Build:** plain Android SDK command-line tools (`aapt2`, `javac`, `d8`,
  `zipalign`, `apksigner`) driven by `build.sh` — no Gradle

## Project structure

```
amar-hisab-android/
├── build.sh                                  # command-line build script
└── app/src/main/
    ├── AndroidManifest.xml
    ├── assets/index.html                     # the whole app UI + logic
    ├── java/com/mohammad/amarhisab/
    │   └── MainActivity.java                 # WebView shell + share bridge
    └── res/mipmap-*/                         # launcher icons (all densities)
```

## How to build

You need JDK 17 and the Android SDK command-line tools with
**build-tools 34** and **platform android-34** installed.

```bash
export ANDROID_HOME="$HOME/Android/Sdk"   # adjust to your SDK location
./build.sh
```

This compiles the resources and Java source, dexes, zipaligns, and writes
the APK to `build/amar-hisab.apk`.

### Signing

**No signing key is included in this repository.** If you want a signed
release APK, create your own keystore and point the script at it:

```bash
keytool -genkeypair -v -keystore my-release.keystore -alias amarhisab \
  -keyalg RSA -keysize 2048 -validity 10000

KEYSTORE=my-release.keystore KEY_ALIAS=amarhisab ./build.sh
# apksigner will prompt for the keystore/key passwords
```

Without `KEYSTORE` set, the script produces an unsigned APK, which is
fine for inspecting the build but cannot be installed as a release build.
Keep your keystore and its password out of version control — `.gitignore`
already excludes `*.keystore`, `*.apk`, and the `build/` directory.

## Privacy

All financial data stays on the device. The only way data leaves the phone
is the JSON backup you explicitly export through the share sheet.

## Author

Mohammad Abu Jafar — [github.com/AGISpecialist](https://github.com/AGISpecialist)
