import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:xeno_crm_flutter/application/auth/auth_bloc.dart';
import 'package:xeno_crm_flutter/application/auth/auth_event.dart';
import 'package:xeno_crm_flutter/application/auth/auth_state.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/constants/route_names.dart';
import 'package:xeno_crm_flutter/presentation/auth/widgets/login_page_widgets.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/global_loader.dart';

class LoginPageMobile extends StatefulWidget {
  static String route = '/login';
  const LoginPageMobile({super.key});

  @override
  State<LoginPageMobile> createState() => _LoginPageMobileState();
}

class _LoginPageMobileState extends State<LoginPageMobile> {
  final TextEditingController _userNameController = TextEditingController();
  final TextEditingController _passWordController = TextEditingController();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AuthBloc>().add(const LoadCompanyBrandingEvent());
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    _userNameController.dispose();
    _passWordController.dispose();
    super.dispose();
  }

  void _submitLogin() {
    context.read<AuthBloc>().add(
          LoginSubmittedEvent(
            userName: _userNameController.text,
            password: _passWordController.text,
            isWeb: AppStyles.isWebScreen(context),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == AuthStatus.loading) {
          GlobalLoader.showLoader(context);
        } else if (state.status == AuthStatus.loginSuccess) {
          GlobalLoader.stopLoader(context);
          _passWordController.clear();
          _userNameController.clear();
          context.go(RouteNames.home);
        } else if (state.status == AuthStatus.loginFailure) {
          GlobalLoader.stopLoader(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Center(
                  child: Text(state.errorMessage ?? 'Invalid Login')),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      },
      builder: (context, state) {
        final displayLogo = state.displayLogo;

        return Scaffold(
          body: Container(
            height: MediaQuery.sizeOf(context).height,
            width: MediaQuery.sizeOf(context).width,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.secondaryBlue,
                  AppColors.textBlue800,
                ],
              ),
            ),
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 80),
                              state.isLogoLoading && state.branding.logo.isEmpty
                                  ? const SizedBox(
                                      height: 40,
                                      width: 40,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2, color: AppColors.surfaceLight),
                                    )
                                  : Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceLight.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: displayLogo.startsWith('http')
                                          ? Image.network(
                                              displayLogo,
                                              height: 40,
                                              fit: BoxFit.contain,
                                              color: AppColors.surfaceLight,
                                              errorBuilder: (context, error,
                                                      stackTrace) =>
                                                  const Icon(
                                                      Icons.business_center,
                                                      size: 30,
                                                      color: AppColors.surfaceLight),
                                            )
                                          : Image.asset(
                                              displayLogo,
                                              height: 40,
                                              fit: BoxFit.contain,
                                              color: AppColors.surfaceLight,
                                              errorBuilder: (context, error,
                                                      stackTrace) =>
                                                  const Icon(
                                                      Icons.business_center,
                                                      size: 30,
                                                      color: AppColors.surfaceLight),
                                            ),
                                    ),
                              const SizedBox(height: 50),
                              Text(
                                'Sign in.',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 48,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.surfaceLight,
                                  letterSpacing: -1.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Welcome back to ${state.displayTitle}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.surfaceLight.withValues(alpha: 0.7),
                                ),
                              ),
                              const SizedBox(height: 50),
                              SignUpFormMobile(
                                passwordController: _passWordController,
                                userNameController: _userNameController,
                                onPressed: _submitLogin,
                              ),
                              const Spacer(),
                              Center(
                                child: Column(
                                  children: [
                                    Text(
                                      'SOLARIS',
                                      style: GoogleFonts.plusJakartaSans(
                                        color: AppColors.surfaceLight.withValues(alpha: 0.3),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 4,
                                      ),
                                    ),
                                    const SizedBox(height: 40),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class SignUpFormMobile extends StatelessWidget {
  final TextEditingController userNameController;
  final TextEditingController passwordController;
  final void Function()? onPressed;

  const SignUpFormMobile({
    super.key,
    this.onPressed,
    required this.userNameController,
    required this.passwordController,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'USERNAME',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.surfaceLight,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          textFieldWidget(
            context: context,
            controller: userNameController,
            labelText: 'user name ',
            height: 56,
          ),
          const SizedBox(height: 32),
          Text(
            'PASSWORD',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.surfaceLight,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              return textFieldWidget(
                context: context,
                onSubmitted: (value) => onPressed?.call(),
                suffixIcon: IconButton(
                  icon: Icon(
                    state.passwordVisible
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: AppColors.slate,
                    size: 20,
                  ),
                  onPressed: () => context
                      .read<AuthBloc>()
                      .add(const TogglePasswordVisibilityEvent()),
                ),
                controller: passwordController,
                labelText: '••••••••',
                height: 56,
                obscureText: !state.passwordVisible,
              );
            },
          ),
          const SizedBox(height: 48),
          buttonWidget(
            context: context,
            text: 'Sign in',
            backgroundColor: AppColors.surfaceLight,
            txtColor: AppColors.textBlue800,
            height: 56,
            fontSize: 16,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}
