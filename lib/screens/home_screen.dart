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
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _authService = AuthService();
  final _firestoreService = FirestoreService();
  String _filter = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            // Trigger a refresh of the stream
            setState(() {});
          },
          child: CustomScrollView(
            slivers: [
              _buildHeader(isDark),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 24),
                    const QuoteWidget(),
                    const SizedBox(height: 32),
                    _buildSectionHeader(isDark),
                    const SizedBox(height: 16),
                    _buildFilterChips(isDark),
                    const SizedBox(height: 16),
                  ]),
                ),
              ),
              _buildTaskList(isDark),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.pushNamed(RouteNames.taskEdit.name),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          "New Task",
          style: AppTypography.style14SemiBold.copyWith(color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    final userName = _authService.currentUser?.email?.split('@').first ?? "User";
    
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Hello,",
                      style: AppTypography.style16Regular.copyWith(
                        color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      userName,
                      style: AppTypography.style24Bold.copyWith(
                        color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    _buildIconButton(
                      icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                      onPressed: () {
                        final bloc = context.read<ThemeBloc>();
                        bloc.setTheme(
                          bloc.state == ThemeState.dark ? ThemeState.light : ThemeState.dark,
                        );
                      },
                      isDark: isDark,
                    ),
                    const SizedBox(width: 8),
                    _buildIconButton(
                      icon: Icons.logout_rounded,
                      onPressed: _logout,
                      color: AppColors.error.withValues(alpha: 0.1),
                      iconColor: AppColors.error,
                      isDark: isDark,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSearchBar(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onPressed,
    Color? color,
    Color? iconColor,
    required bool isDark,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color ?? (isDark ? AppColors.darkSurface : Colors.white),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
      ),
      child: IconButton(
        icon: Icon(icon, color: iconColor ?? AppColors.primary, size: 20),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
        style: AppTypography.style14Medium.copyWith(
          color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: "Search tasks...",
          hintStyle: AppTypography.style14Regular.copyWith(
            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          ),
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Your Tasks",
          style: AppTypography.style18Bold.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips(bool isDark) {
    final filters = ['All', 'Pending', 'Completed'];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = _filter == filter;
          return GestureDetector(
            onTap: () => setState(() => _filter = filter),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : (isDark ? AppColors.darkSurface : Colors.white),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : (isDark ? Colors.white10 : Colors.black12),
                ),
              ),
              child: Text(
                filter,
                style: AppTypography.style14SemiBold.copyWith(
                  color: isSelected
                      ? Colors.white
                      : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTaskList(bool isDark) {
    return StreamBuilder<List<TaskModel>>(
      stream: _firestoreService.getTasks(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => Skeletonizer(
                  enabled: true,
                  child: TaskTile(
                    task: TaskModel(
                      title: 'Loading Task Name',
                      description: 'Loading description details for the task',
                      date: DateTime.now(),
                    ),
                    onToggle: () {},
                    onDelete: () {},
                    onTap: () {},
                  ),
                ),
                childCount: 5,
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return SliverFillRemaining(
            child: Center(child: Text("Error: ${snapshot.error}")),
          );
        }

        final allTasks = snapshot.data ?? [];
        final tasks = allTasks.where((task) {
          final matchesFilter = _filter == 'All' ||
              (_filter == 'Pending' && !task.isCompleted) ||
              (_filter == 'Completed' && task.isCompleted);
          final matchesSearch = task.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              task.description.toLowerCase().contains(_searchQuery.toLowerCase());
          return matchesFilter && matchesSearch;
        }).toList();

        if (tasks.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _searchQuery.isNotEmpty ? Icons.search_off_rounded : Icons.task_alt,
                    size: 80,
                    color: (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary)
                        .withValues(alpha: 0.2),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _searchQuery.isNotEmpty
                        ? "No tasks match your search"
                        : "No tasks yet. Start by adding one!",
                    style: AppTypography.style14Medium.copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
          sliver: AnimationLimiter(
            child: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final task = tasks[index];
                  return AnimationConfiguration.staggeredList(
                    position: index,
                    duration: const Duration(milliseconds: 375),
                    child: SlideAnimation(
                      verticalOffset: 50.0,
                      child: FadeInAnimation(
                        child: TaskTile(
                          task: task,
                          onToggle: () => _firestoreService.toggleTaskStatus(
                            task.id!,
                            !task.isCompleted,
                          ),
                          onDelete: () {
                            AppPrompts.showConfirmation(
                              context: context,
                              title: "Delete Task",
                              message: "Are you sure you want to delete this task?",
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
                        ),
                      ),
                    ),
                  );
                },
                childCount: tasks.length,
              ),
            ),
          ),
        );
      },
    );
  }
}


