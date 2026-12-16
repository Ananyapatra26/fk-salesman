import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fk_salesman/core/constants/app_colors.dart';
import 'package:fk_salesman/core/constants/app_text_styles.dart';
import 'package:fk_salesman/features/auth/presentation/providers/auth_provider.dart';
import 'package:fk_salesman/core/utils/session_manager.dart';
import 'package:fk_salesman/core/widgets/app_alert.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  bool _hasSearched = false;
  bool _isSubmitting = false;
  String? _searchError;
  String? _phoneErrorText;

  String _responseTitle = '';
  String _responseSubtitle = '';
  String _responseExtra = '';
  String _selectedClient = 'laxmipratima';

  @override
  void initState() {
    super.initState();
    final currentClient = SessionManager.getClient();
    if (['laxmipratima', 'shaktiksk', 'devtest'].contains(currentClient)) {
      _selectedClient = currentClient;
    } else {
      _selectedClient = 'laxmipratima';
      SessionManager.setClient('laxmipratima');
    }

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    _controller.forward();
  }

  void _handleSearch([String? overrideQuery]) {
    final query = (overrideQuery ?? _searchController.text).trim();
    if (query.isEmpty) {
      setState(() {
        _searchError = 'Please enter a name, mobile number or text';
      });
      return;
    }

    setState(() {
      _searchError = null;
      final qLower = query.toLowerCase();

      if (qLower.contains('laxmi') || qLower.contains('pratima') || query == '9876543210') {
        _responseTitle = 'Laxmi Pratima Fuel Station';
        _responseSubtitle = '+91 98765 43210';
        _responseExtra = 'Station ID: #LP-101 • Verified Station';
        _selectedClient = 'laxmipratima';
        SessionManager.setClient('laxmipratima');
        if (_phoneController.text.isEmpty) {
          _phoneController.text = '9876543210';
        }
      } else if (qLower.contains('shakti') || qLower.contains('ksk') || query == '9123456789') {
        _responseTitle = 'Shakti KSK Fuel Station';
        _responseSubtitle = '+91 91234 56789';
        _responseExtra = 'Station ID: #SK-204 • Verified Station';
        _selectedClient = 'shaktiksk';
        SessionManager.setClient('shaktiksk');
        if (_phoneController.text.isEmpty) {
          _phoneController.text = '9123456789';
        }
      } else if (qLower.contains('dev') || qLower.contains('test') || query == '9988776655') {
        _responseTitle = 'DevTest Station';
        _responseSubtitle = '+91 99887 76655';
        _responseExtra = 'Station ID: #DT-001 • Sandbox Outlet';
        _selectedClient = 'devtest';
        SessionManager.setClient('devtest');
        if (_phoneController.text.isEmpty) {
          _phoneController.text = '9988776655';
        }
      } else {
        final digitsOnly = query.replaceAll(RegExp(r'\D'), '');
        if (digitsOnly.length == 10) {
          _responseTitle = 'Outlet Account ($query)';
          _responseSubtitle = '+91 $digitsOnly';
          _responseExtra = 'Station Code: #STN-${digitsOnly.substring(digitsOnly.length - 4)} • Verified Account';
          _selectedClient = 'laxmipratima';
          _phoneController.text = digitsOnly;
        } else {
          _responseTitle = query;
          _responseSubtitle = 'Ref: #REF-${(query.hashCode.abs() % 9000 + 1000)}';
          _responseExtra = 'Outlet Station • Verified Account';
          _selectedClient = 'laxmipratima';
        }
      }

      _hasSearched = true;
    });
  }

  void _onChangeClicked() {
    setState(() {
      _hasSearched = false;
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      _searchFocusNode.requestFocus();
    });
  }

  Future<void> _validateAndNavigate() async {
    if (_phoneController.text.length != 10) {
      setState(() {
        _phoneErrorText = 'Please enter a valid 10-digit number';
      });
      return;
    }

    setState(() {
      _phoneErrorText = null;
      _isSubmitting = true;
    });

    // Pure UI simulation: no backend API call
    await Future.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    try {
      final authProvider = context.read<AuthProvider>();
      authProvider.setPhoneNumber(_phoneController.text);
    } catch (_) {}

    await AppAlert.showSuccess(
      context,
      message: 'OTP sent successfully!',
    );

    if (mounted) {
      context.push('/otp', extra: _phoneController.text);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    _phoneController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // Background subtle design elements
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withOpacity(0.03),
              ),
            ),
          ),

          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 36),

                      // Branding Header
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.08),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Image.asset(
                                  'assets/images/logoo.png',
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'FK SALESMAN',
                              style: TextStyle(
                                letterSpacing: 6,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: 30,
                              height: 2,
                              color: AppColors.primary.withOpacity(0.3),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 36),

                      // Login Content Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                          border: Border.all(color: AppColors.primary.withOpacity(0.08), width: 1.5),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Column(
                                children: [
                                  Text(
                                    'Welcome Back',
                                    style: AppTextStyles.h1.copyWith(color: AppColors.textDark, fontSize: 26),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _hasSearched
                                        ? 'Verify details and enter mobile number'
                                        : 'Search station or account to get started',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: Colors.black45,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),

                            // 1. Search Box OR Response Display Container
                            if (!_hasSearched) ...[
                              // Search Input Box Section
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.search_rounded, color: AppColors.primary, size: 16),
                                      const SizedBox(width: 8),
                                      Text(
                                        'SEARCH STATION / ACCOUNT',
                                        style: AppTextStyles.labelBold.copyWith(
                                          color: AppColors.primary,
                                          letterSpacing: 1.2,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8F9FB),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: _searchError != null
                                            ? Colors.redAccent
                                            : Colors.black.withOpacity(0.06),
                                      ),
                                    ),
                                    child: TextField(
                                      controller: _searchController,
                                      focusNode: _searchFocusNode,
                                      textInputAction: TextInputAction.search,
                                      onSubmitted: (_) => _handleSearch(),
                                      onChanged: (val) {
                                        if (_searchError != null) {
                                          setState(() => _searchError = null);
                                        }
                                        setState(() {});
                                      },
                                      style: const TextStyle(
                                        color: AppColors.textDark,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Search mobileno/any number or text.',
                                        hintStyle: TextStyle(
                                          color: Colors.black.withOpacity(0.28),
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.normal,
                                        ),
                                        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary, size: 20),
                                        suffixIcon: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (_searchController.text.isNotEmpty)
                                              IconButton(
                                                icon: const Icon(Icons.close_rounded, size: 18, color: Colors.grey),
                                                onPressed: () {
                                                  _searchController.clear();
                                                  setState(() {});
                                                },
                                              ),
                                            Padding(
                                              padding: const EdgeInsets.only(right: 8),
                                              child: ElevatedButton(
                                                onPressed: () => _handleSearch(),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: AppColors.primary,
                                                  foregroundColor: Colors.white,
                                                  elevation: 0,
                                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                  minimumSize: Size.zero,
                                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                                ),
                                                child: const Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Text(
                                                      'Search',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                    SizedBox(width: 4),
                                                    Icon(Icons.arrow_forward_rounded, size: 13),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        border: InputBorder.none,
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                      ),
                                    ),
                                  ),
                                  if (_searchError != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 6, left: 10),
                                      child: Text(
                                        _searchError!,
                                        style: const TextStyle(color: Colors.redAccent, fontSize: 11),
                                      ),
                                    ),

                                ],
                              ),
                            ] else ...[
                              // Container -> Response Display
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.check_circle_outline_rounded, color: AppColors.primary, size: 16),
                                      const SizedBox(width: 8),
                                      Text(
                                        'MATCHED STATION / OUTLET',
                                        style: AppTextStyles.labelBold.copyWith(
                                          color: AppColors.primary,
                                          letterSpacing: 1.2,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF3F5FC),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: AppColors.primary.withOpacity(0.2),
                                        width: 1.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.primary.withOpacity(0.04),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Top row with Response Display label and Change button beside it!
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: AppColors.primary.withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: const Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(Icons.check_circle_rounded, size: 13, color: AppColors.primary),
                                                  SizedBox(width: 4),
                                                  Text(
                                                    'Response Display',
                                                    style: TextStyle(
                                                      color: AppColors.primary,
                                                      fontWeight: FontWeight.w800,
                                                      fontSize: 10,
                                                      letterSpacing: 0.6,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            // Change button beside of container / header
                                            Material(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(10),
                                              child: InkWell(
                                                onTap: _onChangeClicked,
                                                borderRadius: BorderRadius.circular(10),
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                                  decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(10),
                                                    border: Border.all(color: AppColors.primary, width: 1.2),
                                                  ),
                                                  child: const Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Icon(Icons.edit_rounded, size: 13, color: AppColors.primary),
                                                      SizedBox(width: 4),
                                                      Text(
                                                        'Change',
                                                        style: TextStyle(
                                                          color: AppColors.primary,
                                                          fontWeight: FontWeight.w800,
                                                          fontSize: 11,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),

                                        // Response details
                                        Row(
                                          children: [
                                            Container(
                                              width: 42,
                                              height: 42,
                                              decoration: BoxDecoration(
                                                color: AppColors.primary,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: const Icon(
                                                Icons.storefront_rounded,
                                                color: Colors.white,
                                                size: 22,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    _responseTitle,
                                                    style: const TextStyle(
                                                      fontSize: 15,
                                                      fontWeight: FontWeight.w800,
                                                      color: AppColors.textDark,
                                                    ),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    _responseSubtitle,
                                                    style: const TextStyle(
                                                      fontSize: 12.5,
                                                      fontWeight: FontWeight.w600,
                                                      color: Colors.black54,
                                                    ),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                  if (_responseExtra.isNotEmpty) ...[
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      _responseExtra,
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.w500,
                                                        color: AppColors.primary.withOpacity(0.85),
                                                      ),
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 24),

                              // 2. Mobile Number Field (shown after search!)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.phone_android_rounded, color: AppColors.primary, size: 16),
                                      const SizedBox(width: 8),
                                      Text(
                                        'MOBILE NUMBER',
                                        style: AppTextStyles.labelBold.copyWith(
                                          color: AppColors.primary,
                                          letterSpacing: 1.2,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        height: 56,
                                        padding: const EdgeInsets.symmetric(horizontal: 16),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF8F9FB),
                                          borderRadius: BorderRadius.circular(16),
                                          border: Border.all(color: Colors.black.withOpacity(0.06)),
                                        ),
                                        child: Row(
                                          children: [
                                            const Text(
                                              '+91',
                                              style: TextStyle(
                                                color: AppColors.textDark,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 15,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Icon(
                                              Icons.keyboard_arrow_down_rounded,
                                              color: AppColors.primary.withOpacity(0.5),
                                              size: 18,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: TextField(
                                          controller: _phoneController,
                                          keyboardType: TextInputType.phone,
                                          maxLength: 10,
                                          inputFormatters: [
                                            FilteringTextInputFormatter.digitsOnly,
                                          ],
                                          style: const TextStyle(
                                            color: AppColors.textDark,
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 2,
                                          ),
                                          onChanged: (value) {
                                            if (_phoneErrorText != null) {
                                              setState(() => _phoneErrorText = null);
                                            }
                                          },
                                          decoration: InputDecoration(
                                            hintText: '00000 00000',
                                            errorText: _phoneErrorText,
                                            counterText: "",
                                            filled: true,
                                            fillColor: const Color(0xFFF8F9FB),
                                            errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 11),
                                            hintStyle: const TextStyle(color: Colors.black26, letterSpacing: 1),
                                            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(16),
                                              borderSide: BorderSide(color: Colors.black.withOpacity(0.06)),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(16),
                                              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                                            ),
                                            errorBorder: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(16),
                                              borderSide: const BorderSide(color: Colors.redAccent, width: 1),
                                            ),
                                            focusedErrorBorder: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(16),
                                              borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              const SizedBox(height: 32),

                              // 3. SEND OTP Button
                              _isSubmitting
                                  ? const Center(
                                      child: Column(
                                        children: [
                                          SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                              color: AppColors.primary,
                                              strokeWidth: 2.5,
                                            ),
                                          ),
                                          SizedBox(height: 12),
                                          Text(
                                            'Authenticating...',
                                            style: TextStyle(
                                              color: AppColors.primary,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : SizedBox(
                                      width: double.infinity,
                                      height: 56,
                                      child: ElevatedButton(
                                        onPressed: _validateAndNavigate,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                          foregroundColor: Colors.white,
                                          elevation: 6,
                                          shadowColor: AppColors.primary.withOpacity(0.35),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(18),
                                          ),
                                        ),
                                        child: const Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              'SEND OTP',
                                              style: TextStyle(
                                                letterSpacing: 1.5,
                                                fontWeight: FontWeight.w900,
                                                fontSize: 14,
                                              ),
                                            ),
                                            SizedBox(width: 12),
                                            Icon(Icons.arrow_forward_rounded, size: 18),
                                          ],
                                        ),
                                      ),
                                    ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Footer
                      Padding(
                        padding: const EdgeInsets.only(bottom: 32.0),
                        child: RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: AppTextStyles.caption.copyWith(
                              color: Colors.black38,
                              height: 1.6,
                              fontSize: 12,
                            ),
                            children: [
                              const TextSpan(text: 'By signing in, you agree to our\n'),
                              TextSpan(
                                text: 'Terms of Service',
                                style: TextStyle(
                                  color: AppColors.primary.withOpacity(0.8),
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const TextSpan(text: ' and '),
                              TextSpan(
                                text: 'Privacy Policy',
                                style: TextStyle(
                                  color: AppColors.primary.withOpacity(0.8),
                                  fontWeight: FontWeight.w900,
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
            ),
          ),
        ],
      ),
    );
  }
}
