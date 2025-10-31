import 'package:flutter/material.dart';

import '../../../core/di/service_locator.dart';
import '../../../core/models/user_model.dart';
import '../../../core/widgets/change_notifier_builder.dart';
import '../viewmodel/details_viewmodel.dart';
import '../widgets/widgets.dart' as details_widgets;

class DetailsView extends StatelessWidget {
  final UserModel user;

  const DetailsView({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final viewModel = injector.get<DetailsViewModel>();
    viewModel.initialize();
    return Scaffold(
      appBar: details_widgets.DetailsAppBar(
        viewModel: viewModel,
        title: user.fullName,
        onToggleSave: () => _toggleSave(context, viewModel),
      ),
      body: ChangeNotifierBuilder<DetailsViewModel>(
        notifier: viewModel,
        builder: (context, viewModel, child) {
          if (viewModel.hasError) {
            return details_widgets.ErrorWidget(viewModel: viewModel);
          }

          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                details_widgets.ProfileSection(user: user),
                const SizedBox(height: 24),
                details_widgets.PersonalInfoSection(user: user),
                const SizedBox(height: 24),
                details_widgets.LocationSection(user: user),
                const SizedBox(height: 24),
                details_widgets.ContactSection(user: user),
                const SizedBox(height: 24),
                details_widgets.LoginSection(user: user),
                const SizedBox(height: 24),
                details_widgets.AdditionalInfoSection(user: user),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Alterna o estado de salvamento
  Future<void> _toggleSave(
    BuildContext context,
    DetailsViewModel viewModel,
  ) async {
    try {
      await viewModel.toggleSave();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              viewModel.isSaved
                  ? 'Usuário salvo com sucesso!'
                  : 'Usuário removido dos salvos!',
            ),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    }
  }
}
