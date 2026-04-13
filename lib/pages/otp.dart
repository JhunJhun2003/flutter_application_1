import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/pages/dashboard.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// Override when testing on a physical Android device (use your PC's LAN IP).
/// Example: `const String? kApiBaseUrlOverride = 'http://192.168.1.5:8000';`
const String? kApiBaseUrlOverride = null;

String _apiBaseUrl() {
  if (kApiBaseUrlOverride != null && kApiBaseUrlOverride!.trim().isNotEmpty) {
    return kApiBaseUrlOverride!.trim();
  }
  if (kIsWeb) return 'http://130.94.22.119:8000';
  // Android emulator reaches the host machine via 10.0.2.2 (not 127.0.0.1).
  if (defaultTargetPlatform == TargetPlatform.android) {
    return 'http://130.94.22.119:8000';
  }
  return 'http://130.94.22.119:8000';
}

Map<String, String> _jsonHeaders() => {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

class Otp extends StatefulWidget {
  const Otp({super.key});

  @override
  State<Otp> createState() => _OtpState();
}

class _OtpState extends State<Otp> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  bool _isSendingOtp = false;
  bool _isVerifying = false;
  bool _otpSent = false;

  String? _validateEmailOnly(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    if (!value.contains('@') || !value.contains('.')) {
      return 'Please enter a valid email';
    }
    return null;
  }

  Future<void> _sendOtp() async {
    // Do not run full Form.validate() here — the OTP field is still empty.
    final emailError = _validateEmailOnly(_emailController.text.trim());
    if (emailError != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(emailError), backgroundColor: Colors.orange),
        );
      }
      return;
    }

    setState(() => _isSendingOtp = true);

    final base = _apiBaseUrl();
    try {
      final response = await http
          .post(
            Uri.parse('$base/api/login-with-otp'),
            headers: _jsonHeaders(),
            body: jsonEncode({'email': _emailController.text.trim()}),
          )
          .timeout(const Duration(seconds: 30));

      setState(() => _isSendingOtp = false);

      if (kDebugMode) {
        debugPrint('login-with-otp ${response.statusCode} ${response.body}');
      }

      final dynamic decoded = _decodeBody(response.body);
      final okSend = response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 204;
      if (okSend) {
        setState(() => _otpSent = true);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _messageFromResponse(decoded) ?? 'OTP sent to your email',
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          final detail = _errorMessage(
            decoded,
            'Could not send OTP (${response.statusCode})',
          );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(detail), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      setState(() => _isSendingOtp = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Request failed: $e\n'
              'Host: $base (physical Android? set kApiBaseUrlOverride to your PC IP)',
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 6),
          ),
        );
      }
    }
  }

  Future<void> _verifyOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isVerifying = true);

    final base = _apiBaseUrl();
    try {
      final response = await http
          .post(
            Uri.parse('$base/api/verify-otp'),
            headers: _jsonHeaders(),
            body: jsonEncode({
              'email': _emailController.text.trim(),
              'otp': _otpController.text.trim(),
              // Some Laravel apps validate `code` instead of `otp`; harmless if ignored.
              'code': _otpController.text.trim(),
            }),
          )
          .timeout(const Duration(seconds: 30));

      setState(() => _isVerifying = false);

      if (kDebugMode) {
        debugPrint('verify-otp ${response.statusCode} ${response.body}');
      }

      final dynamic decoded = _decodeBody(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        await _persistTokenIfAny(decoded);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _messageFromResponse(decoded) ?? 'Login successful!',
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const Dashboard()),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _errorMessage(
                  decoded,
                  'Verification failed (${response.statusCode})',
                ),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      setState(() => _isVerifying = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Request failed: $e\nHost: $base'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 6),
          ),
        );
      }
    }
  }

  dynamic _decodeBody(String body) {
    try {
      return jsonDecode(body);
    } catch (_) {
      return null;
    }
  }

  String? _messageFromResponse(dynamic data) {
    if (data is Map && data['message'] is String) return data['message'] as String;
    return null;
  }

  String _errorMessage(dynamic data, String fallback) {
    if (data is Map) {
      final msg = data['message'];
      if (msg is String && msg.isNotEmpty) return msg;
      final errors = data['errors'];
      if (errors is Map) {
        return errors.values.map((e) => e.toString()).join('\n');
      }
    }
    return fallback;
  }

  Future<void> _persistTokenIfAny(dynamic data) async {
    if (data is! Map) return;
    String? token;
    final direct = data['token'] ??
        data['access_token'] ??
        data['plainTextToken'];
    if (direct is String) token = direct;
    final nested = data['data'];
    if (token == null && nested is Map) {
      final t = nested['token'] ??
          nested['access_token'] ??
          nested['plainTextToken'];
      if (t is String) token = t;
    }
    if (token != null && token.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login with OTP'),
        backgroundColor: Theme.of(context).primaryColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              const Text(
                'OTP Login',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                'Enter your email to receive a code, then verify to sign in',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'example@email.com',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  if (!value.contains('@') || !value.contains('.')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSendingOtp ? null : _sendOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isSendingOtp
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Send OTP', style: TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _otpController,
                decoration: InputDecoration(
                  labelText: 'OTP code',
                  hintText: _otpSent
                      ? 'Enter the code from your email'
                      : 'Send OTP to your email first',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.pin_outlined),
                ),
                keyboardType: TextInputType.number,
                maxLength: 8,
                buildCounter: (
                  context, {
                  required currentLength,
                  required isFocused,
                  maxLength,
                }) =>
                    null,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter the OTP';
                  }
                  if (value.trim().length < 4) {
                    return 'Enter a valid OTP';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isVerifying ? null : _verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isVerifying
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Verify & continue', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
