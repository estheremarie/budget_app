// lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:ui';
import '../providers/auth_provider.dart';
import '../providers/compte_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/dashboard_provider.dart';
import '../utils/constants.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _rememberMe = false;
  String? _errorMessage;
  
  bool _isForgotPassword = false;
  bool _codeSent = false;
  String? _resetToken;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Veuillez remplir tous les champs';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final authProvider = context.read<AuthProvider>();
    final compteProvider = context.read<CompteProvider>();
    final transactionProvider = context.read<TransactionProvider>();
    final dashboardProvider = context.read<DashboardProvider>();
    
    final success = await authProvider.login(username, password);

    setState(() {
      _isLoading = false;
    });

    if (success && mounted) {
      if (authProvider.token != null && authProvider.token!.isNotEmpty) {
        final token = authProvider.token!;
        compteProvider.setToken(token);
        transactionProvider.setToken(token);
        dashboardProvider.setToken(token);
      }
      
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Bienvenue ${authProvider.user?.fullName ?? username} !'),
          backgroundColor: AppColors.orPrincipal,
          duration: const Duration(seconds: 2),
        ),
      );
    } else if (!success && mounted) {
      setState(() {
        _errorMessage = authProvider.errorMessage ?? 'Identifiants incorrects';
      });
    }
  }

  Future<void> _sendRecoveryCode() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      setState(() {
        _errorMessage = 'Veuillez entrer votre adresse email';
      });
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      setState(() {
        _errorMessage = 'Veuillez entrer une adresse email valide';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.sendRecoveryCode(email);
    
    setState(() {
      _isLoading = false;
    });

    if (success && mounted) {
      setState(() {
        _codeSent = true;
        _errorMessage = null;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Code de recuperation envoye ! Verifiez votre email.'),
          backgroundColor: AppColors.orPrincipal,
          duration: Duration(seconds: 3),
        ),
      );
    } else if (!success && mounted) {
      setState(() {
        _errorMessage = authProvider.errorMessage ?? 'Email non trouve dans notre systeme';
      });
    }
  }

  Future<void> _verifyCodeAndResetPassword() async {
    final code = _codeController.text.trim();
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (code.isEmpty || code.length < 6) {
      setState(() {
        _errorMessage = 'Veuillez entrer le code a 6 chiffres';
      });
      return;
    }

    if (newPassword.isEmpty || newPassword.length < 6) {
      setState(() {
        _errorMessage = 'Le mot de passe doit contenir au moins 6 caracteres';
      });
      return;
    }

    if (newPassword != confirmPassword) {
      setState(() {
        _errorMessage = 'Les mots de passe ne correspondent pas';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.resetPasswordWithCode(
      email: _emailController.text.trim(),
      code: code,
      newPassword: newPassword,
    );
    
    setState(() {
      _isLoading = false;
    });

    if (success && mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.success, size: 30),
              const SizedBox(width: 10),
              Text(
                'Mot de passe reinitialise !',
                style: TextStyle(color: AppColors.bluePrincipal, fontSize: 18),
              ),
            ],
          ),
          content: const Text(
            'Votre mot de passe a ete reinitialise avec succes.\n\n'
            'Vous pouvez maintenant vous connecter avec votre nouveau mot de passe.',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _isForgotPassword = false;
                  _codeSent = false;
                  _emailController.clear();
                  _codeController.clear();
                  _newPasswordController.clear();
                  _confirmPasswordController.clear();
                  _errorMessage = null;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orPrincipal,
                foregroundColor: AppColors.bluePrincipal,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('OK', style: TextStyle(fontSize: 15)),
            ),
          ],
        ),
      );
    } else if (!success && mounted) {
      setState(() {
        _errorMessage = authProvider.errorMessage ?? 'Code invalide ou expire';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenWidth < 400;

    return Scaffold(
      body: Container(
        width: screenWidth,
        height: screenHeight,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: const [
              Color(0xFF0F263D),
              Color(0xFF102A43),
              Color(0xFF1A3A5C),
              Color(0xFF0D1F35),
            ],
            stops: [0.0, 0.3, 0.6, 1.0],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -50,
              right: -50,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFD4AF37).withOpacity(0.08),
                      const Color(0xFFD4AF37).withOpacity(0.0),
                    ],
                    stops: const [0.0, 1.0],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 100,
              left: -80,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFD4AF37).withOpacity(0.06),
                      const Color(0xFFD4AF37).withOpacity(0.0),
                    ],
                    stops: const [0.0, 1.0],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 200,
              left: 20,
              child: Container(
                width: 80,
                height: 2,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFD4AF37).withOpacity(0.3),
                      const Color(0xFFD4AF37).withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 250,
              right: 30,
              child: Container(
                width: 60,
                height: 1.5,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFD4AF37).withOpacity(0.0),
                      const Color(0xFFD4AF37).withOpacity(0.3),
                    ],
                  ),
                ),
              ),
            ),
            
            SafeArea(
              top: false,
              bottom: false,
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isSmallScreen ? 16 : 24,
                    vertical: 20,
                  ),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),
                          
                          Column(
                            children: [
                              Container(
                                width: isSmallScreen ? 90 : 120,
                                height: isSmallScreen ? 90 : 120,
                                child: Image.asset(
                                  'assets/images/SRB.jpg',
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.orPrincipal.withOpacity(0.1),
                                      ),
                                      child: Icon(
                                        Icons.account_balance,
                                        size: isSmallScreen ? 50 : 70,
                                        color: AppColors.orPrincipal,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              
                              const SizedBox(height: 12),
                              
                              Text(
                                'SERVICE REGIONAL',
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 20 : 24,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.orPrincipal,
                                  letterSpacing: 3.0,
                                  shadows: [
                                    Shadow(
                                      color: AppColors.orPrincipal.withOpacity(0.3),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                              ),
                              Text(
                                'DU BUDGET',
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 20 : 24,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.orPrincipal,
                                  letterSpacing: 3.0,
                                  shadows: [
                                    Shadow(
                                      color: AppColors.orPrincipal.withOpacity(0.3),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                              ),
                              
                              const SizedBox(height: 6),
                              
                              Container(
                                width: isSmallScreen ? 80 : 120,
                                height: 2,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.transparent,
                                      AppColors.orPrincipal.withOpacity(0.6),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                              
                              const SizedBox(height: 6),
                              
                              Text(
                                _isForgotPassword 
                                    ? 'Mot de passe oublie' 
                                    : "Systeme d'Execution Budgetaire",
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 14 : 16,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white.withOpacity(0.7),
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 28),
                          
                          Container(
                            padding: EdgeInsets.all(isSmallScreen ? 20 : 28),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8F9FA),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.15),
                                  spreadRadius: 5,
                                  blurRadius: 30,
                                  offset: const Offset(0, 10),
                                ),
                                BoxShadow(
                                  color: AppColors.orPrincipal.withOpacity(0.05),
                                  spreadRadius: 10,
                                  blurRadius: 40,
                                  offset: const Offset(0, 15),
                                ),
                              ],
                              border: Border.all(
                                color: AppColors.orPrincipal.withOpacity(0.1),
                                width: 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                if (_errorMessage != null)
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    margin: const EdgeInsets.only(bottom: 16),
                                    decoration: BoxDecoration(
                                      color: AppColors.error.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.error.withOpacity(0.2),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.error_outline,
                                          color: AppColors.error,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _errorMessage!,
                                            style: TextStyle(
                                              color: AppColors.error,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                
                                if (!_isForgotPassword) ...[
                                  _buildTextField(
                                    controller: _usernameController,
                                    hintText: "Nom d'utilisateur",
                                    icon: Icons.person_outline,
                                    onSubmitted: (_) => _login(),
                                  ),
                                  const SizedBox(height: 14),
                                  _buildTextField(
                                    controller: _passwordController,
                                    hintText: "Mot de passe",
                                    icon: Icons.lock_outline,
                                    obscureText: _obscurePassword,
                                    onSubmitted: (_) => _login(),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscurePassword ? Icons.visibility_off : Icons.visibility,
                                        color: Colors.grey.shade400,
                                        size: 22,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      },
                                    ),
                                  ),
                                ],
                                
                                if (_isForgotPassword) ...[
                                  if (!_codeSent) ...[
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      margin: const EdgeInsets.only(bottom: 14),
                                      decoration: BoxDecoration(
                                        color: AppColors.orPrincipal.withOpacity(0.06),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: AppColors.orPrincipal.withOpacity(0.15),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(Icons.info_outline, color: AppColors.orPrincipal, size: 20),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              'Entrez votre email pour recevoir un code de recuperation a 6 chiffres',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: AppColors.bluePrincipal,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    _buildTextField(
                                      controller: _emailController,
                                      hintText: "Adresse email",
                                      icon: Icons.mail_outline,
                                      keyboardType: TextInputType.emailAddress,
                                      onSubmitted: (_) => _sendRecoveryCode(),
                                    ),
                                  ],
                                  
                                  if (_codeSent) ...[
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      margin: const EdgeInsets.only(bottom: 14),
                                      decoration: BoxDecoration(
                                        color: AppColors.success.withOpacity(0.08),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: AppColors.success.withOpacity(0.2),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(Icons.check_circle, color: AppColors.success, size: 20),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              'Un code a 6 chiffres a ete envoye a votre email',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: AppColors.success,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    _buildTextField(
                                      controller: _codeController,
                                      hintText: "Code a 6 chiffres",
                                      icon: Icons.security,
                                      keyboardType: TextInputType.number,
                                      maxLength: 6,
                                      textAlign: TextAlign.center,
                                      onSubmitted: (_) => _verifyCodeAndResetPassword(),
                                    ),
                                    const SizedBox(height: 12),
                                    _buildTextField(
                                      controller: _newPasswordController,
                                      hintText: "Nouveau mot de passe (min 6 caracteres)",
                                      icon: Icons.lock_outline,
                                      obscureText: true,
                                      onSubmitted: (_) => _verifyCodeAndResetPassword(),
                                    ),
                                    const SizedBox(height: 12),
                                    _buildTextField(
                                      controller: _confirmPasswordController,
                                      hintText: "Confirmer le mot de passe",
                                      icon: Icons.lock_outline,
                                      obscureText: true,
                                      onSubmitted: (_) => _verifyCodeAndResetPassword(),
                                    ),
                                  ],
                                ],
                                
                                const SizedBox(height: 18),
                                
                                if (!_isForgotPassword) ...[
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: Checkbox(
                                                value: _rememberMe,
                                                onChanged: (value) {
                                                  setState(() {
                                                    _rememberMe = value ?? false;
                                                  });
                                                },
                                                activeColor: AppColors.orPrincipal,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Flexible(
                                              child: GestureDetector(
                                                onTap: () {
                                                  setState(() {
                                                    _rememberMe = !_rememberMe;
                                                  });
                                                },
                                                child: Text(
                                                  'Se souvenir de moi',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    color: _rememberMe 
                                                        ? AppColors.orPrincipal 
                                                        : Colors.grey.shade600,
                                                    fontWeight: _rememberMe 
                                                        ? FontWeight.w600 
                                                        : FontWeight.normal,
                                                  ),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          setState(() {
                                            _isForgotPassword = true;
                                            _codeSent = false;
                                            _errorMessage = null;
                                            _emailController.clear();
                                            _codeController.clear();
                                            _newPasswordController.clear();
                                            _confirmPasswordController.clear();
                                          });
                                        },
                                        style: TextButton.styleFrom(
                                          padding: EdgeInsets.zero,
                                          minimumSize: const Size(50, 30),
                                        ),
                                        child: Text(
                                          'Mot de passe oublie ?',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: AppColors.orPrincipal,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 18),
                                ],
                                
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: _isLoading 
                                        ? null 
                                        : (_isForgotPassword 
                                            ? (_codeSent ? _verifyCodeAndResetPassword : _sendRecoveryCode)
                                            : _login),
                                    style: ElevatedButton.styleFrom(
                                      elevation: 4,
                                      minimumSize: const Size(double.infinity, 50),
                                      backgroundColor: AppColors.orPrincipal,
                                      foregroundColor: AppColors.bluePrincipal,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      disabledBackgroundColor: AppColors.orPrincipal.withOpacity(0.5),
                                      shadowColor: AppColors.orPrincipal.withOpacity(0.3),
                                    ),
                                    child: _isLoading
                                        ? const SizedBox(
                                            height: 22,
                                            width: 22,
                                            child: CircularProgressIndicator(
                                              color: AppColors.bluePrincipal,
                                              strokeWidth: 2.5,
                                            ),
                                          )
                                        : Text(
                                            _isForgotPassword 
                                                ? (_codeSent ? "REINITIALISER" : "ENVOYER LE CODE")
                                                : "SE CONNECTER",
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.bluePrincipal,
                                              letterSpacing: 1.5,
                                            ),
                                          ),
                                  ),
                                ),
                                
                                if (_isForgotPassword) ...[
                                  const SizedBox(height: 8),
                                  TextButton(
                                    onPressed: () {
                                      setState(() {
                                        _isForgotPassword = false;
                                        _codeSent = false;
                                        _errorMessage = null;
                                        _emailController.clear();
                                        _codeController.clear();
                                        _newPasswordController.clear();
                                        _confirmPasswordController.clear();
                                      });
                                    },
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.arrow_back,
                                          color: AppColors.orPrincipal,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Retour a la connexion',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: AppColors.orPrincipal,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                
                                const SizedBox(height: 16),
                                
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        height: 1,
                                        color: Colors.grey.shade300,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      child: Text(
                                        'OU',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey.shade400,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Container(
                                        height: 1,
                                        color: Colors.grey.shade300,
                                      ),
                                    ),
                                  ],
                                ),
                                
                                const SizedBox(height: 16),
                                
                                _buildGoogleButton(),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 24),
                          
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.security,
                                size: 14,
                                color: Colors.white.withOpacity(0.3),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '© 2026 SRB - Tous droits reserves',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white.withOpacity(0.3),
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    int? maxLength,
    TextAlign textAlign = TextAlign.start,
    Function(String)? onSubmitted,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      style: const TextStyle(
        fontSize: 16,
        color: AppColors.bluePrincipal,
      ),
      keyboardType: keyboardType,
      maxLength: maxLength,
      textAlign: textAlign,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          fontSize: 15,
          color: Colors.grey.shade400,
        ),
        prefixIcon: Icon(
          icon,
          color: AppColors.orPrincipal,
          size: 22,
        ),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.orPrincipal,
            width: 2,
          ),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        counterText: '',
      ),
    );
  }

  Widget _buildGoogleButton() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('🔄 Connexion Google'),
                backgroundColor: AppColors.orPrincipal,
              ),
            );
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 26,
                  height: 26,
                  child: CustomPaint(
                    painter: GoogleIconPainter(),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Continuer avec Google',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GoogleIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(
      Rect.fromLTWH(0, 0, size.width, size.height),
      -0.35,
      0.7,
      true,
      paint,
    );

    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(
      Rect.fromLTWH(0, 0, size.width, size.height),
      0.35,
      0.7,
      true,
      paint,
    );

    paint.color = const Color(0xFF34A853);
    canvas.drawArc(
      Rect.fromLTWH(0, 0, size.width, size.height),
      1.2,
      0.7,
      true,
      paint,
    );

    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(
      Rect.fromLTWH(0, 0, size.width, size.height),
      1.95,
      0.7,
      true,
      paint,
    );

    paint.color = Colors.white;
    canvas.drawCircle(
      Offset(size.width * 0.4, size.height * 0.5),
      size.width * 0.25,
      paint,
    );

    paint.color = Colors.white;
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.45,
        size.height * 0.2,
        size.width * 0.08,
        size.height * 0.6,
      ),
      paint,
    );

    paint.color = Colors.white;
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.15,
        size.height * 0.45,
        size.width * 0.55,
        size.height * 0.1,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}