import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme.dart';
import 'views/home_view.dart';
import 'views/onboarding_view.dart';
import 'views/login_view.dart';
import 'views/terms_view.dart';
import 'firebase_options.dart';
import 'controllers/categoria_controller.dart';
import 'controllers/ambiente_controller.dart';
import 'controllers/auth_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase initialization error: $e");
  }
  
  // Injeção de dependência global do GetX
  Get.put(AuthController());
  Get.put(CategoriaController());
  Get.put(AmbienteController());

  // Verificar se o onboarding já foi concluído
  final prefs = await SharedPreferences.getInstance();
  final onboardingCompleto = prefs.getBool('onboardingCompleto') ?? false;

  runApp(TombamentosApp(onboardingCompleto: onboardingCompleto));
}

class TombamentosApp extends StatelessWidget {
  final bool onboardingCompleto;

  const TombamentosApp({super.key, required this.onboardingCompleto});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Controle de Tombamentos',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      getPages: [
        GetPage(name: '/login', page: () => const LoginView()),
        GetPage(name: '/home', page: () => const HomeView()),
        GetPage(name: '/terms', page: () => const TermsView()),
        GetPage(name: '/onboarding', page: () => const OnboardingView()),
      ],
      home: onboardingCompleto
          ? const _AuthGate()
          : const OnboardingView(),
    );
  }
}

/// Widget que decide a tela inicial baseado no estado de autenticação
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Carregando
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF6200EA), Color(0xFF3700B3)],
                ),
              ),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
          );
        }

        // Não logado
        if (!snapshot.hasData || snapshot.data == null) {
          return const LoginView();
        }

        // Logado → verificar termos
        return FutureBuilder<bool>(
          future: Get.find<AuthController>().checkTermsAccepted(),
          builder: (context, termsSnapshot) {
            if (termsSnapshot.connectionState == ConnectionState.waiting) {
              return Scaffold(
                body: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF6200EA), Color(0xFF3700B3)],
                    ),
                  ),
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),
              );
            }

            if (termsSnapshot.data == true) {
              return const HomeView();
            } else {
              return const TermsView();
            }
          },
        );
      },
    );
  }
}
