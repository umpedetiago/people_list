import 'package:flutter/material.dart';
import 'package:people_list/core/commands/command_manager.dart';
import 'package:people_list/features/home/viewmodel/home_viewmodel.dart';

import '../../core/di/service_locator.dart';

class ChangeNotifierBuilder<T extends ChangeNotifier> extends StatefulWidget {
  final T notifier;
  final Widget Function(BuildContext context, T notifier, Widget? child)
  builder;
  final Widget? child;

  const ChangeNotifierBuilder({
    super.key,
    required this.notifier,
    required this.builder,
    this.child,
  });

  @override
  State<ChangeNotifierBuilder<T>> createState() =>
      _ChangeNotifierBuilderState<T>();
}

class _ChangeNotifierBuilderState<T extends ChangeNotifier>
    extends State<ChangeNotifierBuilder<T>> {
  late T _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = widget.notifier;
    _notifier.addListener(_onNotifierChanged);
  }

  @override
  void didUpdateWidget(ChangeNotifierBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.notifier != widget.notifier) {
      oldWidget.notifier.removeListener(_onNotifierChanged);
      _notifier = widget.notifier;
      _notifier.addListener(_onNotifierChanged);
    }
  }

  @override
  void dispose() {
    _notifier.removeListener(_onNotifierChanged);
    super.dispose();
  }

  void _onNotifierChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _notifier, widget.child);
  }
}

/// Widget helper para acessar o HomeViewModel
class HomeViewModelBuilder extends StatelessWidget {
  final Widget Function(
    BuildContext context,
    HomeViewModel viewModel,
    Widget? child,
  )
  builder;
  final Widget? child;

  const HomeViewModelBuilder({super.key, required this.builder, this.child});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierBuilder<HomeViewModel>(
      notifier: injector.get<HomeViewModel>(),
      builder: builder,
      child: child,
    );
  }
}

/// Widget helper para acessar o CommandManager
class CommandManagerBuilder extends StatelessWidget {
  final Widget Function(
    BuildContext context,
    CommandManager commandManager,
    Widget? child,
  )
  builder;
  final Widget? child;

  const CommandManagerBuilder({super.key, required this.builder, this.child});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierBuilder<CommandManager>(
      notifier: injector.get<CommandManager>(),
      builder: builder,
      child: child,
    );
  }
}
