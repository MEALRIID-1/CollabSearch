import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'services/app_state.dart';
import 'screens/login_screen.dart';
import 'widgets/main_layout.dart';

void main() => runApp(const CollabSearchApp());

class CollabSearchApp extends StatelessWidget {
  const CollabSearchApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthState()),
        ChangeNotifierProvider(create: (_) => DashboardState()),
        ChangeNotifierProvider(create: (_) => ProjectsState()),
        ChangeNotifierProvider(create: (_) => TasksState()),
        ChangeNotifierProvider(create: (_) => MeetingsState()),
        ChangeNotifierProvider(create: (_) => DocumentsState()),
        ChangeNotifierProvider(create: (_) => TeamState()),
        ChangeNotifierProvider(create: (_) => HistoryState()),
      ],
      child: MaterialApp(
        title: 'CollabSearch',
        debugShowCheckedModeBanner: false,
        theme: appTheme(),
        home: const _AppEntry(),
      ),
    );
  }
}

class _AppEntry extends StatefulWidget {
  const _AppEntry();
  @override State<_AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<_AppEntry> {
  bool _checking = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<AuthState>().tryAutoLogin();
      if (mounted) setState(() => _checking = false);
    });
  }
  @override
  Widget build(BuildContext context) {
    if (_checking) return const Scaffold(backgroundColor: AppColors.bgDark, body: Center(child: CircularProgressIndicator(color: AppColors.primary)));
    return context.watch<AuthState>().isLoggedIn ? const MainLayout() : const LoginScreen();
  }
}
