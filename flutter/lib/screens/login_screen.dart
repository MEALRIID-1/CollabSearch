import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/app_state.dart';
import '../widgets/shared_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController(text: 'alice@collabsearch.com');
  final _passCtrl  = TextEditingController(text: 'password123');
  final _fNameCtrl = TextEditingController();
  final _lNameCtrl = TextEditingController();
  final _jobCtrl   = TextEditingController();
  final _regEmailCtrl = TextEditingController();
  final _regPassCtrl  = TextEditingController();
  bool _obscure = true;
  bool _isRegister = false;

  @override void dispose() {
    for (final c in [_emailCtrl, _passCtrl, _fNameCtrl, _lNameCtrl, _jobCtrl, _regEmailCtrl, _regPassCtrl]) c.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthState>();
    bool ok;
    if (_isRegister) {
      ok = await auth.register(_regEmailCtrl.text.trim(), _regPassCtrl.text.trim(), _fNameCtrl.text.trim(), _lNameCtrl.text.trim(), _jobCtrl.text.trim());
    } else {
      ok = await auth.login(_emailCtrl.text.trim(), _passCtrl.text.trim());
    }
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(auth.error ?? 'Erreur de connexion'), backgroundColor: AppColors.danger, behavior: SnackBarBehavior.floating));
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthState>().loading;
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(children: [
        // Background decoration
        Positioned(top: -100, left: -100, child: Container(width: 400, height: 400,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [AppColors.primary.withOpacity(0.15), Colors.transparent])))),
        Positioned(bottom: -120, right: -80, child: Container(width: 350, height: 350,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [AppColors.secondary.withOpacity(0.1), Colors.transparent])))),
        // Centered card
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                // Logo
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(width: 44, height: 44,
                    decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDark]), borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 4))]),
                    child: const Icon(Icons.search_rounded, color: Colors.white, size: 22)),
                  const SizedBox(width: 12),
                  const Text('CollabSearch', style: TextStyle(color: AppColors.textPrimary, fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                ]),
                const SizedBox(height: 10),
                Text(_isRegister ? 'Créez votre compte' : 'Connectez-vous à votre espace',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 14), textAlign: TextAlign.center),
                const SizedBox(height: 32),
                // Card
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 24, offset: const Offset(0, 8))],
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    if (_isRegister) ..._registerFields() else ..._loginFields(),
                    const SizedBox(height: 24),
                    GradientButton(label: _isRegister ? 'Créer mon compte' : 'Se connecter', loading: loading, onTap: _submit),
                    const SizedBox(height: 20),
                    // Toggle
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(_isRegister ? 'Déjà un compte ?' : 'Pas encore inscrit ?',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => setState(() => _isRegister = !_isRegister),
                        child: Text(_isRegister ? 'Se connecter' : 'S\'inscrire',
                          style: const TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                    ]),
                  ]),
                ),
                const SizedBox(height: 20),
                Text('Démo : alice@collabsearch.com / password123',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11), textAlign: TextAlign.center),
              ]),
            ),
          ),
        ),
      ]),
    );
  }

  List<Widget> _loginFields() => [
    AppTextField(label: 'Email', controller: _emailCtrl, hint: 'votre@email.com', icon: Icons.email_outlined),
    const SizedBox(height: 14),
    AppTextField(label: 'Mot de passe', controller: _passCtrl, hint: '••••••••', icon: Icons.lock_outline, obscure: _obscure,
      suffix: IconButton(onPressed: () => setState(() => _obscure = !_obscure), icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 16, color: AppColors.textMuted), splashRadius: 16)),
  ];

  List<Widget> _registerFields() => [
    Row(children: [
      Expanded(child: AppTextField(label: 'Prénom *', controller: _fNameCtrl, hint: 'Alice')),
      const SizedBox(width: 12),
      Expanded(child: AppTextField(label: 'Nom *', controller: _lNameCtrl, hint: 'Martin')),
    ]),
    const SizedBox(height: 14),
    AppTextField(label: 'Poste', controller: _jobCtrl, hint: 'Chef de projet'),
    const SizedBox(height: 14),
    AppTextField(label: 'Email *', controller: _regEmailCtrl, hint: 'votre@email.com', icon: Icons.email_outlined),
    const SizedBox(height: 14),
    AppTextField(label: 'Mot de passe *', controller: _regPassCtrl, hint: '••••••••', icon: Icons.lock_outline, obscure: _obscure,
      suffix: IconButton(onPressed: () => setState(() => _obscure = !_obscure), icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 16, color: AppColors.textMuted), splashRadius: 16)),
  ];
}
