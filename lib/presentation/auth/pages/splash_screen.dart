import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:xeno_crm_flutter/application/auth/auth_bloc.dart';
import 'package:xeno_crm_flutter/application/auth/auth_event.dart';
import 'package:xeno_crm_flutter/application/auth/auth_state.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/constants/route_names.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AuthBloc>().add(const CheckSplashAuthEvent());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (!mounted) return;
        if (state.status == AuthStatus.requiresCompanyCode) {
          context.go(RouteNames.companyCode);
        } else if (state.status == AuthStatus.authenticated) {
          context.go(RouteNames.home);
        } else if (state.status == AuthStatus.unauthenticated) {
          context.go(RouteNames.login);
        }
      },
      builder: (context, state) {
        final displayLogo = state.displayLogo;

        return Scaffold(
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
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.ink.withValues(alpha: 0.2),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 75,
                        backgroundColor: AppColors.transparent,
                        child: ClipOval(
                          child: displayLogo.startsWith('http')
                              ? Image.network(
                                  displayLogo,
                                  height: 150,
                                  width: 150,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Image.asset(
                                      AppStyles.logo(),
                                      height: 150,
                                      width: 150,
                                      fit: BoxFit.contain,
                                    );
                                  },
                                )
                              : Image.asset(
                                  displayLogo,
                                  height: 150,
                                  width: 150,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container();
                                  },
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      state.displayTitle,
                      style: const TextStyle(
                        color: AppColors.surfaceLight,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
