MY BOOK - complete source (Flutter app + Google Apps Script)

FLUTTER APP
  1. Create a project:   flutter create money_tracker
  2. Delete the generated lib/main.dart and test/widget_test.dart
  3. Copy this folder's  pubspec.yaml, lib/ and assets/  over the project (replace when asked)
  4. flutter pub get
  5. Android setup for fingerprint sign-in and internet:
       - android/app/src/main/AndroidManifest.xml : add
           <uses-permission android:name="android.permission.INTERNET"/>
           <uses-permission android:name="android.permission.USE_BIOMETRIC"/>
       - android/app/src/main/kotlin/.../MainActivity.kt : extend FlutterFragmentActivity
       - android/app/build.gradle : minSdk 23 or higher
  6. dart run flutter_launcher_icons
     dart run flutter_native_splash:create
  7. flutter run

GOOGLE SHEET (script/)
  Paste Code.gs and Api.gs into Extensions > Apps Script (exactly two files).
  Put your own secret in API_TOKEN (Api.gs). Run setupExpenseTracker once, then setupViewSheets.
  Deploy > New deployment > Web app (Execute as: Me, Who has access: Anyone).
  After any script change: Deploy > Manage deployments > Edit > New version > Deploy.
