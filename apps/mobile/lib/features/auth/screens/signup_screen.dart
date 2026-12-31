import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../core/network/api_client.dart';
import '../providers/auth_provider.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

enum SignupStep { register, verifyEmail }

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _otpController = TextEditingController();

  SignupStep _currentStep = SignupStep.register;
  bool _isLoading = false;
  bool _isVerifyLoading = false;
  bool _showPassword = false;
  String? _errorMessage;
  String? _verifyMessage;
  String? _pendingAccessToken;
  String? _pendingRefreshToken;
  Map<String, dynamic>? _pendingUser;

  @override
  void initState() {
    super.initState();
    _otpController.addListener(() {
      if (_otpController.text.length == 6 && !_isVerifyLoading) {
        _handleVerifyEmail();
      }
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    setState(() => _errorMessage = null);
    if (_firstNameController.text.isEmpty ||
        _lastNameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      setState(() => _errorMessage = 'Please fill in all fields');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final response = await api.post('/auth/register', data: {
        'firstName': _firstNameController.text,
        'lastName': _lastNameController.text,
        'email': _emailController.text,
        'phone': _phoneController.text.replaceAll(' ', '').startsWith('+91')
            ? _phoneController.text.replaceAll(' ', '')
            : '+91${_phoneController.text.replaceAll(' ', '')}',
        'password': _passwordController.text,
        'role': 'PATIENT',
      });

      if (response.data['success'] == true) {
        final data = response.data['data'];
        _pendingAccessToken = data['accessToken'];
        _pendingRefreshToken = data['refreshToken'];
        _pendingUser = data['user'] is Map<String, dynamic> ? data['user'] : null;
        
        if (mounted) {
          setState(() {
            _currentStep = SignupStep.verifyEmail;
            _errorMessage = null;
          });
          _handleSendEmailOTP();
        }
      } else {
        setState(() => _errorMessage = response.data['error'] ?? 'Could not register');
      }
    } on DioException catch (e) {
      setState(() {
        _errorMessage = e.response?.data['error'] ?? 'Network error occurred. Please try again.';
      });
    } catch (e) {
      setState(() => _errorMessage = e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleSendEmailOTP() async {
    setState(() {
      _verifyMessage = null;
      _errorMessage = null;
      _isVerifyLoading = true;
    });
    try {
      final response = await api.post('/auth/send-email-otp', data: {
        'email': _emailController.text,
      });
      if (response.data['success'] == true) {
        setState(() => _verifyMessage = 'Verification code sent to your email.');
      } else {
        setState(() => _errorMessage = response.data['error'] ?? 'Could not send OTP');
      }
    } on DioException catch (e) {
      setState(() {
        _errorMessage = e.response?.data['error'] ?? 'Network error occurred. Please try again.';
      });
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) setState(() => _isVerifyLoading = false);
    }
  }

  Future<void> _handleVerifyEmail() async {
    if (_otpController.text.length != 6) {
       setState(() => _errorMessage = 'Please enter a 6-digit code');
       return;
    }
    setState(() {
      _verifyMessage = null;
      _errorMessage = null;
      _isVerifyLoading = true;
    });
    try {
      final response = await api.post('/auth/verify-email', data: {
        'email': _emailController.text,
        'otp': _otpController.text,
      });
      if (response.data['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        if (_pendingAccessToken != null) {
          await prefs.setString('accessToken', _pendingAccessToken!);
        }
        if (_pendingRefreshToken != null) {
          await prefs.setString('refreshToken', _pendingRefreshToken!);
        }
        if (_pendingUser != null && _pendingAccessToken != null) {
          ref.read(authProvider.notifier).setAuth(_pendingUser!, _pendingAccessToken!);
        }
        if (mounted) context.go('/dashboard');
      } else {
        setState(() => _errorMessage = response.data['error'] ?? 'Invalid OTP');
      }
    } on DioException catch (e) {
      setState(() {
        _errorMessage = e.response?.data['error'] ?? 'Network error occurred. Please try again.';
      });
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) setState(() => _isVerifyLoading = false);
    }
  }

  Future<void> _handleGoogleSignUp() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      String? idToken;
      if (kIsWeb) {
        final GoogleAuthProvider googleProvider = GoogleAuthProvider();
        googleProvider.addScope('email');
        googleProvider.addScope('profile');
        final UserCredential userCredential = await FirebaseAuth.instance.signInWithPopup(googleProvider);
        idToken = await userCredential.user?.getIdToken();
      } else {
        await GoogleSignIn.instance.initialize(
          serverClientId: '957311456652-je3042iu1bjbove3m8ee7j86lh8tnkj7.apps.googleusercontent.com',
        );
        final GoogleSignInAccount googleUser = await GoogleSignIn.instance.authenticate();
        idToken = googleUser.authentication.idToken;
      }

      if (idToken == null) {
        throw Exception('Failed to retrieve Google ID token.');
      }

      final response = await api.post('/auth/google', data: {'credential': idToken});
      if (response.data['success'] == true) {
        final data = response.data['data'];
        final accessToken = data['accessToken'];
        final refreshToken = data['refreshToken'];
        final prefs = await SharedPreferences.getInstance();
        await Future.wait([
          prefs.setString('accessToken', accessToken),
          prefs.setString('refreshToken', refreshToken),
        ]);
        ref.read(authProvider.notifier).setAuth(data['user'], accessToken);
        if (mounted) context.go('/dashboard');
      } else {
        setState(() => _errorMessage = response.data['error'] ?? 'Google sign-up failed');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString().replaceAll('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F172A), Color(0xFF064E3B), Color(0xFF065F46)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: -60,
                right: -60,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF10B981).withValues(alpha: 0.14),
                  ),
                ),
              ),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 410),
                    padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: const Color(0xFFD1FAE5), width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.22),
                          offset: const Offset(0, 18),
                          blurRadius: 34,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Compact Brand Header
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(color: const Color(0xFFA7F3D0)),
                              ),
                              child: Center(
                                child: Image.asset(
                                  'assets/logo.png',
                                  width: 30,
                                  height: 30,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.health_and_safety_rounded, color: Color(0xFF059669), size: 24),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Create Account',
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF0F172A), letterSpacing: -0.4),
                                  ),
                                  Text(
                                    'Join Mission100 Hospital • Free Wellness Tools',
                                    style: TextStyle(fontSize: 11.5, color: Color(0xFF059669), fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        if (_errorMessage != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: const Color(0xFFFEE2E2), borderRadius: BorderRadius.circular(10)),
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5, fontWeight: FontWeight.w600),
                              textAlign: TextAlign.center,
                            ),
                          ),

                        if (_verifyMessage != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: const Color(0xFFD1FAE5), borderRadius: BorderRadius.circular(10)),
                            child: Text(
                              _verifyMessage!,
                              style: const TextStyle(color: Color(0xFF047857), fontSize: 12.5, fontWeight: FontWeight.w600),
                              textAlign: TextAlign.center,
                            ),
                          ),

                        if (_currentStep == SignupStep.verifyEmail) ...[
                          const Text('Verify your email', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                          const SizedBox(height: 4),
                          Text('We sent a 6-digit code to ${_emailController.text}', style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 46,
                            child: ElevatedButton(
                              onPressed: _isVerifyLoading ? null : _handleSendEmailOTP,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFF1F5F9),
                                foregroundColor: const Color(0xFF334155),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 0,
                              ),
                              child: _isVerifyLoading
                                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                  : const Text('Resend Verification Code', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text('Verification Code', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF334155))),
                          const SizedBox(height: 6),
                          SizedBox(
                            height: 50,
                            child: TextField(
                              controller: _otpController,
                              keyboardType: TextInputType.number,
                              maxLength: 6,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 20, letterSpacing: 8, fontWeight: FontWeight.bold),
                              decoration: InputDecoration(
                                counterText: '',
                                hintText: '000000',
                                hintStyle: const TextStyle(color: Color(0xFF94A3B8), letterSpacing: 8, fontSize: 20),
                                filled: true,
                                fillColor: const Color(0xFFF8FAFC),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _isVerifyLoading || _otpController.text.length != 6 ? null : _handleVerifyEmail,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF059669),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              child: _isVerifyLoading
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Text('Verify Email', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                            ),
                          ),
                        ] else ...[
                          // Name Row
                          Row(
                            children: [
                              Expanded(
                                child: _compactField(
                                  label: 'First Name',
                                  controller: _firstNameController,
                                  hint: 'John',
                                  icon: Icons.person_outline_rounded,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _compactField(
                                  label: 'Last Name',
                                  controller: _lastNameController,
                                  hint: 'Doe',
                                  icon: Icons.person_outline_rounded,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          _compactField(
                            label: 'Email Address',
                            controller: _emailController,
                            hint: 'you@example.com',
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 10),

                          // Phone Number
                          const Text('Phone Number', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF334155))),
                          const SizedBox(height: 4),
                          SizedBox(
                            height: 45,
                            child: TextField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                              decoration: InputDecoration(
                                hintText: '98765 43210',
                                hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                                prefixIcon: const Padding(
                                  padding: EdgeInsets.only(left: 12, right: 6),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.phone_outlined, size: 18, color: Color(0xFF059669)),
                                      SizedBox(width: 6),
                                      Text('+91', style: TextStyle(color: Color(0xFF0F172A), fontSize: 13.5, fontWeight: FontWeight.w700)),
                                    ],
                                  ),
                                ),
                                filled: true,
                                fillColor: const Color(0xFFF8FAFC),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Password
                          const Text('Password', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF334155))),
                          const SizedBox(height: 4),
                          SizedBox(
                            height: 45,
                            child: TextField(
                              controller: _passwordController,
                              obscureText: !_showPassword,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                              decoration: InputDecoration(
                                hintText: 'Create a strong password',
                                hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 18, color: Color(0xFF059669)),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                    size: 18,
                                    color: const Color(0xFF64748B),
                                  ),
                                  onPressed: () => setState(() => _showPassword = !_showPassword),
                                ),
                                filled: true,
                                fillColor: const Color(0xFFF8FAFC),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Create Account Button
                          SizedBox(
                            height: 48,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF059669)]),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF10B981).withValues(alpha: 0.30),
                                    offset: const Offset(0, 6),
                                    blurRadius: 14,
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _handleSignup,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                child: Text(
                                  _isLoading ? 'Creating Account...' : 'Create Account',
                                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Google + Phone OTP quick signup
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _isLoading ? null : _handleGoogleSignUp,
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 42),
                                    side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    backgroundColor: const Color(0xFFF8FAFC),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        'assets/google-icon.png',
                                        width: 17,
                                        height: 17,
                                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.g_mobiledata, size: 19),
                                      ),
                                      const SizedBox(width: 6),
                                      const Flexible(
                                        child: Text('Google', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Color(0xFF1E293B), fontSize: 12.5, fontWeight: FontWeight.w700)),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: null,
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 42),
                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                    side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    backgroundColor: const Color(0xFFF1F5F9),
                                    disabledBackgroundColor: const Color(0xFFF1F5F9),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.phone_android_rounded, size: 15, color: Color(0xFF94A3B8)),
                                      SizedBox(width: 5),
                                      Flexible(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text('Phone OTP', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11.5, fontWeight: FontWeight.w700, height: 1.1)),
                                            Text('Coming Soon', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Color(0xFF94A3B8), fontSize: 9.5, fontWeight: FontWeight.w600, height: 1.1)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Footer
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text("Already have an account? ", style: TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w500)),
                              TextButton(
                                onPressed: () => context.push('/login'),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text('Sign In', style: TextStyle(color: Color(0xFF059669), fontSize: 13, fontWeight: FontWeight.w800)),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                left: 8,
                child: TextButton.icon(
                  onPressed: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      GoRouter.maybeOf(context)?.go('/');
                    }
                  },
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 17),
                  label: const Text('Back', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.12),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _compactField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF334155))),
        const SizedBox(height: 4),
        SizedBox(
          height: 45,
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              prefixIcon: Icon(icon, size: 18, color: const Color(0xFF059669)),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5)),
            ),
          ),
        ),
      ],
    );
  }
}
