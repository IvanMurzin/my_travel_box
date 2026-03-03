import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/di/get_it.dart';
import 'package:my_travel_box/core/routing/app_routes.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_cubit.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_state.dart';
import 'package:my_travel_box/presentation/auth/bloc/login_cubit.dart';
import 'package:my_travel_box/presentation/auth/bloc/login_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _handleAuthNotice(context.read<AuthCubit>().state);
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return BlocProvider(
      create: (_) => getIt<LoginCubit>(),
      child: MultiBlocListener(
        listeners: [
          BlocListener<AuthCubit, AuthState>(
            listenWhen: (previous, current) {
              final previousMessage = previous.maybeMap(
                unauthenticated: (value) => value.noticeMessage,
                orElse: () => null,
              );
              final currentMessage = current.maybeMap(
                unauthenticated: (value) => value.noticeMessage,
                orElse: () => null,
              );
              return previousMessage != currentMessage;
            },
            listener: (context, state) {
              _handleAuthNotice(state);
            },
          ),
          BlocListener<LoginCubit, LoginState>(
            listenWhen: (previous, current) {
              return previous.failureMessage != current.failureMessage ||
                  previous.isSuccess != current.isSuccess;
            },
            listener: (context, state) {
              if (state.failureMessage != null) {
                DSSnackbar.show(
                  context,
                  message: state.failureMessage!,
                  tone: DSSnackbarTone.error,
                );
                context.read<LoginCubit>().clearFailure();
              }
              if (state.isSuccess) {
                context.read<AuthCubit>().bootstrap(forceRefresh: true);
              }
            },
          ),
        ],
        child: DSScaffold(
          appBar: const DSAppBar(title: 'Login'),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: BlocBuilder<LoginCubit, LoginState>(
                builder: (context, state) {
                  return SingleChildScrollView(
                    child: DSCard(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Welcome back', style: tokens.typography.h1),
                          SizedBox(height: tokens.spacing.s),
                          Text(
                            'Sign in with email or social providers',
                            style: tokens.typography.bodyMuted,
                          ),
                          SizedBox(height: tokens.spacing.l),
                          DSTextField(
                            controller: _emailController,
                            hintText: 'Email',
                            errorText: state.emailError,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autocorrect: false,
                            autofillHints: const [AutofillHints.email],
                            onChanged: context.read<LoginCubit>().setEmail,
                          ),
                          SizedBox(height: tokens.spacing.s),
                          DSTextField(
                            controller: _passwordController,
                            hintText: 'Password',
                            errorText: state.passwordError,
                            obscureText: true,
                            textInputAction: TextInputAction.done,
                            autocorrect: false,
                            autofillHints: const [AutofillHints.password],
                            onChanged: context.read<LoginCubit>().setPassword,
                            onSubmitted: (_) {
                              context.read<LoginCubit>().signInEmail();
                            },
                          ),
                          SizedBox(height: tokens.spacing.l),
                          DSButton(
                            label: 'Sign in',
                            isLoading: state.isLoading,
                            onPressed: state.isLoading
                                ? null
                                : () {
                                    context.read<LoginCubit>().signInEmail();
                                  },
                          ),
                          SizedBox(height: tokens.spacing.s),
                          DSButton(
                            label: 'Continue with Google',
                            variant: DSButtonVariant.secondary,
                            onPressed: state.isLoading
                                ? null
                                : () {
                                    context.read<LoginCubit>().signInGoogle();
                                  },
                          ),
                          SizedBox(height: tokens.spacing.s),
                          DSButton(
                            label: 'Continue with Apple',
                            variant: DSButtonVariant.ghost,
                            onPressed: state.isLoading
                                ? null
                                : () {
                                    context.read<LoginCubit>().signInApple();
                                  },
                          ),
                          SizedBox(height: tokens.spacing.m),
                          DSButton(
                            label: 'No account? Create one',
                            variant: DSButtonVariant.ghost,
                            onPressed: state.isLoading
                                ? null
                                : () {
                                    context.go(AppRoutes.signup);
                                  },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleAuthNotice(AuthState state) {
    final message = state.maybeMap(
      unauthenticated: (value) => value.noticeMessage,
      orElse: () => null,
    );
    if (message == null || message.isEmpty || !mounted) {
      return;
    }

    DSSnackbar.show(context, message: message);
    context.read<AuthCubit>().clearNoticeMessage();
  }
}
