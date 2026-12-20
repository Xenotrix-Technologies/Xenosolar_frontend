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

class LoginPage extends StatefulWidget {
  static String route = '/login';
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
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
    return BlocListener<AuthBloc, AuthState>(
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
      child: Scaffold(
        body: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.textBlue800,
                    AppColors.secondaryBlue,
                    AppColors.navy,
                  ],
                ),
              ),
            ),
            Center(
              child: Container(
                width: 376,
                decoration: BoxDecoration(
                  color: AppColors.scaffoldColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: SignUpForm(
                  passwordController: _passWordController,
                  userNameController: _userNameController,
                  onPressed: _submitLogin,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SignUpForm extends StatelessWidget {
  final TextEditingController userNameController;
  final TextEditingController passwordController;
  final FocusNode passwordNode = FocusNode();
  final void Function()? onPressed;

  SignUpForm({
    super.key,
    this.onPressed,
    required this.userNameController,
    required this.passwordController,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final displayLogo = state.displayLogo;

        return Form(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Center(
                  child: state.isLogoLoading && state.branding.logo.isEmpty
                      ? const SizedBox(
                          height: 100,
                          width: 100,
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : displayLogo.startsWith('http')
                          ? Image.network(
                              displayLogo,
                              height: 100,
                              width: 140,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return Image.asset(
                                  AppStyles.logo(),
                                  height: 100,
                                  width: 140,
                                  fit: BoxFit.contain,
                                );
                              },
                            )
                          : Image.asset(
                              displayLogo,
                              height: 100,
                              width: 140,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return Container();
                              },
                            ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    "Login to ${state.displayTitle}",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textBlack,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: textFieldWidget(
                    context: context,
                    controller: userNameController,
                    labelText: 'User name',
                    onSubmitted: (v) {
                      passwordNode.requestFocus();
                    },
                    height: 54,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: textFieldWidget(
                    context: context,
                    focusNode: passwordNode,
                    onSubmitted: (value) => onPressed?.call(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        state.passwordVisible
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColors.textGrey3,
                      ),
                      onPressed: () => context
                          .read<AuthBloc>()
                          .add(const TogglePasswordVisibilityEvent()),
                    ),
                    controller: passwordController,
                    labelText: 'Password',
                    height: 54,
                    obscureText: !state.passwordVisible,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: buttonWidget(
                    context: context,
                    text: 'Log in',
                    backgroundColor: AppColors.appViolet,
                    txtColor: AppColors.scaffoldColor,
                    height: 40,
                    fontSize: 14,
                    onPressed: onPressed,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
