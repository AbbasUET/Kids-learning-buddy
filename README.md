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

## Connect a Firebase project

The repository includes the Firebase services and Firestore rules, but it does not contain project credentials. To connect your own Firebase project:

1. Create a project in the [Firebase Console](https://console.firebase.google.com/).
2. Enable **Authentication → Email/Password** and create a **Cloud Firestore** database.
3. Install the Firebase CLI and FlutterFire CLI, sign in, then run these commands from the project folder:

   ```sh
   firebase login
   dart pub global activate flutterfire_cli
   flutterfire configure
   flutter pub get
   ```

   `flutterfire configure` replaces `lib/firebase_options.dart` with the platform configuration for your Firebase project. Select the platforms you plan to run.
4. Deploy the included database security rules:

   ```sh
   firebase deploy --only firestore:rules
   ```

5. Run the app with `flutter run`.

Until a Firebase project is configured, account sign-in and account creation show a setup message. The app requires an email/password account; it no longer offers a guest bypass. Do not commit private service-account keys. The Flutter Firebase options file contains app configuration identifiers, not a server credential.

## Data stored

- `users/{uid}`: display name, email, star total, XP, correct-answer count, one-time bonus status, and timestamps.
- `users/{uid}/activity/{activityId}`: learning category, activity type, and timestamp.

Firestore rules restrict each account to its own profile and activity. Star awards are limited to one-time increments for correct answers and a single bonus claim. Parent PINs are not stored in Firestore.

## Notes

Guest mode keeps progress in memory only. Firebase accounts sync profile progress to Firestore. This sample uses client-side learning rewards for app practice; it is not designed for purchases or transferable rewards.
