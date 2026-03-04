import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/di/get_it.dart';
import 'package:my_travel_box/core/routing/app_routes.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_cubit.dart';
import 'package:my_travel_box/presentation/auth/bloc/signup_cubit.dart';
import 'package:my_travel_box/presentation/auth/bloc/signup_state.dart';
import 'package:my_travel_box/presentation/auth/widget/auth_brand_header.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return BlocProvider(
      create: (_) => getIt<SignupCubit>(),
      child: BlocListener<SignupCubit, SignupState>(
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
            context.read<SignupCubit>().clearFailure();
          }
          if (state.isSuccess) {
            context.read<AuthCubit>().bootstrap(forceRefresh: true);
          }
        },
        child: DSScaffold(
          resizeToAvoidBottomInset: false,
          contentPadding: EdgeInsets.fromLTRB(
            tokens.spacing.x2l,
            0,
            tokens.spacing.x2l,
            0,
          ),
          body: BlocBuilder<SignupCubit, SignupState>(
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
                        DSLocalizer.tr(context, 'Создать аккаунт'),
                        style: tokens.typography.h1,
                      ),
                      SizedBox(height: tokens.spacing.l),
                      DSTextField(
                        controller: _nameController,
                        hintText: 'Имя',
                        errorText: state.nameError,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        onChanged: context.read<SignupCubit>().setName,
                      ),
                      SizedBox(height: tokens.spacing.s),
                      DSTextField(
                        controller: _emailController,
                        hintText: 'Email',
                        errorText: state.emailError,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        autofillHints: const [AutofillHints.email],
                        onChanged: context.read<SignupCubit>().setEmail,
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
                        onChanged: context.read<SignupCubit>().setPassword,
                        onSubmitted: (_) {
                          context.read<SignupCubit>().signUpEmail();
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
                        label: 'Создать аккаунт',
                        isLoading: isBusy,
                        onPressed: isBusy
                            ? null
                            : () {
                                context.read<SignupCubit>().signUpEmail();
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
                                context.read<SignupCubit>().signInGoogle();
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
                                context.read<SignupCubit>().signInApple();
                              },
                      ),
                      SizedBox(height: tokens.spacing.l),
                      Center(
                        child: DSButton(
                          label: 'Уже есть аккаунт? Войти',
                          variant: DSButtonVariant.ghost,
                          expand: false,
                          onPressed: isBusy
                              ? null
                              : () {
                                  context.go(AppRoutes.login);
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
}
