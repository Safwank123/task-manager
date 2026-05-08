import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart' show ReadContext;
import 'package:flutter_bloc/flutter_bloc.dart';
import '../theme/theme_bloc.dart';
import '../models/task_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/quote_widget.dart';
import '../widgets/task_tile.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../services/app_routes.dart';
import 'package:go_router/go_router.dart';
import '../widgets/app_prompts.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _authService = AuthService();
  final _firestoreService = FirestoreService();
  String _filter = 'All';

  void _logout() {
    AppPrompts.showConfirmation(
      context: context,
      title: "Logout",
      message: "Are you sure you want to log out?",
      onConfirm: () async {
        await _authService.logout();
        if (mounted) {
          AppPrompts.showSuccess(message: "Logged out successfully");
          context.goNamed(RouteNames.login.name);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RefreshIndicator(
      onRefresh: () async {
        _firestoreService.getTasks();
      },
      child: Scaffold(
        
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            "Task Manager",
            style: AppTypography.style20Bold.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                color: AppColors.primary,
              ),
              onPressed: () {
                final bloc = context.read<ThemeBloc>();
                bloc.setTheme(
                  bloc.state == ThemeState.dark
                      ? ThemeState.light
                      : ThemeState.dark,
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.logout_rounded, color: AppColors.error),
              onPressed: _logout,
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text(
                "Hello,",
                style: AppTypography.style16Regular.copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),
              Text(
                _authService.currentUser?.email?.split('@').first ?? "User",
                style: AppTypography.style24Bold.copyWith(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 24),
              const QuoteWidget(),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Your Tasks",
                    style: AppTypography.style18Bold.copyWith(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                  _buildFilterDropdown(isDark),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: StreamBuilder<List<TaskModel>>(
                  stream: _firestoreService.getTasks(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Skeletonizer(
                        enabled: true,
                        child: ListView.builder(
                          itemCount: 5,
                          itemBuilder: (context, index) => TaskTile(
                            task: TaskModel(
                              title: 'Loading Task Name',
                              description:
                                  'Loading description details for the task',
                              date: DateTime.now(),
                            ),
                            onToggle: () {},
                            onDelete: () {},
                            onTap: () {},
                          ),
                        ),
                      );
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text("Error: ${snapshot.error}"));
                    }
      
                    final allTasks = snapshot.data ?? [];
                    final tasks = allTasks.where((task) {
                      if (_filter == 'Pending') return !task.isCompleted;
                      if (_filter == 'Completed') return task.isCompleted;
                      return true;
                    }).toList();
      
                    if (tasks.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.task_alt,
                              size: 64,
                              color: AppColors.textSecondary.withValues(
                                alpha: 0.2,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "No tasks yet. Start by adding one!",
                              style: AppTypography.style14Regular.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
      
                    return ListView.builder(
                      itemCount: tasks.length,
                      padding: const EdgeInsets.only(bottom: 80),
                      itemBuilder: (context, index) {
                        final task = tasks[index];
                        return TaskTile(
                          task: task,
                          onToggle: () => _firestoreService.toggleTaskStatus(
                            task.id!,
                            !task.isCompleted,
                          ),
                          onDelete: () {
                            AppPrompts.showConfirmation(
                              context: context,
                              title: "Delete Task",
                              message:
                                  "Are you sure you want to delete this task?",
                              onConfirm: () async {
                                await _firestoreService.deleteTask(task.id!);
                                AppPrompts.showSuccess(
                                  message: "Task deleted successfully",
                                );
                              },
                            );
                          },
                          onTap: () {
                            context.pushNamed(
                              RouteNames.taskEdit.name,
                              extra: task,
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.pushNamed(RouteNames.taskEdit.name),
          backgroundColor: AppColors.primary,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildFilterDropdown(bool isDark) {
    return PopupMenuButton<String>(
      initialValue: _filter,
      onSelected: (value) => setState(() => _filter = value),
      color: isDark ? AppColors.darkSurface : Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      itemBuilder: (context) => [
        _buildFilterItem('All', Icons.list_alt_rounded, isDark),
        _buildFilterItem('Pending', Icons.pending_actions_rounded, isDark),
        _buildFilterItem('Completed', Icons.task_alt_rounded, isDark),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
        ),
        child: Row(
          children: [
            Text(
              _filter,
              style: AppTypography.style12SemiBold.copyWith(
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_down,
              size: 16,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _buildFilterItem(
    String value,
    IconData icon,
    bool isDark,
  ) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: _filter == value
                ? AppColors.primary
                : (isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: AppTypography.style14Medium.copyWith(
              color: _filter == value
                  ? AppColors.primary
                  : (isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
