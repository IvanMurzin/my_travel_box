import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/di/get_it.dart';
import 'package:my_travel_box/core/routing/app_routes.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_cubit.dart';
import 'package:my_travel_box/presentation/auth/bloc/signup_cubit.dart';
import 'package:my_travel_box/presentation/auth/bloc/signup_state.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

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
          appBar: const DSAppBar(title: 'Sign up'),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: BlocBuilder<SignupCubit, SignupState>(
                builder: (context, state) {
                  return SingleChildScrollView(
                    child: DSCard(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Create account', style: tokens.typography.h1),
                          SizedBox(height: tokens.spacing.s),
                          Text(
                            'Sign up with email or social providers',
                            style: tokens.typography.bodyMuted,
                          ),
                          SizedBox(height: tokens.spacing.l),
                          DSTextField(
                            controller: _nameController,
                            hintText: 'Name',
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
                            hintText: 'Password',
                            errorText: state.passwordError,
                            obscureText: true,
                            textInputAction: TextInputAction.done,
                            autocorrect: false,
                            autofillHints: const [AutofillHints.password],
                            onChanged: context.read<SignupCubit>().setPassword,
                            onSubmitted: (_) {
                              context.read<SignupCubit>().signUpEmail();
                            },
                          ),
                          SizedBox(height: tokens.spacing.l),
                          DSButton(
                            label: 'Create account',
                            isLoading: state.isLoading,
                            onPressed: state.isLoading
                                ? null
                                : () {
                                    context.read<SignupCubit>().signUpEmail();
                                  },
                          ),
                          SizedBox(height: tokens.spacing.s),
                          DSButton(
                            label: 'Continue with Google',
                            variant: DSButtonVariant.secondary,
                            onPressed: state.isLoading
                                ? null
                                : () {
                                    context.read<SignupCubit>().signInGoogle();
                                  },
                          ),
                          SizedBox(height: tokens.spacing.s),
                          DSButton(
                            label: 'Continue with Apple',
                            variant: DSButtonVariant.ghost,
                            onPressed: state.isLoading
                                ? null
                                : () {
                                    context.read<SignupCubit>().signInApple();
                                  },
                          ),
                          SizedBox(height: tokens.spacing.m),
                          DSButton(
                            label: 'Back to login',
                            variant: DSButtonVariant.ghost,
                            onPressed: state.isLoading
                                ? null
                                : () {
                                    context.go(AppRoutes.login);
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
}
