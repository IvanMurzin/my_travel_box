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
import 'package:my_travel_box/presentation/auth/widget/auth_brand_header.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isPasswordVisible = false;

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
          resizeToAvoidBottomInset: false,
          contentPadding: EdgeInsets.fromLTRB(
            tokens.spacing.x2l,
            0,
            tokens.spacing.x2l,
            0,
          ),
          body: BlocBuilder<LoginCubit, LoginState>(
            builder: (context, state) {
              final isBusy = state.isLoading;

              return AnimatedPadding(
                duration: tokens.motion.base,
                curve: tokens.motion.standard,
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: tokens.spacing.l),
                      const AuthBrandHeader(),
                      SizedBox(height: tokens.spacing.x2l),
                      Text(
                        DSLocalizer.tr(context, 'Вход'),
                        style: tokens.typography.h1,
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
                        hintText: 'Пароль',
                        errorText: state.passwordError,
                        obscureText: !_isPasswordVisible,
                        textInputAction: TextInputAction.done,
                        autocorrect: false,
                        autofillHints: const [AutofillHints.password],
                        onChanged: context.read<LoginCubit>().setPassword,
                        onSubmitted: (_) {
                          context.read<LoginCubit>().signInEmail();
                        },
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            });
                          },
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: tokens.colors.textTertiary,
                          ),
                        ),
                      ),
                      SizedBox(height: tokens.spacing.l),
                      DSButton(
                        label: 'Войти',
                        isLoading: isBusy,
                        onPressed: isBusy
                            ? null
                            : () {
                                context.read<LoginCubit>().signInEmail();
                              },
                      ),
                      SizedBox(height: tokens.spacing.l),
                      Center(
                        child: Text(
                          DSLocalizer.tr(context, 'Или'),
                          style: tokens.typography.caption,
                        ),
                      ),
                      SizedBox(height: tokens.spacing.l),
                      DSButton(
                        label: 'Google',
                        variant: DSButtonVariant.secondary,
                        leadingIcon: Icons.g_translate,
                        onPressed: isBusy
                            ? null
                            : () {
                                context.read<LoginCubit>().signInGoogle();
                              },
                      ),
                      SizedBox(height: tokens.spacing.s),
                      DSButton(
                        label: 'Apple',
                        variant: DSButtonVariant.secondary,
                        leadingIcon: Icons.apple,
                        onPressed: isBusy
                            ? null
                            : () {
                                context.read<LoginCubit>().signInApple();
                              },
                      ),
                      SizedBox(height: tokens.spacing.l),
                      Center(
                        child: DSButton(
                          label: 'Нет аккаунта? Создать',
                          variant: DSButtonVariant.ghost,
                          expand: false,
                          onPressed: isBusy
                              ? null
                              : () {
                                  context.go(AppRoutes.signup);
                                },
                        ),
                      ),
                      SizedBox(height: tokens.spacing.x2l),
                    ],
                  ),
                ),
              );
            },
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
