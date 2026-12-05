import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:seedscan2/pages/homePage.dart';
import 'package:seedscan2/theme/app_theme.dart';
import 'package:seedscan2/widgets/app_ui.dart';

class AuthenticateBiometric extends StatefulWidget {
  const AuthenticateBiometric({super.key});

  @override
  State<AuthenticateBiometric> createState() => _AuthenticateBiometricState();
}

class _AuthenticateBiometricState extends State<AuthenticateBiometric> {
  late final LocalAuthentication auth;
  bool _supportState = false;
  bool _isAuthenticating = false;

  @override
  void initState() {
    super.initState();
    auth = LocalAuthentication();
    auth.isDeviceSupported().then(
          (bool isSupported) => setState(() {
            _supportState = isSupported;
          }),
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: GlassPanel(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  borderRadius: 32,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.leafGreen.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.eco_rounded, size: 16, color: AppColors.leafGreen),
                            SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Smart corn seed analysis',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.leafGreen,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'SeedScan',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Secure access to your seed detection workspace.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: 190,
                        height: 190,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              AppColors.seedGreen.withValues(alpha: isDark ? 0.25 : 0.35),
                              Colors.white.withValues(alpha: isDark ? 0.04 : 0.55),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: isDark ? 0.10 : 0.8),
                          ),
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/fingerPrintPerson.gif',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.05)
                              : AppColors.mint.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.leafGreen.withValues(alpha: 0.14),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.leafGreen.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.verified_user_outlined,
                                  color: AppColors.leafGreen),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _supportState
                                    ? 'This app is protected with biometric authentication. Verify your identity to continue.'
                                    : 'Biometric authentication is not supported on this device.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      PrimaryGradientButton(
                        label: _isAuthenticating ? 'Authenticating...' : 'Unlock with Biometrics',
                        icon: Icons.fingerprint_rounded,
                        onPressed: _isAuthenticating ? null : _authenticate,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Your data stays on this device.',
                        style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _authenticate() async {
    if (_isAuthenticating) return;
    setState(() => _isAuthenticating = true);
    try {
      final bool authenticated = await auth.authenticate(
        localizedReason: 'Unlock with your biometrics to continue.',
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
      if (!mounted) return;
      if (authenticated) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const Homepage()),
        );
      }
    } on PlatformException catch (e) {
      debugPrint('Biometric auth error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Authentication was not completed. Please try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isAuthenticating = false);
    }
  }
}
