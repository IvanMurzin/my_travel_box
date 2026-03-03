import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_cubit.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_state.dart';

class AppBootstrapPage extends StatelessWidget {
  const AppBootstrapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        return DSScaffold(
          body: Center(
            child: switch (state) {
              AuthBootstrapError(message: final message) => SizedBox(
                width: 360,
                child: DSEmptyState(
                  icon: Icons.wifi_off_outlined,
                  title: 'Не удалось запустить приложение',
                  description: message,
                  primaryButtonLabel: 'Повторить',
                  onPrimaryPressed: () {
                    context.read<AuthCubit>().bootstrap(forceRefresh: true);
                  },
                ),
              ),
              _ => const DSLoading(),
            },
          ),
        );
      },
    );
  }
}
