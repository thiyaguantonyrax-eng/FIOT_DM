import 'package:fiotplatform_web/Presentation/signup_Manually.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../Helper/Route_Helper.dart';

class SignInChoiceScreen extends ConsumerStatefulWidget {
  const SignInChoiceScreen({super.key});

  @override
  ConsumerState<SignInChoiceScreen> createState() => _SignInChoiceScreenState();
}

class _SignInChoiceScreenState extends ConsumerState<SignInChoiceScreen> {

  String webClientId = '657177101784-mga77j2rff4og7tqqmtpqjgmvgnobfcf.apps.googleusercontent.com';
  String iosClientId = '657177101784-2d781ud07kpjqhjjjkgo5irhes2n36pv.apps.googleusercontent.com';

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 980;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          // Left panel
          Expanded(
            flex: isWide ? 1 : 2,
            child: Container(
              margin: const EdgeInsets.only(left: 16, right: 8, bottom: 16, top: 16),
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 50),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 18, offset: const Offset(0, 8))],
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Welcome to",
                          style: TextStyle(fontSize: 18, color: Colors.black54, height: 1.2)),
                      const SizedBox(height: 6),
                      const Text("FIOT Digital Master",
                          style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, height: 1.12)),
                      const SizedBox(height: 18),
                      Text(
                        "Choose how you’d like to sign in.",
                        style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                      ),
                      const SizedBox(height: 28),

                      // --- Google Sign-in button (brand-like) ---
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: OutlinedButton.icon(
                          onPressed: (){
                            _onGoogleSignIn();
                          },
                          icon: Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: Image.asset(
                              'assets/images/google.png',   // 24x24 Google "G" icon
                              width: 18, height: 18,
                            ),
                          ),
                          label: const Text(
                            'Continue with Google',
                            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: Color(0xFFE0E0E0)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: Divider(color: Colors.grey.shade300)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text('OR', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                          ),
                          Expanded(child: Divider(color: Colors.grey.shade300)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const ManualSignInScreen()),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text('Sign in manually'),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        "By continuing, you agree to the Terms of Service and Privacy Policy.",
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          if (isWide)
            Expanded(
              flex: 1,
              child: Container(
                margin: const EdgeInsets.only(
                    right: 16, left: 8, bottom: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: const Color(0xFFF5F7FA),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  "assets/images/loginBackground.png",
                  fit: BoxFit.cover,
                  alignment: Alignment.centerRight,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _onGooglePressed(BuildContext context) async {
    // TODO: Plug in your real Google sign-in here (Firebase Auth or google_sign_in).
    // For now we just show a placeholder SnackBar.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Google Sign-In pressed')),
    );

    // Example with google_sign_in (uncomment after adding dependency & setup):
    //
    // final googleSignIn = GoogleSignIn(
    //   clientId: kIsWeb ? '<YOUR_WEB_CLIENT_ID>.apps.googleusercontent.com' : null,
    //   scopes: ['email', 'profile'],
    // );
    // final account = await googleSignIn.signIn();
    // if (account == null) return; // user canceled
    // // proceed -> get auth details / pass token to backend, then navigate:
    // Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Dashboard()));
  }

  Future<void> _onGoogleSignIn() async {
    try {
      if (kIsWeb) {
        await FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider());
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, Routes.dashboard);
        return;
      }

      // 1) Initialize once (you can also do this in initState)
      await GoogleSignIn.instance.initialize(
        clientId: iosClientId,
        serverClientId: webClientId, // REQUIRED on Android
      );

      // Optional: try silent, then interactive if needed
      await GoogleSignIn.instance.attemptLightweightAuthentication();

      // 2) Interactive sign-in
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = (await account.authentication).idToken;

      if (idToken == null || idToken.isEmpty) {
        throw Exception('Empty idToken from Google');
      }

      final cred = GoogleAuthProvider.credential(idToken: idToken);
      await FirebaseAuth.instance.signInWithCredential(cred);

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, Routes.password);
    } on GoogleSignInException catch (e) {
      debugPrint('GoogleSignInException: ${e.code} - ${e.description}');
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthException: ${e.code} - ${e.message}');
    } catch (e) {
      debugPrint('Google sign-in error: $e');
    }
  }

}

