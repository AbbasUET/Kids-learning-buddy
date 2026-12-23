import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'features/alphabet/screens/alphabet_home_screen.dart';
import 'games/car_alphabet/car_alphabet_screen.dart';
import 'games/letter_rush/letter_rush_screen.dart';
import 'features/numbers/screens/number_drag_game_screen.dart';
import 'features/numbers/screens/number_learning_screen.dart';
import 'games/number_space/number_game_screen.dart';
import 'screens/home_screen.dart' show ReaderHomeScreen;
import 'services/auth_service.dart';
import 'services/audio_service.dart';
import 'services/database_service.dart';
import 'services/progress_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await AuthService.initialize();
  } catch (error) {
    debugPrint('Firebase initialization failed: $error');
  }
  runApp(const SmartKidsApp());
}

const ink = Color(0xFF21145E);
const purple = Color(0xFF7048E8);
const lavender = Color(0xFFF4F0FF);
const green = Color(0xFF39C987);
const orange = Color(0xFFFFB547);

class SmartKidsApp extends StatelessWidget {
  const SmartKidsApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Smart Kids Learning Buddy',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF8F7FC),
      colorScheme: ColorScheme.fromSeed(seedColor: purple),
      fontFamily: 'Arial',
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF8F7FC),
        foregroundColor: ink,
        elevation: 0,
        centerTitle: false,
      ),
    ),
    home: const AppEntry(),
  );
}

class AppEntry extends StatefulWidget {
  const AppEntry({super.key});

  @override
  State<AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<AppEntry>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  )..forward();
  bool _showApp = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _showApp = true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 500),
    child: _showApp
        ? const AppShell(key: ValueKey('app'))
        : Scaffold(
            key: const ValueKey('splash'),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ScaleTransition(
                    scale: CurvedAnimation(
                      parent: _controller,
                      curve: Curves.elasticOut,
                    ),
                    child: Container(
                      width: 116,
                      height: 116,
                      decoration: BoxDecoration(
                        color: lavender,
                        borderRadius: BorderRadius.circular(36),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        size: 68,
                        color: purple,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Smart Kids',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: ink,
                    ),
                  ),
                  const Text(
                    'Learning Buddy',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: purple,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SizedBox(
                    width: 120,
                    child: LinearProgressIndicator(color: purple),
                  ),
                ],
              ),
            ),
          ),
  );
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool signedIn = false;
  bool onboarding = false;
  String learner = 'Little Explorer';
  int stars = 20;
  int xp = 0;
  int correctAnswers = 0;
  int lessonsCompleted = 0;
  int carGameScore = 0;
  int spaceGameScore = 0;
  bool bonusClaimed = false;
  int tab = 0;
  String? activeCategory;
  int question = 0;
  bool answered = false;
  int? selectedAnswer;
  bool soundOn = true;
  bool offlineOn = true;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    if (!AuthService.isConfigured) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await DatabaseService.instance.ensureProfile(user);
      final profile = await DatabaseService.instance.getProfile(user.uid);
      if (!mounted) return;
      setState(() {
        learner =
            (profile?['displayName'] as String?) ??
            user.displayName ??
            'Little Explorer';
        stars = (profile?['stars'] as num?)?.toInt() ?? 20;
        xp = (profile?['xp'] as num?)?.toInt() ?? 0;
        correctAnswers = (profile?['correctAnswers'] as num?)?.toInt() ?? 0;
        lessonsCompleted = (profile?['lessonsCompleted'] as num?)?.toInt() ?? 0;
        bonusClaimed = profile?['bonusClaimed'] as bool? ?? false;
        signedIn = true;
      });
    } catch (error) {
      debugPrint('Could not restore saved profile: $error');
    }
  }

  void signIn(
    String name, {
    int? savedStars,
    int? savedXp,
    int? savedCorrect,
    int? savedLessons,
    bool? savedBonusClaimed,
    bool showOnboarding = true,
  }) => setState(() {
    learner = name.trim().isEmpty ? 'Little Explorer' : name.trim();
    stars = savedStars ?? stars;
    xp = savedXp ?? xp;
    correctAnswers = savedCorrect ?? correctAnswers;
    lessonsCompleted = savedLessons ?? lessonsCompleted;
    bonusClaimed = savedBonusClaimed ?? bonusClaimed;
    signedIn = true;
    onboarding = showOnboarding;
  });

  Future<void> authenticate(
    String email,
    String password,
    String name,
    bool create,
  ) async {
    if (!AuthService.isConfigured) {
      throw StateError(
        'Connect this app to Firebase first. See README.md for setup steps.',
      );
    }
    final auth = AuthService.instance;
    final credential = create
        ? await auth.register(email, password, name)
        : await auth.signIn(email, password);
    final user = credential.user!;
    if (create) {
      signIn(
        name.trim().isEmpty ? email.split('@').first : name,
        savedStars: 20,
        savedXp: 0,
        savedCorrect: 0,
        savedLessons: 0,
        savedBonusClaimed: false,
        showOnboarding: false,
      );
      return;
    }
    final profile = await DatabaseService.instance.getProfile(user.uid);
    signIn(
      (profile?['displayName'] as String?) ??
          user.displayName ??
          email.split('@').first,
      savedStars: (profile?['stars'] as num?)?.toInt(),
      savedXp: (profile?['xp'] as num?)?.toInt(),
      savedCorrect: (profile?['correctAnswers'] as num?)?.toInt(),
      savedLessons: (profile?['lessonsCompleted'] as num?)?.toInt(),
      savedBonusClaimed: profile?['bonusClaimed'] as bool?,
      showOnboarding: !create,
    );
  }

  Future<void> authenticateWithGoogle() async {
    if (!AuthService.isConfigured) {
      throw StateError(
        'Connect this app to Firebase first. See README.md for setup steps.',
      );
    }
    final credential = await AuthService.instance.signInWithGoogle();
    final user = credential.user!;
    final profile = await DatabaseService.instance.getProfile(user.uid);
    signIn(
      (profile?['displayName'] as String?) ??
          user.displayName ??
          user.email?.split('@').first ??
          'Little Explorer',
      savedStars: (profile?['stars'] as num?)?.toInt(),
      savedXp: (profile?['xp'] as num?)?.toInt(),
      savedCorrect: (profile?['correctAnswers'] as num?)?.toInt(),
      savedLessons: (profile?['lessonsCompleted'] as num?)?.toInt(),
      savedBonusClaimed: profile?['bonusClaimed'] as bool?,
    );
  }

  Future<void> logout() async {
    if (AuthService.isConfigured) await AuthService.instance.signOut();
    if (mounted) {
      if (Navigator.of(context).canPop()) Navigator.of(context).pop();
      setState(() {
        signedIn = false;
        tab = 0;
        activeCategory = null;
      });
    }
  }

  Future<void> updateLearnerName(String value) async {
    final cleaned = value.trim();
    if (cleaned.isEmpty) return;
    setState(() => learner = cleaned);
    final user = AuthService.isConfigured
        ? FirebaseAuth.instance.currentUser
        : null;
    if (user != null) {
      await user.updateDisplayName(cleaned);
      await DatabaseService.instance.updateDisplayName(user.uid, cleaned);
    }
  }

  void startLesson(String category) => setState(() {
    activeCategory = category;
    question = 0;
    answered = false;
    selectedAnswer = null;
  });

  void answer(int choice) {
    if (answered) return;
    final items =
        LearningScreen.data[activeCategory] ?? LearningScreen.data['Numbers']!;
    final correct = choice == items[question % items.length].$4;
    setState(() {
      answered = true;
      selectedAnswer = choice;
      if (correct) {
        stars += 10;
        xp += 10;
        correctAnswers++;
        if (AuthService.isConfigured &&
            FirebaseAuth.instance.currentUser != null) {
          unawaited(
            ProgressService.instance
                .recordCorrectAnswer(activeCategory!)
                .catchError(
                  (Object error) =>
                      debugPrint('Could not sync progress: $error'),
                ),
          );
        }
      }
    });
  }

  void nextQuestion() {
    if (question % 3 == 2) {
      lessonsCompleted++;
      if (AuthService.isConfigured &&
          FirebaseAuth.instance.currentUser != null) {
        unawaited(
          ProgressService.instance
              .completeLesson(activeCategory!)
              .catchError(
                (Object error) =>
                    debugPrint('Could not sync lesson completion: $error'),
              ),
        );
      }
    }
    setState(() {
      question++;
      answered = false;
      selectedAnswer = null;
    });
  }

  void retryQuestion() => setState(() {
    answered = false;
    selectedAnswer = null;
  });

  @override
  Widget build(BuildContext context) {
    if (!signedIn) {
      return AuthScreen(
        onAuthenticate: authenticate,
        onGoogleSignIn: authenticateWithGoogle,
      );
    }
    if (onboarding) {
      return OnboardingScreen(
        name: learner,
        onDone: () => setState(() => onboarding = false),
      );
    }
    if (activeCategory != null) {
      if (activeCategory == 'Letters') {
        return AlphabetHomeScreen(
          voiceEnabled: soundOn,
          onExit: () => setState(() => activeCategory = null),
          onWordComplete: (_) {
            setState(() {
              stars += 10;
              xp += 10;
              correctAnswers++;
              lessonsCompleted++;
            });
            if (AuthService.isConfigured &&
                FirebaseAuth.instance.currentUser != null) {
              unawaited(
                ProgressService.instance
                    .recordCorrectAnswer('Letters')
                    .catchError(
                      (Object error) =>
                          debugPrint('Could not sync progress: $error'),
                    ),
              );
              unawaited(
                ProgressService.instance
                    .completeLesson('Letters')
                    .catchError(
                      (Object error) => debugPrint(
                        'Could not sync lesson completion: $error',
                      ),
                    ),
              );
            }
          },
        );
      }
      if (activeCategory == 'Numbers') {
        return NumberLearningScreen(
          voiceEnabled: soundOn,
          onExit: () => setState(() => activeCategory = null),
        );
      }
      return LearningScreen(
        category: activeCategory!,
        question: question,
        answered: answered,
        selectedAnswer: selectedAnswer,
        voiceEnabled: soundOn,
        onAnswer: answer,
        onNext: nextQuestion,
        onRetry: retryQuestion,
        onBack: () => setState(() => activeCategory = null),
      );
    }
    final pages = [
      KidHomeScreen(
        name: learner,
        stars: stars,
        onLearn: startLesson,
        onGames: openGames,
        onProgress: () => setState(() => tab = 1),
        onSettings: openSettings,
        onReader: openEndlessReader,
      ),
      ProgressScreen(
        stars: stars,
        xp: xp,
        correct: correctAnswers,
        lessons: lessonsCompleted,
        carScore: carGameScore,
        spaceScore: spaceGameScore,
      ),
      RewardsScreen(
        stars: stars,
        claimed: bonusClaimed,
        onClaim: () {
          if (bonusClaimed) return;
          setState(() {
            stars += 5;
            bonusClaimed = true;
          });
          if (AuthService.isConfigured &&
              FirebaseAuth.instance.currentUser != null) {
            unawaited(
              ProgressService.instance.claimBonus().catchError(
                (Object error) => debugPrint('Could not sync reward: $error'),
              ),
            );
          }
        },
      ),
      ProfileScreen(
        name: learner,
        stars: stars,
        onSaveName: updateLearnerName,
        onSettings: openSettings,
        onLogout: () => unawaited(logout()),
      ),
    ];
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: tab, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (value) => setState(() => tab = value),
        backgroundColor: Colors.white,
        indicatorColor: lavender,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.insights_rounded),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_rounded),
            label: 'Rewards',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  void openSettings() => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => SettingsScreen(
        soundOn: soundOn,
        offlineOn: offlineOn,
        onSound: (value) => setState(() => soundOn = value),
        onOffline: (value) => setState(() => offlineOn = value),
        onLogout: () => unawaited(logout()),
      ),
    ),
  );

  void openGames() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (routeContext) => GamesScreen(
        onPlay: (game) {
          if (game == 'Alphabet Highway Racing') {
            Navigator.of(routeContext).push(
              MaterialPageRoute<void>(
                builder: (_) => CarAlphabetScreen(
                  voiceEnabled: soundOn,
                  onComplete: (score) =>
                      _recordGameScore('Car Adventure', score),
                ),
              ),
            );
            return;
          }
          if (game == 'Letter Rush 3D') {
            Navigator.of(routeContext).push(
              MaterialPageRoute<void>(
                builder: (_) => LetterRushScreen(
                  voiceEnabled: soundOn,
                  onComplete: (score) => _recordGameScore('Letter Rush', score),
                ),
              ),
            );
            return;
          }
          if (game == 'Drag Numbers 1–100') {
            Navigator.of(routeContext).push(
              MaterialPageRoute<void>(
                builder: (_) => NumberDragGameScreen(
                  voiceEnabled: soundOn,
                  onComplete: (score) =>
                      _recordGameScore('Drag Numbers', score),
                ),
              ),
            );
            return;
          }
          if (game == 'Number Archery') {
            Navigator.of(routeContext).push(
              MaterialPageRoute<void>(
                builder: (_) => NumberGameScreen(
                  voiceEnabled: soundOn,
                  onComplete: (score) =>
                      _recordGameScore('Space Blaster', score),
                ),
              ),
            );
            return;
          }
          Navigator.of(routeContext).pop();
          startLesson(game);
        },
      ),
    ),
  );

  void openEndlessReader() => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const ReaderHomeScreen()));

  void _recordGameScore(String game, int score) {
    setState(() {
      stars += score;
      xp += score;
      correctAnswers += score;
      lessonsCompleted++;
      if (game == 'Car Adventure') {
        carGameScore += score;
      } else if (game == 'Space Blaster') {
        spaceGameScore += score;
      }
    });
    if (AuthService.isConfigured && FirebaseAuth.instance.currentUser != null) {
      unawaited(
        ProgressService.instance
            .recordCorrectAnswer(game)
            .catchError(
              (Object error) => debugPrint('Could not sync game score: $error'),
            ),
      );
      unawaited(
        ProgressService.instance
            .completeLesson(game)
            .catchError(
              (Object error) =>
                  debugPrint('Could not sync game completion: $error'),
            ),
      );
    }
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.onAuthenticate,
    required this.onGoogleSignIn,
  });
  final Future<void> Function(
    String email,
    String password,
    String name,
    bool create,
  )
  onAuthenticate;
  final Future<void> Function() onGoogleSignIn;
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  bool createAccount = false;
  bool obscure = true;
  bool isLoading = false;
  String? errorMessage;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFEAF7FF),
    body: Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFC7EEFF),
                  Color(0xFFF5FBFF),
                  Color(0xFFE5F8E7),
                ],
                stops: [0, .58, 1],
              ),
            ),
          ),
        ),
        const Positioned(
          top: 45,
          right: -30,
          child: Icon(Icons.cloud_rounded, size: 150, color: Color(0x66FFFFFF)),
        ),
        const Positioned(
          top: 255,
          left: -55,
          child: Icon(Icons.cloud_rounded, size: 130, color: Color(0x66FFFFFF)),
        ),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 30),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  children: [
                    ChoiceEntrance(
                      key: const ValueKey('login-scene'),
                      index: 0,
                      child: Container(
                        width: 260,
                        height: 174,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFF54BDF5), Color(0xFFB5E9FF)],
                          ),
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x332B6BAA),
                              blurRadius: 18,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Positioned(
                              top: 9,
                              left: 18,
                              child: Icon(
                                Icons.cloud_rounded,
                                color: Color(0xDFFFFFFF),
                                size: 54,
                              ),
                            ),
                            const Positioned(
                              top: 25,
                              right: 12,
                              child: Icon(
                                Icons.cloud_rounded,
                                color: Color(0xAAFFFFFF),
                                size: 46,
                              ),
                            ),
                            Positioned(
                              left: -18,
                              right: -18,
                              bottom: -39,
                              child: Container(
                                height: 90,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF57CA68),
                                  borderRadius: BorderRadius.all(
                                    Radius.elliptical(180, 80),
                                  ),
                                ),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.only(top: 4),
                              child: FloatingEmoji(emoji: '🧒', fontSize: 98),
                            ),
                            const Positioned(
                              right: 30,
                              bottom: 10,
                              child: Text('📚', style: TextStyle(fontSize: 32)),
                            ),
                            const Positioned(
                              left: 36,
                              top: 48,
                              child: Icon(
                                Icons.auto_awesome_rounded,
                                color: Color(0xFFFFDA45),
                                size: 25,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const ChoiceEntrance(
                      key: ValueKey('login-brand'),
                      index: 1,
                      child: Column(
                        children: [
                          Text(
                            'Smart Kids',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              color: ink,
                            ),
                          ),
                          Text(
                            'Learning Buddy',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                              color: purple,
                            ),
                          ),
                          SizedBox(height: 7),
                          Text(
                            'Learn • Play • Grow',
                            style: TextStyle(
                              color: Colors.black54,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (createAccount) ...[
                      ChoiceEntrance(
                        key: const ValueKey('signup-name'),
                        index: 1,
                        child: TextField(
                          controller: name,
                          textCapitalization: TextCapitalization.words,
                          decoration: inputDecoration(
                            'Your name',
                            Icons.person_outline_rounded,
                          ),
                        ),
                      ),
                      const SizedBox(height: 11),
                    ],
                    ChoiceEntrance(
                      key: const ValueKey('login-email'),
                      index: 2,
                      child: TextField(
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: inputDecoration(
                          'Email address',
                          Icons.mail_outline_rounded,
                        ),
                      ),
                    ),
                    const SizedBox(height: 11),
                    ChoiceEntrance(
                      key: const ValueKey('login-password'),
                      index: 3,
                      child: TextField(
                        controller: password,
                        obscureText: obscure,
                        decoration:
                            inputDecoration(
                              'Password',
                              Icons.lock_outline_rounded,
                            ).copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(
                                  obscure
                                      ? Icons.visibility_rounded
                                      : Icons.visibility_off_rounded,
                                ),
                                onPressed: () =>
                                    setState(() => obscure = !obscure),
                              ),
                            ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (errorMessage != null) ...[
                      Text(
                        errorMessage!,
                        style: const TextStyle(color: Colors.redAccent),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                    ],
                    ChoiceEntrance(
                      key: const ValueKey('login-actions'),
                      index: 4,
                      child: Column(
                        children: [
                          PrimaryButton(
                            label: isLoading
                                ? 'Please wait…'
                                : createAccount
                                ? 'Create account'
                                : 'Login',
                            onPressed: isLoading ? () {} : _submit,
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: isLoading ? null : _submitGoogle,
                            icon: const Text(
                              'G',
                              style: TextStyle(
                                color: Color(0xFF4285F4),
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            label: const Text('Continue with Google'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                              foregroundColor: ink,
                              backgroundColor: Colors.white,
                              side: const BorderSide(color: Color(0xFFDADCE0)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(17),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                              foregroundColor: ink,
                              backgroundColor: Colors.white.withValues(
                                alpha: .62,
                              ),
                              side: const BorderSide(color: Color(0xFFBDB2D8)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(17),
                              ),
                            ),
                            onPressed: () => setState(() {
                              createAccount = !createAccount;
                              errorMessage = null;
                            }),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: Text(
                                createAccount
                                    ? 'I already have an account'
                                    : 'Sign up',
                                key: ValueKey(createAccount),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'A fun place to practice and celebrate every little win.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.black54,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Future<void> _submit() async {
    final trimmedEmail = email.text.trim();
    final emailLooksValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(trimmedEmail);
    if (!emailLooksValid) {
      setState(
        () => errorMessage =
            'Please enter a valid email address, '
            'for example name@gmail.com.',
      );
      return;
    }
    if (password.text.isEmpty) {
      setState(() => errorMessage = 'Please enter your password.');
      return;
    }
    if (createAccount && password.text.length < 6) {
      setState(
        () => errorMessage = 'Choose a password with at least 6 characters.',
      );
      return;
    }
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      await widget.onAuthenticate(
        trimmedEmail,
        password.text,
        name.text,
        createAccount,
      );
    } on FirebaseAuthException catch (error) {
      debugPrint(
        'Firebase authentication error [${error.code}]: ${error.message}',
      );
      if (mounted) {
        setState(
          () => errorMessage = switch (error.code) {
            'email-already-in-use' =>
              'An account with this email already exists. Please log in.',
            'invalid-email' => 'Please enter a valid email address.',
            'weak-password' => 'Choose a password with at least 6 characters.',
            'operation-not-allowed' =>
              'This sign-in method is not enabled in Firebase yet. '
                  'Enable Email/Password in Firebase Authentication.',
            'user-disabled' =>
              'This account has been disabled. Please contact support.',
            'network-request-failed' =>
              'Network problem. Check your connection and try again.',
            'too-many-requests' =>
              'Too many attempts. Please wait a few minutes and try again.',
            'user-not-found' => 'Account not found. Please create an account.',
            'wrong-password' || 'invalid-credential' =>
              'The email or password is incorrect. Please try again.',
            _ =>
              createAccount
                  ? 'Could not create your account. Please try again.'
                  : 'Could not sign in. Please try again.',
          },
        );
      }
    } on FirebaseException catch (error) {
      // Firestore/profile errors should already be handled before this
      // point, but never show a raw [cloud_firestore/...] message.
      debugPrint('Firebase error [${error.code}]: ${error.message}');
      if (mounted) {
        setState(
          () => errorMessage = switch (error.code) {
            'unavailable' =>
              'You appear to be offline. Check your internet connection '
                  'and try again.',
            'permission-denied' =>
              'Your profile could not be loaded. Check the Firestore '
                  'rules in Firebase, then try again.',
            _ => 'Something went wrong. Please try again.',
          },
        );
      }
    } catch (error) {
      debugPrint('Unexpected authentication error: $error');
      if (mounted) {
        setState(
          () => errorMessage = createAccount
              ? 'Could not create your account. Please try again.'
              : 'Could not sign in. Please check your email and '
                    'password, then try again.',
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _submitGoogle() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      await widget.onGoogleSignIn();
    } on FirebaseAuthException catch (error) {
      debugPrint('Google sign-in error [${error.code}]: ${error.message}');
      if (!mounted) return;
      if (error.code == 'google-sign-in-cancelled' ||
          error.code == 'popup-closed-by-user' ||
          error.code == 'cancelled-popup-request') {
        setState(() => errorMessage = null);
      } else {
        setState(
          () => errorMessage = switch (error.code) {
            'operation-not-allowed' =>
              'Google sign-in is not enabled in Firebase yet. Enable '
                  'Authentication → Sign-in method → Google.',
            'unauthorized-domain' =>
              'This website address is not allowed for Google sign-in. '
                  'Add it in Firebase Authentication → Settings → '
                  'Authorized domains, or run the app on localhost.',
            'network-request-failed' =>
              'Network problem. Check your connection and try again.',
            'account-exists-with-different-credential' =>
              'An account already exists with this email. Please log in '
                  'with email and password instead.',
            'invalid-credential' =>
              'Google sign-in could not be verified. Please try again.',
            _ =>
              error.message ??
                  'Could not sign in with Google. Please try again.',
          },
        );
      }
    } catch (error) {
      debugPrint('Unexpected Google sign-in error: $error');
      if (mounted) {
        setState(
          () => errorMessage =
              'Could not sign in with Google. Please try again, '
              'or use email login.',
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.name, required this.onDone});
  final String name;
  final VoidCallback onDone;
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int page = 0;
  final pages = const [
    (
      'Ready to explore?',
      'Pick a topic and learn something new every day.',
      Icons.explore_rounded,
      Color(0xFFE8F7FF),
    ),
    (
      'Learn by playing',
      'Try quick questions and fun matching games.',
      Icons.extension_rounded,
      Color(0xFFFFF0D9),
    ),
    (
      'Celebrate your wins',
      'Collect stars as you practice and make progress.',
      Icons.star_rounded,
      Color(0xFFF1E8FF),
    ),
  ];
  @override
  Widget build(BuildContext context) {
    final current = pages[page];
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: widget.onDone,
                  child: const Text('Skip'),
                ),
              ),
              const Spacer(),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 10, end: 0),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutBack,
                builder: (context, offset, child) => Transform.translate(
                  offset: Offset(0, offset),
                  child: child,
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: animation,
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: Container(
                    key: ValueKey(page),
                    width: 210,
                    height: 210,
                    decoration: BoxDecoration(
                      color: current.$4,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(current.$3, size: 108, color: purple),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Hi, ${widget.name}!',
                style: const TextStyle(
                  color: purple,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  current.$1,
                  key: ValueKey('title$page'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 29,
                    color: ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  current.$2,
                  key: ValueKey('description$page'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                    height: 1.5,
                  ),
                ),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                  (i) => Container(
                    margin: const EdgeInsets.all(4),
                    width: i == page ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == page ? purple : const Color(0xFFD8D2EA),
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                label: page == 2 ? 'Let’s learn!' : 'Next',
                onPressed: () =>
                    page == 2 ? widget.onDone() : setState(() => page++),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class KidHomeScreen extends StatelessWidget {
  const KidHomeScreen({
    super.key,
    required this.name,
    required this.stars,
    required this.onLearn,
    required this.onGames,
    required this.onProgress,
    required this.onSettings,
    required this.onReader,
  });

  final String name;
  final int stars;
  final ValueChanged<String> onLearn;
  final VoidCallback onGames, onProgress, onSettings, onReader;

  @override
  Widget build(BuildContext context) {
    final columns = MediaQuery.sizeOf(context).width < 350 ? 2 : 3;
    return Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF65C9FF),
                  Color(0xFFDDF5FF),
                  Color(0xFFB9F3B4),
                  Color(0xFF73D57A),
                ],
                stops: [0, .48, .78, 1],
              ),
            ),
          ),
        ),
        const Positioned(
          top: 55,
          right: -20,
          child: Icon(Icons.cloud_rounded, size: 150, color: Color(0x55FFFFFF)),
        ),
        const Positioned(
          top: 210,
          left: -62,
          child: Icon(Icons.cloud_rounded, size: 135, color: Color(0x55FFFFFF)),
        ),
        Positioned(
          bottom: -92,
          left: -55,
          child: Container(
            width: 280,
            height: 190,
            decoration: const BoxDecoration(
              color: Color(0xFF65CE66),
              borderRadius: BorderRadius.all(Radius.elliptical(180, 110)),
            ),
          ),
        ),
        Positioned(
          bottom: -110,
          right: -45,
          child: Container(
            width: 310,
            height: 200,
            decoration: const BoxDecoration(
              color: Color(0xFF4FC75C),
              borderRadius: BorderRadius.all(Radius.elliptical(190, 120)),
            ),
          ),
        ),
        ListView(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 26),
          children: [
            Row(
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFB9D7FF),
                      width: 4,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 12,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text('🧒', style: TextStyle(fontSize: 42)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, $name! 👋',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF171753),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Let’s learn something new today!',
                        maxLines: 2,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF171753),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  elevation: 5,
                  child: IconButton(
                    tooltip: 'Settings',
                    onPressed: onSettings,
                    icon: const Icon(
                      Icons.settings_rounded,
                      color: purple,
                      size: 29,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: columns,
              crossAxisSpacing: 12,
              mainAxisSpacing: 14,
              childAspectRatio: columns == 3 ? .82 : .98,
              children: [
                FeatureTile(
                  emoji: '🔢',
                  title: 'Numbers',
                  colors: const [Color(0xFF8CFF49), Color(0xFF32D45C)],
                  onTap: () => onLearn('Numbers'),
                ),
                FeatureTile(
                  emoji: '🔠',
                  title: 'ABC Letters',
                  colors: const [Color(0xFFFF67E9), Color(0xFFCE35F0)],
                  onTap: () => onLearn('Letters'),
                ),
                FeatureTile(
                  emoji: '\u{1F4DA}',
                  title: 'Endless Reader',
                  colors: const [Color(0xFF74D8FF), Color(0xFF5F8BFF)],
                  onTap: onReader,
                ),
                FeatureTile(
                  emoji: '🎨',
                  title: 'Colors & Shapes',
                  colors: const [Color(0xFFFFEB24), Color(0xFFFFAC16)],
                  onTap: () => onLearn('Colors & Shapes'),
                ),
                FeatureTile(
                  emoji: '🦁',
                  title: 'Animals',
                  colors: const [Color(0xFFFFC438), Color(0xFFFF9D1A)],
                  onTap: () => onLearn('Animals'),
                ),
                FeatureTile(
                  emoji: '🎮',
                  title: 'Mini Games',
                  colors: const [Color(0xFF79DCFF), Color(0xFF29AFFF)],
                  onTap: onGames,
                ),
                FeatureTile(
                  emoji: '🏆',
                  title: 'My Progress',
                  colors: const [Color(0xFF9BA8FF), Color(0xFF7168F2)],
                  onTap: onProgress,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const FloatingEmoji(emoji: '🐼', fontSize: 88),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .96),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x22000000),
                          blurRadius: 12,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Text(
                      stars >= 20
                          ? 'You’re doing great! ⭐'
                          : 'Let’s earn some stars! ⭐',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF171753),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class FeatureTile extends StatelessWidget {
  const FeatureTile({
    super.key,
    required this.emoji,
    required this.title,
    required this.colors,
    required this.onTap,
  });

  final String emoji, title;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: .82, end: 1),
    duration: const Duration(milliseconds: 700),
    curve: Curves.elasticOut,
    builder: (context, scale, child) =>
        Transform.scale(scale: scale, child: child),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(32),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(32),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: Colors.white.withValues(alpha: .7),
              width: 2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x330B3B70),
                blurRadius: 9,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 48)),
                const SizedBox(height: 9),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF171753),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.name,
    required this.stars,
    required this.onLearn,
    required this.onGames,
  });
  final String name;
  final int stars;
  final ValueChanged<String> onLearn;
  final VoidCallback onGames;
  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        sliver: SliverList(
          delegate: SliverChildListDelegate([
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFFFE3BA),
                  child: Text('😊', style: TextStyle(fontSize: 23)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, $name! 👋',
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: ink,
                        ),
                      ),
                      const Text(
                        'What shall we learn today?',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                StarPill(stars: stars),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7048E8), Color(0xFF9779F2)],
                ),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your next big adventure',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'A little practice goes a long way!',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const FloatingEmoji(emoji: '🚀', fontSize: 48),
                ],
              ),
            ),
            const SizedBox(height: 26),
            const SectionTitle(
              title: 'Learning topics',
              subtitle: 'Choose what you want to explore',
            ),
            const SizedBox(height: 14),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: [
                TopicCard(
                  title: 'Numbers',
                  subtitle: 'Count & compare',
                  emoji: '🔢',
                  color: const Color(0xFFE6F8EC),
                  onTap: () => onLearn('Numbers'),
                ),
                TopicCard(
                  title: 'ABC Letters',
                  subtitle: 'Letters & sounds',
                  emoji: '🔤',
                  color: const Color(0xFFF2E9FF),
                  onTap: () => onLearn('Letters'),
                ),
                TopicCard(
                  title: 'Colors & Shapes',
                  subtitle: 'Look all around',
                  emoji: '🎨',
                  color: const Color(0xFFFFF1D9),
                  onTap: () => onLearn('Colors & Shapes'),
                ),
                TopicCard(
                  title: 'Animals',
                  subtitle: 'Meet new friends',
                  emoji: '🐼',
                  color: const Color(0xFFFFE9E8),
                  onTap: () => onLearn('Animals'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(
                  child: SectionTitle(
                    title: 'Play a mini game',
                    subtitle: 'Practice while you play',
                  ),
                ),
                TextButton(onPressed: onGames, child: const Text('See all')),
              ],
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: onGames,
              borderRadius: BorderRadius.circular(22),
              child: Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFEDE9F6)),
                ),
                child: const Row(
                  children: [
                    Text('🧩', style: TextStyle(fontSize: 38)),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Match the pairs',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: ink,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Find the pictures that go together',
                            style: TextStyle(color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 17,
                      color: purple,
                    ),
                  ],
                ),
              ),
            ),
          ]),
        ),
      ),
    ],
  );
}

class LearningScreen extends StatefulWidget {
  const LearningScreen({
    super.key,
    required this.category,
    required this.question,
    required this.answered,
    required this.selectedAnswer,
    required this.voiceEnabled,
    required this.onAnswer,
    required this.onNext,
    required this.onRetry,
    required this.onBack,
  });
  final String category;
  final int question;
  final bool answered;
  final int? selectedAnswer;
  final bool voiceEnabled;
  final ValueChanged<int> onAnswer;
  final VoidCallback onNext, onRetry, onBack;
  static const data = <String, List<(String, String, List<String>, int)>>{
    'Numbers': [
      ('Can you find the number 5?', '🔢', ['2', '5', '7'], 1),
      ('What comes after 3?', '➡️', ['2', '4', '6'], 1),
      ('How many stars?  ⭐ ⭐ ⭐', '⭐', ['2', '3', '4'], 1),
    ],
    'Letters': [
      (
        'A is for Apple. Which word starts with A?',
        '🍎',
        ['Apple', 'Ball', 'Cat'],
        0,
      ),
      (
        'B is for Ball. Can you find the word Ball?',
        '⚽',
        ['Apple', 'Ball', 'Cat'],
        1,
      ),
      (
        'C is for Cat. Which word begins with C?',
        '🐱',
        ['Dog', 'Cat', 'Sun'],
        1,
      ),
    ],
    'Colors & Shapes': [
      ('Which one is red?', '🎨', ['🔴 Red', '🔵 Blue', '🟢 Green'], 0),
      ('Which shape has 3 sides?', '🔺', ['Circle', 'Triangle', 'Square'], 1),
      ('Find the yellow color', '🌈', ['🟣 Purple', '🟡 Yellow', '🔵 Blue'], 1),
    ],
    'Animals': [
      ('Which animal says “Meow”?', '🐱', ['🐶 Dog', '🐱 Cat', '🐮 Cow'], 1),
      (
        'Which animal is the tallest?',
        '🦒',
        ['🐰 Rabbit', '🦒 Giraffe', '🐢 Turtle'],
        1,
      ),
      ('Which animal can swim?', '🌊', ['🐟 Fish', '🐔 Chicken', '🐈 Cat'], 0),
    ],
    'Matching game': [
      ('Which pictures match?', '🍎', ['🍎 Apple', '🚗 Car', '🐶 Dog'], 0),
      ('Which pictures match?', '🚙', ['🍌 Banana', '🚗 Car', '🐸 Frog'], 1),
      ('Which pictures match?', '🐼', ['🐼 Panda', '🍇 Grapes', '🚲 Bike'], 0),
    ],
    'Quick quiz': [
      ('How many legs does a cat have?', '🐈', ['2', '4', '6'], 1),
      ('Which is a fruit?', '🍎', ['Chair', 'Apple', 'Book'], 1),
      (
        'What color is the sky on a sunny day?',
        '☀️',
        ['Blue', 'Pink', 'Green'],
        0,
      ),
    ],
  };

  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends State<LearningScreen> {
  @override
  void initState() {
    super.initState();
    _speakPrompt();
  }

  @override
  void didUpdateWidget(covariant LearningScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.question != oldWidget.question ||
        (!oldWidget.voiceEnabled && widget.voiceEnabled)) {
      _speakPrompt();
    }
  }

  @override
  void dispose() {
    unawaited(AudioService.instance.stop());
    super.dispose();
  }

  String get _prompt {
    final items =
        LearningScreen.data[widget.category] ?? LearningScreen.data['Numbers']!;
    return items[widget.question % items.length].$1;
  }

  Future<void> _speakPrompt() async {
    if (widget.voiceEnabled) await AudioService.instance.speak(_prompt);
  }

  Future<void> _selectAnswer(int selected) async {
    if (widget.answered) return;
    final items =
        LearningScreen.data[widget.category] ?? LearningScreen.data['Numbers']!;
    final item = items[widget.question % items.length];
    final isCorrect = selected == item.$4;
    widget.onAnswer(selected);
    if (widget.voiceEnabled) {
      final answerWords = item.$3[selected].trim().split(' ');
      final spokenAnswer = answerWords.last;
      final spokenResult = isCorrect
          ? widget.category == 'Letters'
                ? 'Correct! $spokenAnswer. Spell it: ${spokenAnswer.split('').join(', ')}. You earned 10 stars and 10 XP.'
                : widget.category == 'Numbers'
                ? 'Correct! ${_numberWord(spokenAnswer)}. You earned 10 stars and 10 XP.'
                : 'Correct! $spokenAnswer. You earned 10 stars and 10 XP.'
          : 'Incorrect! Try again. $_prompt';
      await AudioService.instance.speak(spokenResult);
    }
  }

  String _numberWord(String value) => switch (value) {
    '0' => 'zero',
    '1' => 'one',
    '2' => 'two',
    '3' => 'three',
    '4' => 'four',
    '5' => 'five',
    '6' => 'six',
    '7' => 'seven',
    '8' => 'eight',
    '9' => 'nine',
    '10' => 'ten',
    _ => value,
  };

  void _retry() {
    widget.onRetry();
    _speakPrompt();
  }

  @override
  Widget build(BuildContext context) {
    final items =
        LearningScreen.data[widget.category] ?? LearningScreen.data['Numbers']!;
    final item = items[widget.question % items.length];
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(widget.category),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LinearProgressIndicator(
                  value: (widget.question % 3 + 1) / 3,
                  minHeight: 9,
                  color: purple,
                  backgroundColor: lavender,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Question ${widget.question % 3 + 1} of 3',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: purple,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                item.$1,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: ink,
                ),
              ),
              IconButton(
                tooltip: 'Hear the question again',
                onPressed: _speakPrompt,
                icon: const Icon(Icons.volume_up_rounded, color: purple),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: Center(
                  child: Container(
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      color: lavender,
                      borderRadius: BorderRadius.circular(40),
                    ),
                    child: Center(
                      child: FloatingEmoji(emoji: item.$2, fontSize: 82),
                    ),
                  ),
                ),
              ),
              ...List.generate(
                item.$3.length,
                (i) => ChoiceEntrance(
                  key: ValueKey('choice-${widget.question}-$i'),
                  index: i,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AnswerButton(
                      label: item.$3[i],
                      selectedCorrect: widget.answered && i == item.$4,
                      selectedWrong:
                          widget.answered &&
                          i == widget.selectedAnswer &&
                          i != item.$4,
                      onTap: widget.answered ? null : () => _selectAnswer(i),
                    ),
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 450),
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: Tween<double>(begin: .72, end: 1).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.elasticOut,
                    ),
                  ),
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: widget.answered
                    ? Column(
                        key: ValueKey(
                          'answer-${widget.question}-${widget.selectedAnswer}',
                        ),
                        children: [
                          const SizedBox(height: 6),
                          Text(
                            widget.selectedAnswer == item.$4
                                ? 'Great job! +10 stars and +10 XP!'
                                : 'Almost! Give it another try.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: widget.selectedAnswer == item.$4
                                  ? const Color(0xFF21976B)
                                  : Colors.deepOrange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          PrimaryButton(
                            label: widget.selectedAnswer == item.$4
                                ? 'Next question'
                                : 'Try again',
                            onPressed: widget.selectedAnswer == item.$4
                                ? widget.onNext
                                : _retry,
                          ),
                        ],
                      )
                    : const SizedBox.shrink(key: ValueKey('answer-hidden')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key, required this.onPlay});
  final ValueChanged<String> onPlay;
  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      const SliverAppBar(pinned: true, title: Text('Mini games')),
      SliverToBoxAdapter(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPadding = constraints.maxWidth < 400 ? 16.0 : 24.0;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Ready, set, play!',
                        softWrap: true,
                        style: TextStyle(
                          fontSize: 26,
                          color: ink,
                          fontWeight: FontWeight.w900,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Games help your brain grow while you have fun.',
                        softWrap: true,
                        style: TextStyle(
                          color: Colors.black54,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 20),
                      GameTile(
                        emoji: '🚗',
                        title: 'Alphabet Highway Racing',
                        detail: 'Steer, boost, and collect A to Z',
                        color: const Color(0xFFDDF5E7),
                        onTap: () => onPlay('Alphabet Highway Racing'),
                      ),
                      GameTile(
                        emoji: '🏎️',
                        title: 'Letter Rush 3D',
                        detail: 'Drive the city road and collect A to Z',
                        color: const Color(0xFFFFE3EC),
                        onTap: () => onPlay('Letter Rush 3D'),
                      ),
                      GameTile(
                        emoji: '🚀',
                        title: 'Number Archery',
                        detail: 'Shoot the targets from 1 to 100',
                        color: const Color(0xFFE4E7FF),
                        onTap: () => onPlay('Number Archery'),
                      ),
                      GameTile(
                        emoji: '👆',
                        title: 'Drag Numbers 1–100',
                        detail: 'Drag 1–5, 6–10, all the way to 100',
                        color: const Color(0xFFFFF1D9),
                        onTap: () => onPlay('Drag Numbers 1–100'),
                      ),
                      GameTile(
                        emoji: '🧩',
                        title: 'Match the pairs',
                        detail: 'Find the pictures that belong together',
                        color: const Color(0xFFF2E9FF),
                        onTap: () => onPlay('Matching game'),
                      ),
                      GameTile(
                        emoji: '⚡',
                        title: 'Quick quiz',
                        detail: 'Three quick questions to try',
                        color: const Color(0xFFFFF1D9),
                        onTap: () => onPlay('Quick quiz'),
                      ),
                      GameTile(
                        emoji: '🔢',
                        title: 'Number challenge',
                        detail: 'Practice counting and numbers',
                        color: const Color(0xFFE6F8EC),
                        onTap: () => onPlay('Numbers'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ],
  );
}

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.stars,
    required this.xp,
    required this.correct,
    required this.lessons,
    required this.carScore,
    required this.spaceScore,
  });
  final int stars, xp, correct, lessons, carScore, spaceScore;
  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      const SliverAppBar(pinned: true, title: Text('My progress')),
      SliverPadding(
        padding: const EdgeInsets.all(20),
        sliver: SliverList(
          delegate: SliverChildListDelegate([
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [purple, Color(0xFF9A80F3)],
                ),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 34,
                    backgroundColor: Colors.white24,
                    child: Text('😊', style: TextStyle(fontSize: 31)),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Level 2 • Curious Learner',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: (xp % 100) / 100,
                            minHeight: 9,
                            backgroundColor: Colors.white30,
                            color: orange,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${xp % 100} / 100 XP to next level ($xp total XP)',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const SectionTitle(
              title: 'Learning stats',
              subtitle: 'Look how far you’ve come!',
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    icon: Icons.menu_book_rounded,
                    value: '$lessons',
                    label: 'Lessons',
                    color: purple,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    icon: Icons.star_rounded,
                    value: '$stars',
                    label: 'Stars',
                    color: orange,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    icon: Icons.check_circle_rounded,
                    value: '$correct',
                    label: 'Correct',
                    color: green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            const SectionTitle(
              title: 'Keep it up',
              subtitle: 'Your learning journey is growing',
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                children: [
                  ProgressRow(label: 'Numbers', value: .7, color: green),
                  ProgressRow(label: 'ABC Letters', value: .45, color: purple),
                  ProgressRow(
                    label: 'Colors & Shapes',
                    value: .6,
                    color: orange,
                  ),
                  ProgressRow(
                    label: 'Animals',
                    value: .3,
                    color: Color(0xFFEC7596),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const SectionTitle(
              title: 'Mini-game scores',
              subtitle: 'Stars collected this session',
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    icon: Icons.directions_car_rounded,
                    value: '$carScore',
                    label: 'Car adventure',
                    color: green,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    icon: Icons.rocket_launch_rounded,
                    value: '$spaceScore',
                    label: 'Space blaster',
                    color: purple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const SectionTitle(
              title: 'Recent activity',
              subtitle: 'Little steps add up',
            ),
            const SizedBox(height: 10),
            const ActivityRow(
              icon: '✅',
              title: 'Numbers practice',
              time: 'Just now',
            ),
            const ActivityRow(
              icon: '🎨',
              title: 'Colors & Shapes',
              time: 'Today',
            ),
            const ActivityRow(
              icon: '⭐',
              title: 'Collected stars',
              time: 'Today',
            ),
          ]),
        ),
      ),
    ],
  );
}

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({
    super.key,
    required this.stars,
    required this.claimed,
    required this.onClaim,
  });
  final int stars;
  final bool claimed;
  final VoidCallback onClaim;
  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      const SliverAppBar(pinned: true, title: Text('Rewards')),
      SliverFillRemaining(
        hasScrollBody: false,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 128,
                height: 128,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF1D9),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text('⭐', style: TextStyle(fontSize: 78)),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'You’re doing great!',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  color: ink,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Every time you practice, you earn stars.',
                style: TextStyle(color: Colors.black54),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              Text(
                '$stars stars',
                style: const TextStyle(
                  fontSize: 33,
                  fontWeight: FontWeight.w900,
                  color: purple,
                ),
              ),
              const SizedBox(height: 28),
              const Text('🎁', style: TextStyle(fontSize: 86)),
              const SizedBox(height: 24),
              PrimaryButton(
                label: claimed ? 'Bonus claimed' : 'Claim a bonus +5 stars',
                onPressed: claimed ? () {} : onClaim,
              ),
              const SizedBox(height: 10),
              const Text(
                'Come back after your next lesson for more!',
                style: TextStyle(color: Colors.black45),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.name,
    required this.stars,
    required this.onSaveName,
    required this.onSettings,
    required this.onLogout,
  });
  final String name;
  final int stars;
  final Future<void> Function(String) onSaveName;
  final VoidCallback onSettings, onLogout;
  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      const SliverAppBar(pinned: true, title: Text('My profile')),
      SliverPadding(
        padding: const EdgeInsets.all(20),
        sliver: SliverList(
          delegate: SliverChildListDelegate([
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 46,
                    backgroundColor: Color(0xFFFFE3BA),
                    child: Text('😊', style: TextStyle(fontSize: 49)),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Level 2 • Curious Learner',
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 14),
                  StarPill(stars: stars),
                  const SizedBox(height: 18),
                  OutlinedButton(
                    onPressed: () => _editName(context, name),
                    child: const Text('Edit profile'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const SectionTitle(
              title: 'Your achievements',
              subtitle: 'Badges you’ve been working toward',
            ),
            const SizedBox(height: 12),
            const Row(
              children: [
                Expanded(
                  child: BadgeCard(emoji: '🌟', label: 'First star'),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: BadgeCard(emoji: '📚', label: 'Book buddy'),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: BadgeCard(emoji: '🎯', label: 'Sharp focus'),
                ),
              ],
            ),
            const SizedBox(height: 22),
            MenuTile(
              icon: Icons.settings_rounded,
              title: 'Settings',
              onTap: onSettings,
            ),
            MenuTile(
              icon: Icons.help_outline_rounded,
              title: 'Help & about',
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'Smart Kids Learning Buddy',
                children: const [
                  Text('Learn, play, and grow one little step at a time.'),
                ],
              ),
            ),
            MenuTile(
              icon: Icons.logout_rounded,
              title: 'Log out',
              onTap: onLogout,
            ),
          ]),
        ),
      ),
    ],
  );
  void _editName(BuildContext context, String current) {
    final controller = TextEditingController(text: current);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit profile'),
        content: TextField(
          controller: controller,
          decoration: inputDecoration('Your name', Icons.person_outline),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              await onSaveName(controller.text);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.soundOn,
    required this.offlineOn,
    required this.onSound,
    required this.onOffline,
    required this.onLogout,
  });
  final bool soundOn, offlineOn;
  final ValueChanged<bool> onSound, onOffline;
  final VoidCallback onLogout;
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool sound = widget.soundOn;
  late bool offline = widget.offlineOn;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SectionTitle(
          title: 'Learning settings',
          subtitle: 'Make the app feel right for you',
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          secondary: const Icon(Icons.volume_up_rounded, color: purple),
          title: const Text('Voice & sound'),
          value: sound,
          onChanged: (v) {
            setState(() => sound = v);
            widget.onSound(v);
          },
        ),
        SwitchListTile(
          secondary: const Icon(Icons.cloud_off_rounded, color: purple),
          title: const Text('Offline mode'),
          subtitle: const Text('Keep learning without a connection'),
          value: offline,
          onChanged: (v) {
            setState(() => offline = v);
            widget.onOffline(v);
          },
        ),
        ListTile(
          leading: const Icon(Icons.language_rounded, color: purple),
          title: const Text('Language'),
          trailing: const Text('English  ⌄'),
        ),
        const Divider(height: 30),
        const SectionTitle(
          title: 'Parent control',
          subtitle: 'A grown-up can manage these options',
        ),
        const SizedBox(height: 10),
        ListTile(
          leading: const Icon(Icons.lock_outline_rounded, color: purple),
          title: const Text('Parent PIN'),
          subtitle: const Text('Set a PIN to protect parent settings'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => _pinDialog(context),
        ),
        ListTile(
          leading: const Icon(Icons.info_outline_rounded, color: purple),
          title: const Text('About this app'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => showAboutDialog(
            context: context,
            applicationName: 'Smart Kids Learning Buddy',
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: widget.onLogout,
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Log out'),
        ),
      ],
    ),
  );
  void _pinDialog(BuildContext context) {
    final pin = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Parent PIN'),
        content: TextField(
          controller: pin,
          keyboardType: TextInputType.number,
          obscureText: true,
          maxLength: 4,
          decoration: inputDecoration('Enter 4 digits', Icons.lock_outline),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('PIN saved on this device')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });
  final String label;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 54,
    child: FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: purple,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      ),
      onPressed: onPressed,
      child: Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
    ),
  );
}

class FloatingEmoji extends StatefulWidget {
  const FloatingEmoji({super.key, required this.emoji, required this.fontSize});
  final String emoji;
  final double fontSize;

  @override
  State<FloatingEmoji> createState() => _FloatingEmojiState();
}

class _FloatingEmojiState extends State<FloatingEmoji>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);
  late final Animation<double> _bob = Tween<double>(
    begin: -9,
    end: 9,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: Text(widget.emoji, style: TextStyle(fontSize: widget.fontSize)),
    builder: (context, child) => Transform.translate(
      offset: Offset(0, _bob.value),
      child: Transform.rotate(
        angle: (_controller.value - .5) * .08,
        child: child,
      ),
    ),
  );
}

class ChoiceEntrance extends StatefulWidget {
  const ChoiceEntrance({super.key, required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  State<ChoiceEntrance> createState() => _ChoiceEntranceState();
}

class _ChoiceEntranceState extends State<ChoiceEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final Animation<double> _position = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutBack,
  );
  Timer? _delay;

  @override
  void initState() {
    super.initState();
    _delay = Timer(Duration(milliseconds: widget.index * 150), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _delay?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) {
      final progress = _controller.value;
      return Opacity(
        opacity: progress.clamp(0.0, 1.0).toDouble(),
        child: Transform.translate(
          offset: Offset(0, 22 * (1 - progress)),
          child: Transform.scale(
            scale: .92 + .08 * _position.value,
            child: child,
          ),
        ),
      );
    },
  );
}

class AnswerButton extends StatelessWidget {
  const AnswerButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.selectedCorrect,
    required this.selectedWrong,
  });
  final String label;
  final VoidCallback? onTap;
  final bool selectedCorrect, selectedWrong;
  @override
  Widget build(BuildContext context) {
    final color = selectedCorrect
        ? green
        : selectedWrong
        ? Colors.redAccent
        : Colors.white;
    return SizedBox(
      height: 54,
      child: AnimatedScale(
        scale: selectedCorrect || selectedWrong ? 1.035 : 1,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutBack,
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: selectedCorrect || selectedWrong
                ? Colors.white
                : ink,
            side: BorderSide(
              color: selectedCorrect ? green : lavender,
              width: 2,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Text(
            label,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}

class TopicCard extends StatelessWidget {
  const TopicCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.color,
    required this.onTap,
  });
  final String title, subtitle, emoji;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: .86, end: 1),
    duration: const Duration(milliseconds: 550),
    curve: Curves.elasticOut,
    builder: (context, scale, child) =>
        Transform.scale(scale: scale, child: child),
    child: Material(
      color: color,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 34)),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      color: ink,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class GameTile extends StatelessWidget {
  const GameTile({
    super.key,
    required this.emoji,
    required this.title,
    required this.detail,
    required this.color,
    required this.onTap,
  });
  final String emoji, title, detail;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Center(
                  child: Text(emoji, style: const TextStyle(fontSize: 32)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(detail, style: const TextStyle(color: Colors.black54)),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: purple,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, required this.subtitle});
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w900,
          color: ink,
        ),
      ),
      const SizedBox(height: 3),
      Text(
        subtitle,
        style: const TextStyle(color: Colors.black54, fontSize: 13),
      ),
    ],
  );
}

class StarPill extends StatelessWidget {
  const StarPill({super.key, required this.stars});
  final int stars;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF1D9),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, color: orange, size: 20),
        const SizedBox(width: 4),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, animation) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, .5),
              end: Offset.zero,
            ).animate(animation),
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: Text(
            '$stars',
            key: ValueKey(stars),
            style: const TextStyle(fontWeight: FontWeight.w900, color: ink),
          ),
        ),
      ],
    ),
  );
}

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });
  final IconData icon;
  final String value, label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      children: [
        Icon(icon, color: color),
        const SizedBox(height: 7),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: ink,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    ),
  );
}

class ProgressRow extends StatelessWidget {
  const ProgressRow({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });
  final String label;
  final double value;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w700, color: ink),
              ),
            ),
            Text(
              '${(value * 100).round()}%',
              style: const TextStyle(color: Colors.black54),
            ),
          ],
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 8,
            color: color,
            backgroundColor: const Color(0xFFF0EDF6),
          ),
        ),
      ],
    ),
  );
}

class ActivityRow extends StatelessWidget {
  const ActivityRow({
    super.key,
    required this.icon,
    required this.title,
    required this.time,
  });
  final String icon, title, time;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: CircleAvatar(backgroundColor: lavender, child: Text(icon)),
    title: Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.w700, color: ink),
    ),
    trailing: Text(
      time,
      style: const TextStyle(fontSize: 12, color: Colors.black45),
    ),
  );
}

class BadgeCard extends StatelessWidget {
  const BadgeCard({super.key, required this.emoji, required this.label});
  final String emoji, label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 5),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 32)),
        const SizedBox(height: 7),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: ink,
          ),
        ),
      ],
    ),
  );
}

class MenuTile extends StatelessWidget {
  const MenuTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    leading: Icon(icon, color: purple),
    title: Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.w700, color: ink),
    ),
    trailing: const Icon(Icons.chevron_right_rounded, color: Colors.black38),
  );
}

InputDecoration inputDecoration(String label, IconData icon) => InputDecoration(
  labelText: label,
  prefixIcon: Icon(icon, color: purple),
  filled: true,
  fillColor: Colors.white,
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: Color(0xFFE7E2F1)),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: Color(0xFFE7E2F1)),
  ),
);
