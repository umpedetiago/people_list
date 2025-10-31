import 'package:flutter/material.dart';
import 'package:people_list/features/saved_users/view/saved_users_view.dart';

import '../../../core/di/service_locator.dart';
import '../../../core/models/user_model.dart';
import '../../../core/widgets/change_notifier_builder.dart';
import '../../details/view/details_view.dart';
import '../viewmodel/home_viewmodel.dart';
import '../widgets/user_list_item.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with WidgetsBindingObserver {
  late HomeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = injector.get<HomeViewModel>();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    switch (state) {
      case AppLifecycleState.resumed:
        // Reinicia o ticker quando o app volta ao foco
        _viewModel.startTicker();
        break;
      case AppLifecycleState.paused:
        // Para o ticker quando o app vai para background
        _viewModel.stopTicker();
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Pessoas'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            onPressed: () async {
              await _viewModel.pauseBackgroundWorkForNavigation();
              if (context.mounted) {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SavedUsersView()),
                );
              }
              _viewModel.startTicker();
            },
            icon: const Icon(Icons.bookmark),
          ),
        ],
      ),
      body: ChangeNotifierBuilder<HomeViewModel>(
        notifier: injector.get<HomeViewModel>(),
        builder: (context, viewModel, child) {
          if (viewModel.hasError) {
            return ErrorWidget(
              errorMessage: viewModel.error ?? 'Erro desconhecido',
              onRetry: () {
                viewModel.clearError();
                viewModel.loadUsers();
              },
            );
          }

          if (viewModel.users.isEmpty && !viewModel.isLoading) {
            return EmptyUsersWidget(onFetchUser: () => viewModel.loadUsers());
          }

          return RefreshIndicator(
            onRefresh: () => viewModel.loadUsers(),
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: viewModel.users.length,
                    itemBuilder: (context, index) {
                      final user = viewModel.users[index];
                      return UserListItem(
                        user: user,
                        onTap: () => navigateToDetails(context, user),
                        onSaveToggle: () => toggleUserSave(viewModel, user),
                        isSaved: user.isSaved,
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Navega para a tela de detalhes
  Future<void> navigateToDetails(BuildContext context, UserModel user) async {
    _viewModel.stopTicker();
    injector.replaceInstance<UserModel>(user);
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailsView(user: user)),
    );
    _viewModel.startTicker();
  }

  /// Alterna o estado de salvamento do usuário
  Future<void> toggleUserSave(HomeViewModel viewModel, UserModel user) async {
    try {
      final isSaved = await viewModel.isUserSaved(user);
      if (isSaved) {
        await viewModel.removeUser(user.copyWith(isSaved: false));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Usuário removido dos salvos'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else {
        await viewModel.saveUser(user.copyWith(isSaved: true));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Usuário salvo com sucesso'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
}

/// Widget de erro
class ErrorWidget extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onRetry;

  const ErrorWidget({
    super.key,
    required this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            'Erro ao carregar dados',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            errorMessage,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('Tentar Novamente'),
          ),
        ],
      ),
    );
  }
}

/// Widget quando não há usuários
class EmptyUsersWidget extends StatelessWidget {
  final VoidCallback onFetchUser;

  const EmptyUsersWidget({super.key, required this.onFetchUser});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.people_outline, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'Nenhum usuário encontrado',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Os usuários aparecerão automaticamente a cada 5 segundos',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onFetchUser,
            child: const Text('Buscar Usuário'),
          ),
        ],
      ),
    );
  }
}
