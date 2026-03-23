import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'firebase_options.dart';
import 'core/app_theme.dart';
import 'core/app_strings.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/transaction_viewmodel.dart';
import 'views/auth/login_screen.dart';
import 'views/home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Khởi tạo locale tiếng Việt cho DateFormat
  await initializeDateFormatting('vi', null);
  await initializeDateFormatting('vi_VN', null);
  runApp(const LixiApp());
}

class LixiApp extends StatelessWidget {
  const LixiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProxyProvider<AuthViewModel, TransactionViewModel>(
          create: (_) => TransactionViewModel(),
          update: (_, auth, tx) {
            tx?.updateUserId(auth.currentUser?.uid);
            return tx ?? TransactionViewModel();
          },
        ),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        theme: AppTheme.theme,
        debugShowCheckedModeBanner: false,
        // ── Localization cho date picker tiếng Việt ──
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('vi', 'VN'), Locale('en', 'US')],
        locale: const Locale('vi', 'VN'),
        home: Consumer<AuthViewModel>(
          builder: (context, authVm, _) {
            // Nếu đã đăng nhập -> vào home, chưa -> login
            if (authVm.isLoggedIn) {
              return const HomeScreen();
            }
            return const LoginScreen();
          },
        ),
      ),
    );
  }
}
