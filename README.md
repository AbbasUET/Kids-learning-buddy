# Smart Kids Learning Buddy

## Alphabet Highway

The Alphabet Highway activity is a landscape Flutter + Flame arcade game.
Open **Alphabet Highway Racing** from the app's games area, choose a car, and
steer through traffic to collect the glowing letters in order from A to Z.
Touch and hold the arrow controls to steer, use the plus/minus controls to
accelerate or brake, and tap **BOOST** for a short speed burst. Traffic impacts
and wrong letters cost a life. The game has three lives, pause/restart screens,
and a victory screen.

The highway, player and traffic cars, police lights, trees, skyline, bridge,
road markings, glowing letters, boost flames, and collision sparks are drawn in
Dart. No image or sound asset is required to run the game. The game reuses the
learning app's `assets/audio/correct.wav` and `assets/audio/wrong.wav` for
collection and penalty feedback. If you want to replace the built-in visuals
with art files later, put player car images in `assets/cars/`, traffic and
police images in `assets/cars/`, road and bridge art in `assets/environment/`,
letter art in `assets/letters/`, and effect images in `assets/effects/`; register
each directory in the `flutter.assets` section of `pubspec.yaml` before loading
those files in Flame.

Game-only local settings use SharedPreferences without a login: `highway.highScore`,
`highway.selectedCar`, `highway.unlockedCars`, `highway.completedLevels`, and
`highway.soundEnabled`. The first car is available immediately. New cars unlock
at their displayed score thresholds. The current A–Z race is one completed
level; additional level layouts can be added later.

From `semester_projest_4/`, run:

```sh
flutter pub get
flutter run
```

The game depends on Flame and SharedPreferences, declared in `pubspec.yaml`.
The rest of this app still includes its existing Firebase-backed learning
features; Alphabet Highway does not use Firebase or require an account.

A Flutter learning app with Firebase Authentication and Cloud Firestore support.

Learning prompts and answer feedback use device text-to-speech. The app also
includes animated splash/onboarding transitions, bouncy topic cards, animated
answer feedback, and a sliding star counter.

ABC Letters includes beginner word prompts such as Apple, Ball, and Cat. The
voice reads each prompt, pronounces and spells a correct word, and repeats the
prompt after an incorrect choice.

## Letter Rush 3D

Open **Mini Games → Letter Rush 3D**. Drive a car along a pseudo-3D city
road (a perspective road drawn in Flutter, not a true 3D engine), steer
between three lanes, avoid traffic, and collect the glowing letters in
exact A-to-Z order. The learning card shows the current letter with a
picture word such as “A is for Apple”, and correct letters are spoken when
sound is on. Wrong letters do not advance progress or cost a life; traffic
collisions cost one of three hearts, with brief protection after a crash.
Steer with the on-screen buttons, swipe, or Left/Right and A/D keys; boost
with the boost button or Space, and pause with the pause button, P or
Escape.

## Drag Numbers 1–100

Open **Mini Games → Drag Numbers 1–100**, or use the **Play Drag Numbers
1–100** button on the Numbers screen. Children drag each colourful number
into its matching place in rounds of five: 1–5, 6–10, and so on up to
96–100. They can also tap a number and then tap its place. Correct numbers
are spoken aloud when sound is on, and the group buttons let learners jump
to 1–10, 11–20, or any later group up to 91–100.

## Endless Reader

Open **ABC Letters** from the home page to enter Endless Reader. Choose a level,
listen to a word, trace its first letter, then use the microphone to say the
word. Correct speech earns a star and advances to the next word; a retry keeps
the current word on screen. Word progress is kept for the current reader
session.

Speech recognition uses the device/browser speech service. Microphone and
speech permissions are requested for voice practice; Android, iOS, macOS, web,
and Windows are supported by the plugin, with Windows support currently marked
beta. Linux can build the app, but this speech plugin does not provide Linux
recognition. Web microphone recognition requires a supported browser and secure
context (HTTPS or localhost).

## Voice on an Android emulator

Spoken letters/numbers use the device text-to-speech engine, and microphone
practice uses the device speech-recognition service. A plain AOSP emulator
image often has neither, so the app stays silent there even though the code
is correct. Use an emulator image **with Google Play**, then:

1. Install or update **Speech Services by Google** from the Play Store and
   enable the **Google** app.
2. In emulator **Settings → Accessibility → Text-to-speech output**, choose
   Speech Services by Google as the preferred engine and download an
   **English (US)** voice. Tap **Play** there to confirm the emulator itself
   can speak, and turn the emulator/computer volume up.
3. For microphone practice, allow the app microphone permission, open the
   Google app once and allow its microphone permission, and enable host
   microphone input in the emulator extended controls (**... → Microphone →
   Virtual microphone uses host audio input**).
4. Fully stop and re-run the app after changing the manifest or installing
   a speech engine: `flutter run` (hot reload is not enough).

The Android manifest declares the `TTS_SERVICE` and `RecognitionService`
queries required on Android 11+. If speech still does not start, the debug
console prints `Text-to-speech did not start` with the engine result.

## Firebase and Google sign-in setup

The Android and Web apps are configured for the Firebase project
`smart-kids-learning-buddy-1304`. Email/password login, Google sign-in and
Firestore profiles need the matching Firebase Console setup below. If
Firestore is temporarily offline, a successful Firebase login still enters
the app with local default progress; the profile syncs on a later visit.

1. In the [Firebase Console](https://console.firebase.google.com/), open
   the project and enable **Authentication → Sign-in method → Email/Password**
   and **Authentication → Sign-in method → Google**. Create the
   **Cloud Firestore** database and deploy the rules:

   ```sh
   firebase deploy --only firestore:rules
   ```

2. **Android Google sign-in needs the signing SHA-1.** Without it, the
   Google account picker closes immediately or reports that the account
   could not be re-authenticated. From the project folder on Windows, get
   the debug fingerprint with either command:

   ```powershell
   cd android
   .\gradlew signingReport
   ```

   or:

   ```powershell
   keytool -list -v -keystore "$env:USERPROFILE\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
   ```

   Copy the **SHA-1** (and SHA-256) for the debug build, add them in
   **Firebase Console → Project settings → Your apps → Android app
   (`com.example.semester_projest_4`) → Add fingerprint**, then download a
   fresh `google-services.json` and replace `android/app/google-services.json`.
   A correctly registered file contains an Android OAuth client
   (`client_type: 1`) with a `certificate_hash`, as well as the Web client
   (`client_type: 3`) used as `serverClientId`. Repeat with the release /
   Play App Signing fingerprints for release builds. Use an emulator with
   Google Play and a signed-in Google account, or a real Android device.

3. **Web Google sign-in** uses a popup with the account chooser. Run the
   app on `localhost` during development, or add your deployed domain in
   **Firebase Authentication → Settings → Authorized domains**. Allow
   popups for the site in the browser.

4. **iOS/macOS are not configured for this Firebase project yet.** The iOS
   values currently in `lib/firebase_options.dart` belong to a different
   project, and there is no `GoogleService-Info.plist` in the repo. Register
   the iOS app in the same Firebase project and re-run
   `flutterfire configure` selecting iOS/macOS before testing Google
   sign-in there. Windows/Linux can use email login; the Google account
   picker is provided by Android, iOS, macOS and Web.

5. Run the app:

   ```sh
   flutter pub get
   flutter run
   ```

Do not commit private service-account keys. The Flutter Firebase options
file and `google-services.json` contain app configuration identifiers, not
server credentials.

## Data stored

- `users/{uid}`: display name, email, star total, XP, correct-answer count, one-time bonus status, and timestamps.
- `users/{uid}/activity/{activityId}`: learning category, activity type, and timestamp.

Firestore rules restrict each account to its own profile and activity. Star awards are limited to one-time increments for correct answers and a single bonus claim. Parent PINs are not stored in Firestore.

## Notes

Guest mode keeps progress in memory only. Firebase accounts sync profile progress to Firestore. This sample uses client-side learning rewards for app practice; it is not designed for purchases or transferable rewards.
