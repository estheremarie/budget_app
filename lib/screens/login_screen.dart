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
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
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
      // ✅ Partager le token avec TOUS les providers
      if (authProvider.token != null && authProvider.token!.isNotEmpty) {
        final token = authProvider.token!;
        
        // Partager le token avec tous les providers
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
          backgroundColor: AppColors.vertPrincipal,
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
          backgroundColor: AppColors.vertPrincipal,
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
              Icon(Icons.check_circle, color: Colors.green, size: 30),
              const SizedBox(width: 10),
              const Text('Mot de passe reinitialise !'),
            ],
          ),
          content: const Text(
            'Votre mot de passe a ete reinitialise avec succes.\n\n'
            'Vous pouvez maintenant vous connecter avec votre nouveau mot de passe.',
            style: TextStyle(fontSize: 14),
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
                backgroundColor: AppColors.vertPrincipal,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('OK'),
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
            colors: [
              const Color(0xFF0D1B2A),
              const Color(0xFF1B2E4A),
              const Color(0xFF1A2A3A),
              const Color(0xFF0F1E2F),
            ],
            stops: const [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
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
                      
                      // ✅ LOGO SRB - SIMPLE, SANS FORME RONDE, SANS OMBRE
                      Column(
                        children: [
                          // Logo simple
                          Container(
                            width: isSmallScreen ? 100 : 130,
                            height: isSmallScreen ? 100 : 130,
                            child: Image.asset(
                              'assets/images/SRB.jpg',
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.transparent,
                                  child: Icon(
                                    Icons.account_balance,
                                    size: isSmallScreen ? 60 : 80,
                                    color: const Color(0xFFD4AF37),
                                  ),
                                );
                              },
                            ),
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // Titre SRB
                          Text(
                            'SERVICE REGIONAL',
                            style: TextStyle(
                              fontSize: isSmallScreen ? 16 : 20,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFFD4AF37),
                              letterSpacing: 2.0,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            'DU BUDGET',
                            style: TextStyle(
                              fontSize: isSmallScreen ? 16 : 20,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFFD4AF37),
                              letterSpacing: 2.0,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 8),
                      
                      // Sous-titre
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD4AF37).withOpacity(0.10),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _isForgotPassword 
                              ? 'Mot de passe oublie' 
                              : "Systeme d'Execution Budgetaire",
                          style: TextStyle(
                            fontSize: isSmallScreen ? 11 : 13,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFF5D77B),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // CARTE DE CONNEXION
                      Container(
                        padding: EdgeInsets.all(isSmallScreen ? 20 : 28),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFD4AF37).withOpacity(0.1),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            // Message d'erreur
                            if (_errorMessage != null)
                              Container(
                                padding: const EdgeInsets.all(12),
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: AppColors.error.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColors.error.withOpacity(0.2),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.error_outline,
                                      color: AppColors.error,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _errorMessage!,
                                        style: TextStyle(
                                          color: AppColors.error,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            
                            // MODE CONNEXION
                            if (!_isForgotPassword) ...[
                              _buildTextField(
                                controller: _usernameController,
                                hintText: "Nom d'utilisateur",
                                icon: Icons.person_outline,
                                onSubmitted: (_) => _login(),
                              ),
                              const SizedBox(height: 12),
                              _buildTextField(
                                controller: _passwordController,
                                hintText: "Mot de passe",
                                icon: Icons.lock_outline,
                                obscureText: _obscurePassword,
                                onSubmitted: (_) => _login(),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                                    color: Colors.grey.shade500,
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                              ),
                            ],
                            
                            // MODE RECUPERATION
                            if (_isForgotPassword) ...[
                              if (!_codeSent) ...[
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  margin: const EdgeInsets.only(bottom: 14),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50.withOpacity(0.5),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: Colors.blue.shade200.withOpacity(0.3),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.info_outline, color: Colors.blue.shade700, size: 18),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Entrez votre email pour recevoir un code de recuperation a 6 chiffres',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.blue.shade700,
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
                                    color: Colors.green.shade50.withOpacity(0.5),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: Colors.green.shade200.withOpacity(0.3),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.check_circle, color: Colors.green.shade700, size: 18),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Un code a 6 chiffres a ete envoye a votre email',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.green.shade700,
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
                            
                            // OPTIONS
                            if (!_isForgotPassword) ...[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: Checkbox(
                                            value: _rememberMe,
                                            onChanged: (value) {
                                              setState(() {
                                                _rememberMe = value ?? false;
                                              });
                                            },
                                            activeColor: const Color(0xFFD4AF37),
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
                                                fontSize: 12,
                                                color: _rememberMe 
                                                    ? const Color(0xFFD4AF37) 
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
                                        fontSize: 12,
                                        color: const Color(0xFFD4AF37),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                            ],
                            
                            // BOUTON PRINCIPAL
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isLoading 
                                    ? null 
                                    : (_isForgotPassword 
                                        ? (_codeSent ? _verifyCodeAndResetPassword : _sendRecoveryCode)
                                        : _login),
                                style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  minimumSize: const Size(double.infinity, 48),
                                  backgroundColor: const Color(0xFFD4AF37),
                                  foregroundColor: const Color(0xFF0D1B2A),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  disabledBackgroundColor: const Color(0xFFD4AF37).withOpacity(0.5),
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 22,
                                        width: 22,
                                        child: CircularProgressIndicator(
                                          color: Color(0xFF0D1B2A),
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : Text(
                                        _isForgotPassword 
                                            ? (_codeSent ? "REINITIALISER" : "ENVOYER LE CODE")
                                            : "SE CONNECTER",
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF0D1B2A),
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                              ),
                            ),
                            
                            // BOUTON RETOUR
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
                                      color: const Color(0xFFD4AF37),
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Retour a la connexion',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: const Color(0xFFD4AF37),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            
                            const SizedBox(height: 16),
                            
                            // SEPARATEUR
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 1,
                                    color: Colors.grey.shade200,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Text(
                                    'OU',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade400,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Container(
                                    height: 1,
                                    color: Colors.grey.shade200,
                                  ),
                                ),
                              ],
                            ),
                            
                            const SizedBox(height: 16),
                            
                            // BOUTON GOOGLE
                            _buildGoogleButton(),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // PIED DE PAGE
                      Text(
                        '© 2026 SRB - Tous droits reserves',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withOpacity(0.3),
                          letterSpacing: 0.5,
                        ),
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
        fontSize: 14,
        color: Colors.black87,
      ),
      keyboardType: keyboardType,
      maxLength: maxLength,
      textAlign: textAlign,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          fontSize: 13,
          color: Colors.grey.shade400,
        ),
        prefixIcon: Icon(
          icon,
          color: const Color(0xFFD4AF37),
          size: 20,
        ),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: const Color(0xFFD4AF37),
            width: 2,
          ),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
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
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('🔄 Connexion Google'),
                backgroundColor: Color(0xFFD4AF37),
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
                  width: 24,
                  height: 24,
                  child: CustomPaint(
                    painter: GoogleIconPainter(),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Continuer avec Google',
                  style: TextStyle(
                    fontSize: 13,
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

// CustomPainter Google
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