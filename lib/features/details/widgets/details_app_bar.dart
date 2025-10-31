import 'package:flutter/material.dart';

import '../../../core/widgets/change_notifier_builder.dart';
import '../viewmodel/details_viewmodel.dart';

class DetailsAppBar extends StatelessWidget implements PreferredSizeWidget {
  final DetailsViewModel viewModel;
  final String title;
  final VoidCallback? onToggleSave;

  const DetailsAppBar({
    super.key,
    required this.viewModel,
    required this.title,
    this.onToggleSave,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      actions: [
        // Botão de undo

        // Botão de salvar/remover
        ChangeNotifierBuilder<DetailsViewModel>(
          notifier: viewModel,
          builder: (context, viewModel, child) {
            return IconButton(
              onPressed: viewModel.isLoading ? null : onToggleSave,
              icon: viewModel.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      viewModel.isSaved
                          ? Icons.bookmark
                          : Icons.bookmark_border,
                    ),
              tooltip: viewModel.isSaved
                  ? 'Remover dos salvos'
                  : 'Salvar usuário',
            );
          },
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
