# GTU Tracker

GTU Tracker is a mobile-friendly web app that can run in a browser or inside an Android APK. It uses Supabase Postgres and Realtime for shared group data, with an on-device cache and pending-write queue for offline edits.

## Run in a browser

Serve this folder over HTTP (for example, with `python -m http.server 8000`) and open `http://localhost:8000`. The app uses external CDN resources for its UI libraries and fonts, so an internet connection is needed to load those resources.

## Configure Supabase

1. Create a Supabase project.
2. Open the project's SQL Editor, run `supabase/schema.sql`, and confirm it completes. This creates the tables (including semester-tagged subjects and chapters), enables Realtime publication, creates the public `syllabus-files` bucket, and applies its policies. Re-run it on existing projects to add the semester column and chapters table.
3. In Project Settings → API, copy the Project URL and `anon`/publishable key into `supabase-config.js`:

   ```js
   window.SUPABASE_CONFIG = {
     url: 'https://YOUR_PROJECT_ID.supabase.co',
     anonKey: 'YOUR_SUPABASE_ANON_KEY'
   };
   ```

4. Rebuild the web assets before building the APK (`npm run android:sync`).

No Supabase login is required. Display names are stored only on each device and are used as attribution, not identity or access control. The `anon` key is intended for client apps; never put a `service_role` key in this repository or an APK.

**Important access trade-off:** the SQL policies intentionally let any anonymous app visitor read, add, change, or delete group rows and syllabus files. The bucket is public, so anyone with a file URL can download it. Use this only for a small trusted group and non-sensitive documents; anyone who obtains the app/config can access or alter this shared data. These open policies do not provide private group membership.

If Supabase is not configured, or the network goes away, edits are saved locally and queued for upload when connectivity returns. A PDF up to 650KB can be kept locally while offline; cloud uploads support PDFs up to 20MB.

Supabase usage is subject to the project's plan quotas and terms; usage beyond free-plan limits may incur costs.

## Build the Android APK

Install Node.js 24+ and Android Studio with the Android SDK and Java 21. From the repository directory:

```sh
npm ci
npm run android:init
npm run android:apk
```

The debug APK is written to `android/app/build/outputs/apk/debug/app-debug.apk`. Install it on a test device with Android Studio or `adb install`.

You can also build without a local Android SDK: push a version tag such as `v1.0.0`, or run **Build Android APK** manually from the repository's GitHub Actions page. Download the `gtu-tracker-debug-apk` workflow artifact.

The APK needs internet access to load the CDN-hosted UI resources and Supabase client. Cached edits remain available on the device.
