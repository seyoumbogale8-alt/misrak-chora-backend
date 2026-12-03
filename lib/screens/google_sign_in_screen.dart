import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class GoogleSignInScreen extends StatefulWidget {
  const GoogleSignInScreen({super.key});

  @override
  State<GoogleSignInScreen> createState() => _GoogleSignInScreenState();
}

class _GoogleSignInScreenState extends State<GoogleSignInScreen> {
  static const _hospitalPhone = '0252115095';
  bool _signingIn = false;
  String? _errorMessage;

  Future<void> _signInWithGoogle() async {
    setState(() {
      _signingIn = true;
      _errorMessage = null;
    });
    try {
      final provider = GoogleAuthProvider();
      if (kIsWeb) {
        await FirebaseAuth.instance.signInWithPopup(provider);
      } else {
        await FirebaseAuth.instance.signInWithProvider(provider);
      }
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = switch (error.code) {
          'popup-closed-by-user' => 'Sign-in was cancelled. / የመግባት ሂደቱ ተሰርዟል።',
          'operation-not-allowed' =>
            'Google sign-in is not enabled yet. / የGoogle መግቢያ ገና አልተከፈተም።',
          _ => 'Google sign-in failed. Please try again. / እባክዎ ደግመው ይሞክሩ።',
        };
      });
    } catch (error, stackTrace) {
      debugPrint('Google sign-in failed: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Google sign-in failed. Please try again. / እባክዎ ደግመው ይሞክሩ።';
      });
    } finally {
      if (mounted) setState(() => _signingIn = false);
    }
  }

  Future<void> _callHospital() async {
    try {
      final launched = await launchUrl(
        Uri(scheme: 'tel', path: _hospitalPhone),
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Call 0252115095 for assistance.')),
        );
      }
    } catch (error, stackTrace) {
      debugPrint('Could not open phone dialer: $error\n$stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Call 0252115095 for assistance.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            children: [
              Image.asset('assets/logo.jpg', height: 128),
              const SizedBox(height: 20),
              Text(
                'Misrak Chora - የምስራቅ ጮራ',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF1E3A8A),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'ቻት ለመጀመርና የቀድሞ ውይይቶችዎን ለማግኘት በGoogle ይግቡ።\n'
                'Sign in with Google to chat and access your saved conversations.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                'ውይይቶችዎ በGoogle መለያዎ ይቀመጣሉ፤ እርስዎ ብቻ የራስዎን ታሪክ ማየት ይችላሉ።\n'
                'Your chat history is saved to your account and is accessible only to you.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _signingIn ? null : _signInWithGoogle,
                icon: _signingIn
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.login_rounded),
                label: Text(
                  _signingIn
                      ? 'Signing in… / በመግባት ላይ…'
                      : 'Continue with Google / በGoogle ይግቡ',
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: _callHospital,
                icon: const Icon(Icons.call),
                label: const Text('Call 0252115095'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
