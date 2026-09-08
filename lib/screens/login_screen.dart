// lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/compte_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/dashboard_provider.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  // ✅ COULEURS
  static const Color primaryColor = Color(0xFF12324A);
  static const Color goldColor = Color(0xFFD4A843);
  static const Color turquoise = Color(0xFF12877D);
  static const Color whiteColor = Color(0xFFFFFFFF);
  static const Color lightBg = Color(0xFFF7F9FC);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF12324A);
  static const Color lightSubtext = Color(0xFF6B7280);
  static const Color lightBorder = Color(0xFFDDE5EC);
  static const Color lightPlaceholder = Color(0xFF9CA3AF);
  static const Color lightIconBg = Color(0xFFF1F5F9);
  static const Color lightButton = Color(0xFF1976D2);
  
  static const Color darkBg = Color(0xFF0D1F2D);
  static const Color darkCard = Color(0xFF12324A);
  static const Color darkText = Color(0xFFFFFFFF);
  static const Color darkSubtext = Color(0xFFB8C5D0);
  static const Color darkBorder = Color(0xFF31556B);
  static const Color darkPlaceholder = Color(0xFF94A3B8);
  static const Color darkIconBg = Color(0xFF1E3A50);
  static const Color darkButton = Color(0xFF1976D2);
  static const Color darkField = Color(0xFF173A50);
  static const Color darkIcon = Color(0xFFFFFFFF);
  
  static const Color successColor = Color(0xFF0F766E);
  static const Color dangerColor = Color(0xFFEF4444);

  final TextEditingController _nomController = TextEditingController();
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
  
  // ✅ Mode sombre/clair
  bool _isDarkMode = false;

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
    _nomController.dispose();
    _passwordController.dispose();
    _emailController.dispose();
    _codeController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final nom = _nomController.text.trim();
    final password = _passwordController.text.trim();

    if (nom.isEmpty || password.isEmpty) {
      setState(() => _errorMessage = 'Veuillez remplir tous les champs');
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
    
    final loginSuccess = await authProvider.login(nom, password);

    setState(() => _isLoading = false);

    if (loginSuccess && mounted) {
      if (authProvider.token != null && authProvider.token!.isNotEmpty) {
        final token = authProvider.token!;
        
        compteProvider.setToken(token);
        transactionProvider.setToken(token);
        dashboardProvider.setToken(token);
      }
      
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
      
      final user = authProvider.user;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Bienvenue ${user?.fullName ?? nom} !'),
          backgroundColor: successColor,
          duration: const Duration(seconds: 2),
        ),
      );
    } else if (!loginSuccess && mounted) {
      setState(() => _errorMessage = authProvider.errorMessage ?? 'Identifiants incorrects');
    }
  }

  Future<void> _sendRecoveryCode() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      setState(() => _errorMessage = 'Veuillez entrer votre adresse email');
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      setState(() => _errorMessage = 'Veuillez entrer une adresse email valide');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final authProvider = context.read<AuthProvider>();
    final sendSuccess = await authProvider.sendRecoveryCode(email);
    
    setState(() => _isLoading = false);

    if (sendSuccess && mounted) {
      setState(() {
        _codeSent = true;
        _errorMessage = null;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('✅ Code de récupération envoyé ! Vérifiez votre email.'),
          backgroundColor: successColor,
          duration: const Duration(seconds: 3),
        ),
      );
    } else if (!sendSuccess && mounted) {
      setState(() => _errorMessage = authProvider.errorMessage ?? 'Email non trouvé dans notre système');
    }
  }

  Future<void> _verifyCodeAndResetPassword() async {
    final code = _codeController.text.trim();
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (code.isEmpty || code.length < 6) {
      setState(() => _errorMessage = 'Veuillez entrer le code à 6 chiffres');
      return;
    }

    if (newPassword.isEmpty || newPassword.length < 6) {
      setState(() => _errorMessage = 'Le mot de passe doit contenir au moins 6 caractères');
      return;
    }

    if (newPassword != confirmPassword) {
      setState(() => _errorMessage = 'Les mots de passe ne correspondent pas');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final authProvider = context.read<AuthProvider>();
    final resetSuccess = await authProvider.resetPasswordWithCode(
      email: _emailController.text.trim(),
      code: code,
      newPassword: newPassword,
    );
    
    setState(() => _isLoading = false);

    if (resetSuccess && mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(Icons.check_circle, color: successColor, size: 30),
              const SizedBox(width: 10),
              Text(
                'Mot de passe réinitialisé !',
                style: TextStyle(color: primaryColor, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: const Text(
            'Votre mot de passe a été réinitialisé avec succès.\n\n'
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
                backgroundColor: primaryColor,
                foregroundColor: whiteColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
              ),
              child: const Text('OK', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    } else if (!resetSuccess && mounted) {
      setState(() => _errorMessage = authProvider.errorMessage ?? 'Code invalide ou expiré');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;
    final isWeb = screenWidth > 800;

    // ✅ Couleurs selon le mode
    final bgColor = _isDarkMode ? darkBg : lightBg;
    final cardColor = _isDarkMode ? darkCard : lightCard;
    final textColor = _isDarkMode ? darkText : lightText;
    final subtextColor = _isDarkMode ? darkSubtext : lightSubtext;
    final borderColorMode = _isDarkMode ? darkBorder : lightBorder;
    final placeholderColor = _isDarkMode ? darkPlaceholder : lightPlaceholder;
    final fieldBgColor = _isDarkMode ? darkField : whiteColor;
    final buttonColor = _isDarkMode ? darkButton : lightButton;
    final iconBgColor = _isDarkMode ? darkIconBg : lightIconBg;
    final iconColor = _isDarkMode ? darkIcon : lightText;
    final shadowColor = _isDarkMode ? Colors.black.withOpacity(0.3) : Colors.black.withOpacity(0.08);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isWeb ? 40 : 20,
              vertical: 24,
            ),
            child: Container(
              constraints: BoxConstraints(
                maxWidth: isWeb ? 440 : 400,
              ),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // ✅ Header avec logo et bouton mode
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Logo SRB (sans background)
                          Container(
                            width: isSmallScreen ? 70 : 85,
                            height: isSmallScreen ? 70 : 85,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _isDarkMode ? darkText.withOpacity(0.3) : lightText.withOpacity(0.15),
                                width: 1.5,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                'assets/images/SRB.jpg',
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return Center(
                                    child: Text(
                                      'SRB',
                                      style: TextStyle(
                                        fontSize: isSmallScreen ? 24 : 30,
                                        fontWeight: FontWeight.bold,
                                        color: _isDarkMode ? darkText : lightText,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          // ✅ Bouton mode clair/sombre - Cercle unique
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _isDarkMode = !_isDarkMode;
                              });
                            },
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: iconBgColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _isDarkMode 
                                      ? darkBorder.withOpacity(0.3) 
                                      : lightBorder.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                _isDarkMode ? Icons.light_mode : Icons.dark_mode,
                                color: _isDarkMode ? darkText : lightText,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // ✅ Titre
                      Text(
                        _isForgotPassword ? 'Mot de passe oublié' : 'Bienvenue !',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 24 : 30,
                          fontWeight: FontWeight.bold,
                          color: _isDarkMode ? darkText : lightText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _isForgotPassword 
                            ? 'Entrez votre email pour réinitialiser' 
                            : 'Connectez-vous à votre compte',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 14 : 16,
                          color: subtextColor,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // ✅ Formulaire
                      Container(
                        padding: EdgeInsets.all(isSmallScreen ? 20 : 28),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: shadowColor,
                              blurRadius: 30,
                              spreadRadius: 5,
                              offset: const Offset(0, 10),
                            ),
                          ],
                          border: Border.all(
                            color: _isDarkMode ? darkBorder.withOpacity(0.2) : lightBorder.withOpacity(0.2),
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
                                  color: dangerColor.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: dangerColor.withOpacity(0.2),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.error_outline, color: dangerColor, size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _errorMessage!,
                                        style: TextStyle(
                                          color: dangerColor,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            
                            if (!_isForgotPassword) ...[
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Nom d\'utilisateur',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: _isDarkMode ? darkText : lightText,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  _buildTextField(
                                    controller: _nomController,
                                    hintText: 'Entrez votre nom d\'utilisateur',
                                    icon: Icons.person_outline,
                                    onSubmitted: (_) => _login(),
                                    bgColor: fieldBgColor,
                                    textColor: _isDarkMode ? darkText : Colors.black,
                                    borderColor: borderColorMode,
                                    placeholderColor: placeholderColor,
                                    iconColor: turquoise,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Mot de passe',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: _isDarkMode ? darkText : lightText,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  _buildTextField(
                                    controller: _passwordController,
                                    hintText: 'Entrez votre mot de passe',
                                    icon: Icons.lock_outline,
                                    obscureText: _obscurePassword,
                                    onSubmitted: (_) => _login(),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscurePassword ? Icons.visibility_off : Icons.visibility,
                                        color: turquoise,
                                        size: 20,
                                      ),
                                      onPressed: () {
                                        setState(() => _obscurePassword = !_obscurePassword);
                                      },
                                    ),
                                    bgColor: fieldBgColor,
                                    textColor: _isDarkMode ? darkText : Colors.black,
                                    borderColor: borderColorMode,
                                    placeholderColor: placeholderColor,
                                    iconColor: turquoise,
                                  ),
                                ],
                              ),
                            ],
                            
                            if (_isForgotPassword) ...[
                              if (!_codeSent) ...[
                                _buildTextField(
                                  controller: _emailController,
                                  hintText: "Adresse email",
                                  icon: Icons.mail_outline,
                                  keyboardType: TextInputType.emailAddress,
                                  onSubmitted: (_) => _sendRecoveryCode(),
                                  bgColor: fieldBgColor,
                                  textColor: _isDarkMode ? darkText : Colors.black,
                                  borderColor: borderColorMode,
                                  placeholderColor: placeholderColor,
                                  iconColor: turquoise,
                                ),
                              ],
                              if (_codeSent) ...[
                                _buildTextField(
                                  controller: _codeController,
                                  hintText: "Code à 6 chiffres",
                                  icon: Icons.security,
                                  keyboardType: TextInputType.number,
                                  maxLength: 6,
                                  textAlign: TextAlign.center,
                                  onSubmitted: (_) => _verifyCodeAndResetPassword(),
                                  bgColor: fieldBgColor,
                                  textColor: _isDarkMode ? darkText : Colors.black,
                                  borderColor: borderColorMode,
                                  placeholderColor: placeholderColor,
                                  iconColor: turquoise,
                                ),
                                const SizedBox(height: 14),
                                _buildTextField(
                                  controller: _newPasswordController,
                                  hintText: "Nouveau mot de passe",
                                  icon: Icons.lock_outline,
                                  obscureText: true,
                                  onSubmitted: (_) => _verifyCodeAndResetPassword(),
                                  bgColor: fieldBgColor,
                                  textColor: _isDarkMode ? darkText : Colors.black,
                                  borderColor: borderColorMode,
                                  placeholderColor: placeholderColor,
                                  iconColor: turquoise,
                                ),
                                const SizedBox(height: 14),
                                _buildTextField(
                                  controller: _confirmPasswordController,
                                  hintText: "Confirmer le mot de passe",
                                  icon: Icons.lock_outline,
                                  obscureText: true,
                                  onSubmitted: (_) => _verifyCodeAndResetPassword(),
                                  bgColor: fieldBgColor,
                                  textColor: _isDarkMode ? darkText : Colors.black,
                                  borderColor: borderColorMode,
                                  placeholderColor: placeholderColor,
                                  iconColor: turquoise,
                                ),
                              ],
                            ],
                            
                            const SizedBox(height: 20),
                            
                            if (!_isForgotPassword) ...[
                              // ✅ "Se souvenir de moi" en haut
                              Row(
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: Checkbox(
                                      value: _rememberMe,
                                      onChanged: (value) {
                                        setState(() => _rememberMe = value ?? false);
                                      },
                                      activeColor: turquoise,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() => _rememberMe = !_rememberMe);
                                    },
                                    child: Text(
                                      'Se souvenir de moi',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: _rememberMe ? turquoise : subtextColor,
                                        fontWeight: _rememberMe ? FontWeight.w600 : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              // ✅ "Mot de passe oublié ?" en dessous
                              Row(
                                children: [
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
                                      'Mot de passe oublié ?',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: turquoise,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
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
                                  minimumSize: const Size(double.infinity, 48),
                                  backgroundColor: buttonColor,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  disabledBackgroundColor: buttonColor.withOpacity(0.5),
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : Text(
                                        _isForgotPassword 
                                            ? (_codeSent ? "RÉINITIALISER" : "ENVOYER LE CODE")
                                            : "SE CONNECTER",
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                              ),
                            ),
                            
                            if (_isForgotPassword) ...[
                              const SizedBox(height: 10),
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
                                    Icon(Icons.arrow_back, color: turquoise, size: 16),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Retour à la connexion',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: turquoise,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // ✅ Footer
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Column(
                          children: [
                            Container(
                              height: 2,
                              width: 40,
                              decoration: BoxDecoration(
                                color: turquoise,
                                borderRadius: BorderRadius.circular(1),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '© 2026 SRB',
                              style: TextStyle(
                                fontSize: 13,
                                color: subtextColor.withOpacity(0.6),
                                letterSpacing: 1,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Tous droits réservés',
                              style: TextStyle(
                                fontSize: 11,
                                color: subtextColor.withOpacity(0.4),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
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
    Color? bgColor,
    Color? textColor,
    Color? borderColor,
    Color? placeholderColor,
    Color? iconColor,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      style: TextStyle(
        fontSize: 15,
        color: textColor ?? Colors.black,
      ),
      keyboardType: keyboardType,
      maxLength: maxLength,
      textAlign: textAlign,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          fontSize: 14,
          color: placeholderColor ?? Colors.grey.shade500,
        ),
        prefixIcon: Icon(icon, color: iconColor ?? turquoise, size: 20),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor ?? Colors.grey.shade300, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor ?? Colors.grey.shade300, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: turquoise, width: 2),
        ),
        filled: true,
        fillColor: bgColor ?? whiteColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        counterText: '',
      ),
    );
  }
}