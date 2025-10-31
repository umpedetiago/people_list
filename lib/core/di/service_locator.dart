import 'package:auto_injector/auto_injector.dart';
import 'package:people_list/core/models/user_model.dart';

import '../../features/details/viewmodel/details_viewmodel.dart';
import '../../features/home/viewmodel/home_viewmodel.dart';
import '../../features/saved_users/viewmodel/saved_users_viewmodel.dart';
import '../commands/command_manager.dart';
import '../repository/user_repository.dart';
import '../services/api_service.dart';
import '../utils/ticker_service.dart';

/// Container de injeção de dependências usando auto_injector
final injector = AutoInjector();

/// Configura todas as dependências do app
void configureDependencies() {
  // Serviços básicos
  injector.addSingleton<ApiService>(ApiService.new);
  injector.addSingleton<UserRepository>(UserRepository.new);
  injector.addSingleton<TickerService>(TickerService.new);
  injector.addSingleton<CommandManager>(CommandManager.new);

  // ViewModels
  injector.addSingleton<HomeViewModel>(HomeViewModel.new);

  injector.addSingleton<SavedUsersViewModel>(SavedUsersViewModel.new);
  injector.add<DetailsViewModel>(DetailsViewModel.new);
  injector.add<UserModel>(UserModel.new);

  injector.commit();
}
