import 'package:flutter/material.dart';

import '../../../core/di/service_locator.dart';
import '../../../core/models/user_model.dart';
import '../../../core/widgets/change_notifier_builder.dart';
import '../../details/view/details_view.dart';
import '../../home/widgets/user_list_item.dart';
import '../viewmodel/saved_users_viewmodel.dart';

class SavedUsersView extends StatelessWidget {
  const SavedUsersView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = injector.get<SavedUsersViewModel>();
    viewModel.loadSavedUsers();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Usuários Salvos'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // Botão de undo
          ChangeNotifierBuilder<SavedUsersViewModel>(
            notifier: injector.get<SavedUsersViewModel>(),
            builder: (context, viewModel, child) {
              return PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'clear_all') {
                    _showClearAllDialog(context, viewModel);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'clear_all',
                    child: Row(
                      children: [
                        Icon(Icons.clear_all, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Limpar Todos'),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: ChangeNotifierBuilder<SavedUsersViewModel>(
        notifier: injector.get<SavedUsersViewModel>(),
        builder: (context, viewModel, child) {
          if (viewModel.hasError) {
            return _buildErrorWidget(context, viewModel);
          }

          if (viewModel.isEmpty && !viewModel.isLoading) {
            return _buildEmptyWidget(context);
          }

          return RefreshIndicator(
            onRefresh: () => viewModel.loadSavedUsers(),
            child: ListView.builder(
              itemCount: viewModel.savedUsers.length,
              itemBuilder: (context, index) {
                final user = viewModel.savedUsers[index];
                return UserListItem(
                  user: user,
                  onTap: () => _navigateToDetails(context, user),
                  onSaveToggle: () => _removeUser(context, viewModel, user),
                  isSaved: user.isSaved,
                );
              },
            ),
          );
        },
      ),
    );
  }

  /// Widget de erro
  Widget _buildErrorWidget(
    BuildContext context,
    SavedUsersViewModel viewModel,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            'Erro ao carregar usuários salvos',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            viewModel.error ?? 'Erro desconhecido',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              viewModel.clearError();
              viewModel.loadSavedUsers();
            },
            child: const Text('Tentar Novamente'),
          ),
        ],
      ),
    );
  }

  /// Widget quando não há usuários salvos
  Widget _buildEmptyWidget(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.bookmark_border, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'Nenhum usuário salvo',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Os usuários salvos aparecerão aqui.\n'
            'Você pode salvar usuários na tela principal ou na tela de detalhes.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Voltar'),
          ),
        ],
      ),
    );
  }

  /// Navega para a tela de detalhes
  void _navigateToDetails(BuildContext context, UserModel user) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailsView(user: user)),
    );
  }

  /// Remove um usuário dos salvos
  Future<void> _removeUser(
    BuildContext context,
    SavedUsersViewModel viewModel,
    UserModel user,
  ) async {
    try {
      await viewModel.removeUser(user);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${user.fullName} removido dos salvos'),
            duration: const Duration(seconds: 2),
            action: SnackBarAction(
              label: 'Desfazer',
              onPressed: () async {
                // Aqui você poderia implementar a funcionalidade de desfazer
                // Por simplicidade, apenas recarrega a lista
                await viewModel.loadSavedUsers();
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao remover usuário: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  /// Mostra dialog de confirmação para limpar todos os usuários
  void _showClearAllDialog(
    BuildContext context,
    SavedUsersViewModel viewModel,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limpar Todos os Usuários'),
        content: const Text(
          'Tem certeza que deseja remover todos os usuários salvos?\n'
          'Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _clearAllUsers(context, viewModel);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Limpar Todos'),
          ),
        ],
      ),
    );
  }

  /// Limpa todos os usuários salvos
  Future<void> _clearAllUsers(
    BuildContext context,
    SavedUsersViewModel viewModel,
  ) async {
    try {
      await viewModel.clearAllSavedUsers();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Todos os usuários salvos foram removidos'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao limpar usuários: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
}
