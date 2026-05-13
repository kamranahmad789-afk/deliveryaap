import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'QuickDelivery 2026',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF5722),
          primary: const Color(0xFFFF5722),
          surface: const Color(0xFFF8F9FA),
        ),
        textTheme: GoogleFonts.plusJakartaSansTextTheme(),
      ),
      home: const RoleSelectionScreen(),
    );
  }
}

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background Decoration
          Positioned(
            top: -100,
            right: -100,
            child: CircleAvatar(
              radius: 150,
              backgroundColor: primaryColor.withValues(alpha: 0.05),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 60),
                  Icon(Icons.delivery_dining_rounded, size: 60, color: primaryColor),
                  const SizedBox(height: 24),
                  Text(
                    'Welcome to\nQuickie',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Choose how you want to use the app',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 18),
                  ),
                  const Spacer(),
                  // Selection Cards
                  _roleCard(
                    context,
                    title: 'I am a Customer',
                    subtitle: 'Order delivery or move items',
                    icon: Icons.person_rounded,
                    role: 'Customer',
                  ),
                  const SizedBox(height: 20),
                  _roleCard(
                    context,
                    title: 'I am a Driver',
                    subtitle: 'Start earning by delivering orders',
                    icon: Icons.local_shipping_rounded,
                    role: 'Driver',
                  ),
                  const SizedBox(height: 60),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _roleCard(BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required String role,
  }) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LoginScreen(userRole: role),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.grey.shade200, width: 2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, color: primaryColor, size: 32),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  final String userRole;
  const LoginScreen({super.key, required this.userRole});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false;
  bool _obscurePassword = true;
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _triggerBiometric();
  }

  // Face ID / Biometric Simulation
  void _triggerBiometric() async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      // Simulation of native Face ID prompt
      _showBiometricPrompt();
    }
  }

  void _showBiometricPrompt() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            Icon(Icons.face_retouching_natural_rounded, size: 50, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            const Text('Face ID for Quickie', textAlign: TextAlign.center),
          ],
        ),
        content: const Text('Confirm your identity to login securely.', textAlign: TextAlign.center),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _handleLogin(isBiometric: true);
            },
            child: const Text('Authenticate', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _handleLogin({bool isBiometric = false}) async {
    if (!isBiometric && (_identifierController.text.isEmpty)) return;

    setState(() => _isLoading = true);
    HapticFeedback.mediumImpact();

    try {
      if (isBiometric || _identifierController.text == "123") {
        // BYPASS LOGIC: Agar "123" likha ho ya Biometric ho to Firebase call skip karein
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          setState(() => _isLoading = false);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OtpScreen(
                phoneNumber: _identifierController.text.isEmpty ? "Saved Device" : _identifierController.text,
                userRole: widget.userRole,
                verificationId: "biometric", // Bypass identifier
              ),
            ),
          );
        }
        return;
      }

      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: _identifierController.text,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await FirebaseAuth.instance.signInWithCredential(credential);
          _navigateToHome();
        },
        verificationFailed: (FirebaseAuthException e) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? "Verification Failed")));
        },
        codeSent: (String verificationId, int? resendToken) {
          setState(() => _isLoading = false);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OtpScreen(
                phoneNumber: _identifierController.text,
                userRole: widget.userRole,
                verificationId: verificationId,
              ),
            ),
          );
        },
        codeAutoRetrievalTimeout: (String verificationId) {},
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
      }
    }
  }

  void _navigateToHome() {
    if (widget.userRole == 'Customer') {
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const CustomerHomeScreen()), (route) => false);
    } else {
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const DriverDashboardScreen()), (route) => false);
    }
  }

  void _showForgotPasswordSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 32),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Reset Password', style: GoogleFonts.plusJakartaSans(fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('Enter your email or phone to receive an OTP code.', style: TextStyle(color: Colors.grey.shade600)),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(16)),
              child: const TextField(
                decoration: InputDecoration(hintText: 'Email or Phone', border: InputBorder.none),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _handleLogin(); // Triggers OTP Screen
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Send Reset Code', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: SizedBox(
          height: size.height,
          child: Stack(
            children: [
              // Header
              Container(
                height: size.height * 0.35,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [primaryColor.withValues(alpha: 0.1), Colors.white],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.topLeft,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Icon(
                        widget.userRole == 'Customer' ? Icons.delivery_dining_rounded : Icons.local_shipping_rounded,
                        size: 70,
                        color: primaryColor,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.userRole == 'Customer' ? 'Quickie' : 'Quickie Partner',
                        style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: primaryColor),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Login Form
              Positioned(
                top: size.height * 0.3,
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.userRole == 'Customer' ? 'Welcome Back' : 'Ready to Earn?',
                        style: GoogleFonts.plusJakartaSans(fontSize: 28, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 32),
                      
                      // Identifier Field
                      _buildField(
                        controller: _identifierController,
                        hint: 'Email or Phone Number',
                        icon: Icons.person_outline_rounded,
                      ),
                      const SizedBox(height: 16),
                      
                      // Password Field
                      _buildField(
                        controller: _passwordController,
                        hint: 'Password',
                        icon: Icons.lock_outline_rounded,
                        isPassword: true,
                        obscure: _obscurePassword,
                        onToggle: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                      
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _showForgotPasswordSheet,
                          child: Text('Forgot Password?', style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Login Buttons Row
                      Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: SizedBox(
                              height: 60,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : () => _handleLogin(),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                ),
                                child: _isLoading
                                    ? const CircularProgressIndicator(color: Colors.white)
                                    : const Text('Login', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            height: 60,
                            width: 60,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade200),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: IconButton(
                              icon: Icon(Icons.face_unlock_rounded, color: primaryColor, size: 30),
                              onPressed: _showBiometricPrompt,
                            ),
                          ),
                        ],
                      ),
                      
                      const Spacer(),
                      Center(
                        child: Text(
                          'By continuing, you agree to our Terms & Conditions',
                          style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    bool obscure = false,
    VoidCallback? onToggle,
  }) {
    return Container(
      decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(20)),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: const TextStyle(fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: Colors.grey.shade600),
          suffixIcon: isPassword 
            ? IconButton(icon: Icon(obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded), onPressed: onToggle)
            : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        ),
      ),
    );
  }
}

class OtpScreen extends StatefulWidget {
  final String phoneNumber;
  final String userRole;
  final String verificationId;
  const OtpScreen({super.key, required this.phoneNumber, required this.userRole, required this.verificationId});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  bool _isVerifying = false;
  int _timerSeconds = 30;
  late Timer _timer;
  final List<TextEditingController> _controllers = List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timerSeconds > 0) {
        setState(() => _timerSeconds--);
      } else {
        _timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _verifyOtp() async {
    if (_isVerifying) return;
    
    String smsCode = _controllers.map((e) => e.text).join();
    if (smsCode.length < 6) return;

    setState(() => _isVerifying = true);
    HapticFeedback.heavyImpact();

    try {
      // BYPASS LOGIC FOR TESTING (123456 ya Biometric par bypass hoga)
      if (smsCode == "123456" || widget.verificationId == "biometric") {
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          setState(() => _isVerifying = false);
          if (widget.userRole == 'Customer') {
            Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const CustomerHomeScreen()), (route) => false);
          } else {
            Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const DriverDashboardScreen()), (route) => false);
          }
        }
        return;
      }

      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: widget.verificationId,
        smsCode: smsCode,
      );

      UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      User? user = userCredential.user;

      if (user != null && mounted) {
        // Firestore mein user profile check/create karein
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'phoneNumber': user.phoneNumber,
          'role': widget.userRole,
          'lastLogin': FieldValue.serverTimestamp(),
          'createdAt': FieldValue.serverTimestamp(), // 'set' with merge:true will preserve this if it exists
        }, SetOptions(merge: true));

        setState(() => _isVerifying = false);
        
        if (mounted) {
          if (widget.userRole == 'Customer') {
            Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const CustomerHomeScreen()), (route) => false);
          } else {
            Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const DriverDashboardScreen()), (route) => false);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isVerifying = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
      }
    }
  }

  void _checkAutoSubmit() {
    String code = _controllers.map((e) => e.text).join();
    if (code.length == 6) {
      _verifyOtp();
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                'Verification',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'We have sent a code to ${widget.phoneNumber}',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
              ),
              const SizedBox(height: 48),
              
              // OTP Input Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (index) => _otpBox(index)),
              ),
              
              const SizedBox(height: 40),
              
              Center(
                child: Column(
                  children: [
                    if (_timerSeconds > 0)
                      Text(
                        'Resend code in 00:${_timerSeconds.toString().padLeft(2, '0')}',
                        style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w600),
                      )
                    else
                      TextButton(
                        onPressed: () {
                          setState(() => _timerSeconds = 30);
                          _startTimer();
                        },
                        child: Text(
                          'Resend Code',
                          style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                  ],
                ),
              ),
              
              const Spacer(),
              
              if (_isVerifying)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 40),
                    child: CircularProgressIndicator(),
                  ),
                ),
              
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: _verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text('Verify Account', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _otpBox(int index) {
    return Container(
      height: 65,
      width: 50,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: _focusNodes[index].hasFocus ? Theme.of(context).colorScheme.primary : Colors.grey.shade200,
          width: 2,
        ),
      ),
      child: Center(
        child: TextField(
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          autofocus: index == 0,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          autofillHints: const [AutofillHints.oneTimeCode],
          inputFormatters: [
            LengthLimitingTextInputFormatter(1),
            FilteringTextInputFormatter.digitsOnly,
          ],
          onChanged: (value) {
            if (value.isNotEmpty) {
              if (index < 5) {
                _focusNodes[index + 1].requestFocus();
              } else {
                _focusNodes[index].unfocus();
              }
            } else if (value.isEmpty && index > 0) {
              _focusNodes[index - 1].requestFocus();
            }
            _checkAutoSubmit();
          },
          decoration: const InputDecoration(border: InputBorder.none),
        ),
      ),
    );
  }
}

class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            backgroundColor: Colors.white,
            elevation: 0,
            leading: GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen())),
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: CircleAvatar(backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=11')),
              ),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Deliver to', style: TextStyle(color: Colors.grey, fontSize: 12)),
                Row(
                  children: [
                    Text('Home, Street 4', style: TextStyle(color: primaryColor, fontSize: 14, fontWeight: FontWeight.bold)),
                    Icon(Icons.keyboard_arrow_down_rounded, color: primaryColor, size: 18),
                  ],
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_none_rounded, color: Colors.black),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsScreen())),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Text('Where to?', style: GoogleFonts.plusJakartaSans(fontSize: 32, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 24),
                  // Search Bar
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(20)),
                    child: const TextField(
                      decoration: InputDecoration(
                        hintText: 'Search for location or items...',
                        icon: Icon(Icons.search_rounded),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 18),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Quick Actions Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      _categoryItem(context, 'Package', Icons.inventory_2_rounded, primaryColor, const ShipmentDetailsScreen()),
                      _categoryItem(context, 'Food', Icons.fastfood_rounded, Colors.orange, null),
                      _categoryItem(context, 'Grocery', Icons.shopping_basket_rounded, Colors.green, null),
                      _categoryItem(context, 'Mover', Icons.local_shipping_rounded, Colors.blue, null),
                      _categoryItem(context, 'Bike', Icons.pedal_bike_rounded, Colors.purple, null),
                      _categoryItem(context, 'More', Icons.grid_view_rounded, Colors.grey, null),
                    ],
                  ),
                  const SizedBox(height: 40),
                  // Promo Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [primaryColor, primaryColor.withValues(alpha: 0.8)]),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('50% OFF', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
                        const Text('On your first 3 deliveries', style: TextStyle(color: Colors.white, fontSize: 16)),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: primaryColor,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Order Now', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  Text('Recent Orders', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _recentOrderTile('Package to Cantt', 'Delivered • Rs. 150'),
                  _recentOrderTile('Grocery from Mart', 'Pending • Rs. 1,200'),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryItem(BuildContext context, String title, IconData icon, Color color, Widget? target) {
    return GestureDetector(
      onTap: () {
        if (target != null) Navigator.push(context, MaterialPageRoute(builder: (context) => target));
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(24)),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _recentOrderTile(String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          const Icon(Icons.history_rounded, color: Colors.grey),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          const Spacer(),
          const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
        ],
      ),
    );
  }
}

class ShipmentDetailsScreen extends StatefulWidget {
  const ShipmentDetailsScreen({super.key});

  @override
  State<ShipmentDetailsScreen> createState() => _ShipmentDetailsScreenState();
}

class _ShipmentDetailsScreenState extends State<ShipmentDetailsScreen> {
  double _weight = 2.0;
  String _selectedSize = 'Medium';
  String _selectedVehicle = 'Bike';

  final List<Map<String, dynamic>> _vehicles = [
    {'name': 'Bike', 'icon': Icons.pedal_bike_rounded, 'capacity': 'Max 20kg', 'basePrice': 50},
    {'name': 'Rickshaw', 'icon': Icons.electric_rickshaw_rounded, 'capacity': 'Max 150kg', 'basePrice': 150},
    {'name': 'Truck', 'icon': Icons.local_shipping_rounded, 'capacity': 'Max 1000kg', 'basePrice': 500},
  ];

  void _autoUpdateVehicle(double weight) {
    if (weight <= 20) {
      _selectedVehicle = 'Bike';
    } else if (weight <= 150) {
      _selectedVehicle = 'Rickshaw';
    } else {
      _selectedVehicle = 'Truck';
    }
  }

  double _calculatePrice() {
    final vehicle = _vehicles.firstWhere((v) => v['name'] == _selectedVehicle);
    return vehicle['basePrice'] + (_weight * 5.5);
  }

  @override
  Widget build(BuildContext context) {
    _autoUpdateVehicle(_weight);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen())),
          child: const Padding(
            padding: EdgeInsets.only(left: 16),
            child: CircleAvatar(
              radius: 18,
              backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=11'),
            ),
          ),
        ),
        title: _buildProgressBar(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Text(
              'Shipment Details',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Package Weight',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade800),
            ),
            const SizedBox(height: 20),
            Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 60 + (_weight / 10),
                width: 60 + (_weight / 10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  Icons.inventory_2_rounded,
                  size: 30 + (_weight / 15),
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                '${_weight.toStringAsFixed(1)} kg',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
              ),
            ),
            Slider(
              value: _weight,
              min: 0.5,
              max: 500.0,
              activeColor: Theme.of(context).colorScheme.primary,
              onChanged: (value) => setState(() => _weight = value),
            ),
            const SizedBox(height: 32),
            Text(
              'Package Size',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade800),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ['Small', 'Medium', 'Large'].map((size) {
                bool isSelected = _selectedSize == size;
                return GestureDetector(
                  onTap: () => setState(() => _selectedSize = size),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      size,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            Text(
              'Recommended Vehicle',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade800),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _vehicles.length,
                itemBuilder: (context, index) {
                  final v = _vehicles[index];
                  bool isSelected = _selectedVehicle == v['name'];
                  return Container(
                    width: 130,
                    margin: const EdgeInsets.only(right: 16),
                    decoration: BoxDecoration(
                      color: isSelected ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.05) : Colors.white,
                      border: Border.all(
                        color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey.shade200,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(v['icon'], size: 40, color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey),
                        const SizedBox(height: 8),
                        Text(v['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(v['capacity'], style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 120),
          ],
        ),
      ),
      bottomSheet: _buildStickyBottomBar(),
    );
  }

  Widget _buildProgressBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _stepDot(true),
        _stepLine(true),
        _stepDot(true),
        _stepLine(false),
        _stepDot(false),
      ],
    );
  }

  Widget _stepDot(bool active) => Container(
        height: 10,
        width: 10,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active ? Theme.of(context).colorScheme.primary : Colors.grey.shade300,
        ),
      );

  Widget _stepLine(bool active) => Container(
        height: 2,
        width: 30,
        color: active ? Theme.of(context).colorScheme.primary : Colors.grey.shade300,
      );

  Widget _buildStickyBottomBar() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5))],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Estimated Price', style: TextStyle(color: Colors.grey)),
                Text(
                  'Rs. ${_calculatePrice().toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                ),
              ],
            ),
            const SizedBox(width: 24),
            Expanded(
              child: SizedBox(
                height: 60,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const MapLocationScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text('Find Driver', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MapLocationScreen extends StatefulWidget {
  const MapLocationScreen({super.key});

  @override
  State<MapLocationScreen> createState() => _MapLocationScreenState();
}

class _MapLocationScreenState extends State<MapLocationScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  bool _isLocating = false;
  String _address = "Fetching your location...";

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _address = "Street 4, Satellite Town, Bahawalpur");
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _locateMe() {
    HapticFeedback.mediumImpact();
    setState(() => _isLocating = true);
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) setState(() => _isLocating = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            color: const Color(0xFFE5E2DA),
            child: Center(
              child: Image.network(
                'https://api.mapbox.com/styles/v1/mapbox/streets-v11/static/69.3451,30.3753,12/1000x1000?access_token=pk.eyJ1Ijoia2FtcmFuYWxpIiwiYSI6ImNreHhzeHh4eHh4eHh4eHh4eHh4eHh4In0.xxxxxxxxxxxxxx',
                fit: BoxFit.cover,
                height: double.infinity,
                width: double.infinity,
                errorBuilder: (context, error, stackTrace) => Container(color: const Color(0xFFE5E2DA)), // Fallback color agar link fail ho jaye
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.location_on_rounded, size: 48, color: Color(0xFFFF5722)),
                ScaleTransition(
                  scale: _pulseController,
                  child: FadeTransition(
                    opacity: ReverseAnimation(_pulseController),
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFFF5722).withValues(alpha: 0.3),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 48),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 5))
                      ],
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search delivery location...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(Icons.my_location_rounded, color: Theme.of(context).colorScheme.primary),
                          onPressed: _locateMe,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _quickChip(Icons.home_filled, 'Home'),
                      const SizedBox(width: 8),
                      _quickChip(Icons.work_rounded, 'Office'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 240,
            child: FloatingActionButton(
              onPressed: _locateMe,
              backgroundColor: Colors.white,
              elevation: 4,
              child: _isLocating
                  ? const CircularProgressIndicator(strokeWidth: 2)
                  : Icon(Icons.gps_fixed_rounded, color: Theme.of(context).colorScheme.primary),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.location_on_rounded, color: Theme.of(context).colorScheme.primary),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Drop-off Location', style: TextStyle(color: Colors.grey, fontSize: 12)),
                            Text(_address, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: () => _showDriverList(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: const Text('Confirm Location', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade700),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  void _showDriverList(BuildContext context) {
    HapticFeedback.heavyImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const DriverListSheet(),
    );
  }
}

class DriverListSheet extends StatefulWidget {
  const DriverListSheet({super.key});

  @override
  State<DriverListSheet> createState() => _DriverListSheetState();
}

class _DriverListSheetState extends State<DriverListSheet> with SingleTickerProviderStateMixin {
  bool _isSearching = true;
  int _selectedDriverIndex = -1;
  late AnimationController _radarController;

  final List<Map<String, dynamic>> _drivers = [
    {
      'name': 'Ahmad Hassan',
      'rating': '4.9',
      'trips': '1.2k',
      'eta': 4,
      'vehicle': 'Honda CD 70',
      'plate': 'LEC-4512',
      'price': 150,
      'oldPrice': 180,
      'image': 'https://i.pravatar.cc/150?img=3'
    },
    {
      'name': 'Muhammad Ali',
      'rating': '4.7',
      'trips': '850',
      'eta': 8,
      'vehicle': 'United 70',
      'plate': 'BWP-9901',
      'price': 140,
      'oldPrice': null,
      'image': 'https://i.pravatar.cc/150?img=11'
    },
    {
      'name': 'Zain Malik',
      'rating': '4.8',
      'trips': '2.1k',
      'eta': 12,
      'vehicle': 'Suzuki GS 150',
      'plate': 'RNK-2234',
      'price': 160,
      'oldPrice': 200,
      'image': 'https://i.pravatar.cc/150?img=12'
    },
  ];

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _isSearching = false);
        _radarController.stop();
      }
    });
  }

  @override
  void dispose() {
    _radarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 24),
          _isSearching ? _buildRadarUI() : _buildDriverListUI(),
        ],
      ),
    );
  }

  Widget _buildRadarUI() {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              ...List.generate(3, (index) {
                return AnimatedBuilder(
                  animation: _radarController,
                  builder: (context, child) {
                    double progress = (_radarController.value + (index / 3)) % 1.0;
                    return Container(
                      height: 200 * progress,
                      width: 200 * progress,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 1 - progress),
                          width: 2,
                        ),
                      ),
                    );
                  },
                );
              }),
              Icon(Icons.location_searching_rounded, size: 50, color: Theme.of(context).colorScheme.primary),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            'Finding Best Drivers Near You...',
            style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Scanning for reliable partners', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildDriverListUI() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Available Drivers', style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: _drivers.length,
              itemBuilder: (context, index) {
                final d = _drivers[index];
                bool isSelected = _selectedDriverIndex == index;
                Color etaColor = d['eta'] <= 5 ? Colors.green : (d['eta'] <= 10 ? Colors.orange : Colors.red);

                return GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    setState(() => _selectedDriverIndex = index);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.05) : Colors.white,
                      border: Border.all(
                        color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey.shade100,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(radius: 30, backgroundImage: NetworkImage(d['image'])),
                            Positioned(
                              right: 2,
                              bottom: 2,
                              child: Container(
                                height: 12,
                                width: 12,
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(d['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Row(
                                children: [
                                  const Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                                  Text(' ${d['rating']} (${d['trips']} trips)',
                                      style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('${d['vehicle']} • ${d['plate']}',
                                  style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Rs. ${d['price']}',
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                            ),
                            if (d['oldPrice'] != null)
                              Text(
                                'Rs. ${d['oldPrice']}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: etaColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${d['eta']} min',
                                style: TextStyle(color: etaColor, fontWeight: FontWeight.bold, fontSize: 11),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              onPressed: _selectedDriverIndex == -1
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TrackingScreen(
                            driver: _drivers[_selectedDriverIndex],
                          ),
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                disabledBackgroundColor: Colors.grey.shade300,
              ),
              child: Text(
                _selectedDriverIndex == -1 ? 'Select a Driver' : 'Request ${_drivers[_selectedDriverIndex]['name']}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TrackingScreen extends StatefulWidget {
  final Map<String, dynamic> driver;
  const TrackingScreen({super.key, required this.driver});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> with TickerProviderStateMixin {
  late AnimationController _driverMoveController;
  late AnimationController _pulseController;
  late Animation<Offset> _driverPosition;

  @override
  void initState() {
    super.initState();
    _driverMoveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..forward();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _driverPosition = Tween<Offset>(
      begin: const Offset(-0.8, -0.5),
      end: const Offset(0.0, -0.1),
    ).animate(CurvedAnimation(
      parent: _driverMoveController,
      curve: Curves.easeInOut,
    ));

    // Simulate completion after 10 seconds
    Future.delayed(const Duration(seconds: 10), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => OrderCompletionScreen(driver: widget.driver),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _driverMoveController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _openGoogleMaps() async {
    const lat = 30.3753;
    const lng = 69.3451;
    final url = Uri.parse("google.navigation:q=$lat,$lng&mode=d");
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      final webUrl = Uri.parse("https://www.google.com/maps/dir/?api=1&destination=$lat,$lng");
      await launchUrl(webUrl);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            color: const Color(0xFFE5E2DA),
            child: Image.network(
              'https://miro.medium.com/v2/resize:fit:1400/1*q6E-z_I_70l-RNo87mR8Lg.png',
              fit: BoxFit.cover,
              height: double.infinity,
              width: double.infinity,
            ),
          ),
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _driverMoveController,
              builder: (context, child) {
                return CustomPaint(
                  painter: PathPainter(progress: _driverMoveController.value),
                );
              },
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    ScaleTransition(
                      scale: _pulseController,
                      child: Container(
                        height: 60,
                        width: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blue.withValues(alpha: 0.2),
                        ),
                      ),
                    ),
                    const Icon(Icons.person_pin_circle_rounded, color: Colors.blue, size: 40),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          AnimatedBuilder(
            animation: _driverPosition,
            builder: (context, child) {
              return Align(
                alignment: Alignment(_driverPosition.value.dx, _driverPosition.value.dy),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
                  ),
                  child: Icon(Icons.delivery_dining_rounded, color: Theme.of(context).colorScheme.primary, size: 30),
                ),
              );
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                onPressed: () => Navigator.pop(context),
                style: IconButton.styleFrom(backgroundColor: Colors.white),
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 220,
            child: FloatingActionButton.extended(
              onPressed: _openGoogleMaps,
              backgroundColor: Colors.white,
              icon: const Icon(Icons.navigation_rounded, color: Colors.blue),
              label: const Text('Navigation', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      CircleAvatar(radius: 30, backgroundImage: NetworkImage(widget.driver['image'])),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.driver['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                            Text('${widget.driver['vehicle']} • ${widget.driver['plate']}', style: const TextStyle(color: Colors.grey)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                        child: const Text('2 mins', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ChatScreen(name: 'Sarah Ahmed'))),
                          icon: const Icon(Icons.chat_bubble_outline_rounded),
                          label: const Text('Message'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.call_rounded),
                          label: const Text('Call Driver'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OrderCompletionScreen extends StatefulWidget {
  final Map<String, dynamic> driver;
  const OrderCompletionScreen({super.key, required this.driver});

  @override
  State<OrderCompletionScreen> createState() => _OrderCompletionScreenState();
}

class _OrderCompletionScreenState extends State<OrderCompletionScreen> {
  int _selectedEmoji = 2; // Default to Happy
  final List<String> _emojis = ['😢', '😐', '😊', '😍', '🤩'];
  final List<String> _tags = ['On Time', 'Professional', 'Safe Ride', 'Helpful'];
  final Set<String> _selectedTags = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Success Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 80, 24, 40),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.check_circle_rounded, size: 80, color: Colors.green),
                  const SizedBox(height: 16),
                  Text(
                    'Order Delivered!',
                    style: GoogleFonts.plusJakartaSans(fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Your package has been safely received',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Payment Summary Card
                  Text('Payment Summary', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.grey.shade100),
                    ),
                    child: Column(
                      children: [
                        _receiptRow('Base Fare', 'Rs. 50'),
                        _receiptRow('Weight Charge (2kg)', 'Rs. 100'),
                        _receiptRow('Tax (GST)', 'Rs. 0'),
                        const Divider(height: 32),
                        _receiptRow('Total Paid', 'Rs. 150', isTotal: true),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Rating Section
                  Text('Rate your experience', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(_emojis.length, (index) {
                      bool isSelected = _selectedEmoji == index;
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          setState(() => _selectedEmoji = index);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1) : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                          child: Text(_emojis[index], style: TextStyle(fontSize: isSelected ? 40 : 30)),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 24),

                  // Quick Tags
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _tags.map((tag) {
                      bool isSelected = _selectedTags.contains(tag);
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            if (isSelected) {
                              _selectedTags.remove(tag);
                            } else {
                              _selectedTags.add(tag);
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.black : Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: isSelected ? Colors.black : Colors.grey.shade200),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 40),

                  // Final Actions
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.share_rounded),
                          label: const Text('Receipt'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          ),
                          child: const Text('Back to Home', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _receiptRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: isTotal ? Colors.black : Colors.grey.shade600, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(fontSize: isTotal ? 20 : 16, fontWeight: isTotal ? FontWeight.w900 : FontWeight.bold)),
        ],
      ),
    );
  }
}

class PathPainter extends CustomPainter {
  final double progress;
  PathPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(size.width * 0.1, size.height * 0.3);
    path.quadraticBezierTo(size.width * 0.3, size.height * 0.6, size.width * 0.5, size.height * 0.5);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Settings', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Glassmorphism Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange.shade400, Colors.orange.shade700],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(color: Colors.orange.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 10))
                ],
              ),
              child: Column(
                children: [
                  const Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=11'),
                      ),
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.verified_rounded, color: Colors.blue, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Kamran Ali',
                    style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('Elite Member', style: TextStyle(color: Colors.white, fontSize: 12)),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _statItem('150+', 'Deliveries'),
                      Container(width: 1, height: 30, color: Colors.white24),
                      _statItem('₹2,500', 'Saved'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Settings Grid Tiles
            const Text('Account & Preferences', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.1,
              children: [
                _settingTile(context, Icons.history_rounded, 'My Orders', 'Recent Activity', Colors.blue, const OrderHistoryScreen()),
                _settingTile(context, Icons.card_giftcard_rounded, 'Rewards', 'Promos & Points', Colors.purple, const PromosScreen()),
                _settingTile(context, Icons.account_balance_wallet_rounded, 'Wallet', '₹1,240', Colors.teal, null),
                _settingTile(context, Icons.location_on_rounded, 'Addresses', '3 Saved', Colors.green, null),
                _settingTile(context, Icons.fingerprint_rounded, 'Security', 'Biometric', Colors.orange, null),
                _settingTile(context, Icons.chat_bubble_rounded, 'AI Support', '24/7 Live', Colors.grey, null),
              ],
            ),

            const SizedBox(height: 32),

            // Logout Button
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                icon: const Icon(Icons.logout_rounded, color: Colors.red),
                label: const Text('Logout Account', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade50,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _settingTile(BuildContext context, IconData icon, String title, String subtitle, Color color, Widget? target) {
    return GestureDetector(
      onTap: () {
        if (target != null) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => target));
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(subtitle, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  final List<Map<String, dynamic>> _orders = const [
    {'id': '#QD-4512', 'date': '24 Oct, 2026', 'price': '150', 'vehicle': 'Bike', 'status': 'Delivered', 'icon': Icons.pedal_bike_rounded},
    {'id': '#QD-9901', 'date': '20 Oct, 2026', 'price': '450', 'vehicle': 'Rickshaw', 'status': 'Delivered', 'icon': Icons.electric_rickshaw_rounded},
    {'id': '#QD-2234', 'date': '15 Oct, 2026', 'price': '1200', 'vehicle': 'Truck', 'status': 'Cancelled', 'icon': Icons.local_shipping_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: () => Navigator.pop(context)),
        title: const Text('Order History', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: _orders.length,
        itemBuilder: (context, index) {
          final o = _orders[index];
          bool isDelivered = o['status'] == 'Delivered';
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                  child: Icon(o['icon'], color: Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(o['id'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(o['date'], style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Rs. ${o['price']}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    Text(
                      o['status'],
                      style: TextStyle(
                        color: isDelivered ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class PromosScreen extends StatelessWidget {
  const PromosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: () => Navigator.pop(context)),
        title: const Text('Rewards & Promos', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Reward Points Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(32),
              ),
              child: Column(
                children: [
                  const Text('Available Points', style: TextStyle(color: Colors.white70, fontSize: 14)),
                  const Text('2,450', style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 20),
                  const LinearProgressIndicator(
                    value: 0.7,
                    backgroundColor: Colors.white12,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
                    minHeight: 8,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  const SizedBox(height: 8),
                  const Text('550 more points for a free Rickshaw delivery', style: TextStyle(color: Colors.white60, fontSize: 11)),
                ],
              ),
            ),

            const SizedBox(height: 32),
            const Text('Available Vouchers', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            _voucherCard('QUICK50', '50% OFF on next 3 deliveries', 'Expires in 2 days'),
            _voucherCard('WELCOME20', 'Flat Rs. 200 discount for you', 'One time use'),
          ],
        ),
      ),
    );
  }

  Widget _voucherCard(String code, String desc, String expiry) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.orange.shade100, width: 2, style: BorderStyle.solid),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(code, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: 2, color: Colors.orange)),
              const Icon(Icons.copy_rounded, color: Colors.orange, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(desc, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          Text(expiry, style: TextStyle(color: Colors.orange.shade400, fontSize: 11)),
        ],
      ),
    );
  }
}

class DriverDashboardScreen extends StatefulWidget {
  const DriverDashboardScreen({super.key});

  @override
  State<DriverDashboardScreen> createState() => _DriverDashboardScreenState();
}

class _DriverDashboardScreenState extends State<DriverDashboardScreen> with SingleTickerProviderStateMixin {
  bool _isOnline = false;
  late AnimationController _radarController;

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _radarController.dispose();
    super.dispose();
  }

  void _showNewRideRequest() {
    if (!_isOnline) return;
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) => const NewRideOverlay(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = const Color(0xFF1A237E);

    return Scaffold(
      body: Stack(
        children: [
          // Map Background
          Container(
            color: const Color(0xFFE5E2DA),
            child: Image.network(
              'https://miro.medium.com/v2/resize:fit:1400/1*q6E-z_I_70l-RNo87mR8Lg.png',
              fit: BoxFit.cover,
              height: double.infinity,
              width: double.infinity,
            ),
          ),

          // Radar Overlay when Online
          if (_isOnline)
            Center(
              child: AnimatedBuilder(
                animation: _radarController,
                builder: (context, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: List.generate(3, (index) {
                      double progress = (_radarController.value + (index / 3)) % 1.0;
                      return Container(
                        height: 400 * progress,
                        width: 400 * progress,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.blue.withValues(alpha: 1 - progress),
                            width: 2,
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ),

          // Header with Toggle
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const DriverProfileScreen())),
                        child: const CircleAvatar(
                          radius: 25,
                          backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=12'),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.heavyImpact();
                          setState(() {
                            _isOnline = !_isOnline;
                            if (_isOnline) {
                              _radarController.repeat();
                              Future.delayed(const Duration(seconds: 4), _showNewRideRequest);
                            } else {
                              _radarController.stop();
                            }
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          decoration: BoxDecoration(
                            color: _isOnline ? Colors.green : Colors.red,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: (_isOnline ? Colors.green : Colors.red).withValues(alpha: 0.3),
                                blurRadius: 15,
                                spreadRadius: 2,
                              )
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _isOnline ? Icons.power_settings_new_rounded : Icons.power_off_rounded,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _isOnline ? 'ONLINE' : 'OFFLINE',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)]),
                        child: IconButton(
                          icon: Icon(Icons.notifications_active_rounded, color: primaryColor),
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsScreen())),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Quick Stats Widget
          Positioned(
            bottom: 30,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [const BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, 5))],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _statItem(context, 'Rs. 2,450', 'Earnings', Icons.account_balance_wallet_rounded, () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const EarningsScreen()));
                  }),
                  _statItem(context, '12', 'Rides', Icons.local_shipping_rounded, null),
                  _statItem(context, '4.9', 'Rating', Icons.star_rounded, null),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statItem(BuildContext context, String value, String label, IconData icon, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF1A237E), size: 24),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
        ],
      ),
    );
  }
}

class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Earnings', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF1A237E), Color(0xFF3949AB)]),
                borderRadius: BorderRadius.circular(32),
              ),
              child: Column(
                children: [
                  const Text('Total Balance', style: TextStyle(color: Colors.white70)),
                  const Text('Rs. 14,250', style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF1A237E),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    ),
                    child: const Text('Cash Out Now', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Recent Trips', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const TripHistoryScreen())),
                  child: const Text('View All'),
                ),
              ],
            ),
            _historyItem('Model Town to Cantt', 'Rs. 450', '24 Oct, 2:30 PM'),
            _historyItem('Satellite Town to Mall', 'Rs. 320', '24 Oct, 1:15 PM'),
            _historyItem('Gulberg to DHA', 'Rs. 890', '23 Oct, 9:00 PM'),
          ],
        ),
      ),
    );
  }

  Widget _historyItem(String trip, String amount, String date) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey.shade100)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(trip, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(date, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
            ],
          ),
          Text(amount, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.green)),
        ],
      ),
    );
  }
}

class NewRideOverlay extends StatefulWidget {
  const NewRideOverlay({super.key});

  @override
  State<NewRideOverlay> createState() => _NewRideOverlayState();
}

class _NewRideOverlayState extends State<NewRideOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _timerController;

  @override
  void initState() {
    super.initState();
    _timerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..forward().then((value) {
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  void dispose() {
    _timerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Progress Bar Timer
          AnimatedBuilder(
            animation: _timerController,
            builder: (context, child) {
              return LinearProgressIndicator(
                value: 1 - _timerController.value,
                backgroundColor: Colors.grey.shade100,
                valueColor: AlwaysStoppedAnimation<Color>(
                  _timerController.value > 0.7 ? Colors.red : Colors.orange,
                ),
                minHeight: 6,
                borderRadius: BorderRadius.circular(10),
              );
            },
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('New Delivery Request', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.orange.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                child: AnimatedBuilder(
                  animation: _timerController,
                  builder: (context, child) {
                    int secondsLeft = 15 - (_timerController.value * 15).toInt();
                    return Text('${secondsLeft}s', style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold));
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _rideInfo(Icons.location_on_rounded, 'Pickup', 'Satellite Town, Street 4'),
          const SizedBox(height: 12),
          _rideInfo(Icons.flag_rounded, 'Drop-off', 'Model Town, Block B'),
          const Divider(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Estimated Fare', style: TextStyle(color: Colors.grey)),
                  Text('Rs. 240', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                ],
              ),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Distance', style: TextStyle(color: Colors.grey)),
                  Text('4.2 km', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 18), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                  child: const Text('Decline'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const ActiveRideScreen()));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A237E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text('Accept Ride', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _rideInfo(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey, size: 20),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }
}

class ActiveRideScreen extends StatefulWidget {
  const ActiveRideScreen({super.key});

  @override
  State<ActiveRideScreen> createState() => _ActiveRideScreenState();
}

class _ActiveRideScreenState extends State<ActiveRideScreen> {
  String _buttonText = "Slide to Arrive";
  double _progress = 0.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            color: const Color(0xFFE5E2DA),
            child: Image.network(
              'https://miro.medium.com/v2/resize:fit:1400/1*q6E-z_I_70l-RNo87mR8Lg.png',
              fit: BoxFit.cover,
              height: double.infinity,
              width: double.infinity,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [const BoxShadow(color: Colors.black12, blurRadius: 5)]),
                    child: const Icon(Icons.chat_bubble_rounded, color: Color(0xFF1A237E)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), boxShadow: [const BoxShadow(color: Colors.black12, blurRadius: 5)]),
                    child: const Row(
                      children: [
                        Icon(Icons.navigation_rounded, color: Colors.blue, size: 20),
                        SizedBox(width: 8),
                        Text('8 mins to Pickup', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [const BoxShadow(color: Colors.black12, blurRadius: 5)]),
                    child: const Icon(Icons.call_rounded, color: Colors.green),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32))),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Row(
                    children: [
                      CircleAvatar(backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=5')),
                      SizedBox(width: 16),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Sarah Ahmed', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        Text('Picking up...', style: TextStyle(color: Colors.grey)),
                      ]),
                    ],
                  ),
                  const SizedBox(height: 32),
                  GestureDetector(
                    onHorizontalDragUpdate: (details) {
                      setState(() {
                        _progress += details.primaryDelta! / 300;
                        if (_progress < 0) _progress = 0;
                        if (_progress > 1) _progress = 1;
                      });
                    },
                    onHorizontalDragEnd: (details) {
                      if (_progress > 0.8) {
                        setState(() {
                          if (_buttonText == "Slide to Arrive") {
                            _buttonText = "Slide to Start Trip";
                            _progress = 0;
                          } else if (_buttonText == "Slide to Start Trip") {
                            _buttonText = "Slide to End Trip";
                            _progress = 0;
                          } else {
                            Navigator.pop(context);
                          }
                        });
                      } else {
                        setState(() => _progress = 0);
                      }
                    },
                    child: Container(
                      height: 65,
                      width: double.infinity,
                      decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(20)),
                      child: Stack(
                        children: [
                          Center(child: Text(_buttonText, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
                          FractionallySizedBox(
                            widthFactor: _progress,
                            child: Container(decoration: BoxDecoration(color: const Color(0xFF1A237E).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20))),
                          ),
                          Positioned(
                            left: _progress * (MediaQuery.of(context).size.width - 100),
                            child: Container(
                              height: 65,
                              width: 65,
                              decoration: BoxDecoration(color: const Color(0xFF1A237E), borderRadius: BorderRadius.circular(20)),
                              child: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DriverProfileScreen extends StatelessWidget {
  const DriverProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Performance'), backgroundColor: Colors.white, elevation: 0, foregroundColor: Colors.black),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const CircleAvatar(radius: 60, backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=12')),
            const SizedBox(height: 16),
            const Text('Ahmad Hassan', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Text('Gold Partner • ID: 45912', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 32),
            _performanceCard(context, 'Rating', '4.9/5.0', Icons.star_rounded, Colors.amber),
            const SizedBox(height: 16),
            _performanceCard(context, 'Acceptance', '98%', Icons.check_circle_rounded, Colors.green),
            const SizedBox(height: 16),
            _performanceCard(context, 'Cancellations', '2%', Icons.cancel_rounded, Colors.red),
            const SizedBox(height: 32),
            const Align(alignment: Alignment.centerLeft, child: Text('Documents Status', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
            const SizedBox(height: 16),
            _docItem('Driving License', 'Expires in 45 days', Colors.green),
            _docItem('Vehicle Registration', 'Verified', Colors.green),
            _docItem('Insurance Policy', 'Update Required', Colors.orange),
          ],
        ),
      ),
    );
  }

  Widget _performanceCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.grey.shade100)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle), child: Icon(icon, color: color)),
              const SizedBox(width: 16),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        ],
      ),
    );
  }

  Widget _docItem(String title, String status, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }
}

class ChatScreen extends StatelessWidget {
  final String name;
  const ChatScreen({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const CircleAvatar(radius: 18, backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=5')),
            const SizedBox(width: 12),
            Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _chatBubble("Hello, are you near the pickup?", false),
                _chatBubble("Yes, I will be there in 5 mins.", true),
                _chatBubble("Okay, I'm waiting outside.", false),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))]),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(30)),
                    child: const TextField(
                      decoration: InputDecoration(hintText: 'Type a message...', border: InputBorder.none),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                CircleAvatar(
                  backgroundColor: const Color(0xFF1A237E),
                  child: IconButton(icon: const Icon(Icons.send_rounded, color: Colors.white), onPressed: () {}),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chatBubble(String text, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFF1A237E) : Colors.grey.shade200,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isMe ? 20 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 20),
          ),
        ),
        child: Text(text, style: TextStyle(color: isMe ? Colors.white : Colors.black)),
      ),
    );
  }
}

class TripHistoryScreen extends StatelessWidget {
  const TripHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trip History'), backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: 10,
        itemBuilder: (context, index) => Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey.shade100)),
          child: Row(
            children: [
              const Icon(Icons.history_rounded, color: Colors.grey),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Completed Trip #4591', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('24 Oct 2026, 4:20 PM', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
              const Text('Rs. 540', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
            ],
          ),
        ),
      ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications'), backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _notifItem('New Bonus!', 'Complete 5 trips today and earn Rs. 500 extra.', Icons.card_giftcard_rounded, Colors.orange),
          _notifItem('Payment Received', 'Your payout of Rs. 4,500 has been processed.', Icons.account_balance_wallet_rounded, Colors.green),
          _notifItem('System Update', 'A new version of Quickie Partner is available.', Icons.system_update_rounded, Colors.blue),
        ],
      ),
    );
  }

  Widget _notifItem(String title, String desc, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey.shade100)),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle), child: Icon(icon, color: color)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(desc, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
