import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:goalmate/core/constants/app_styles.dart';
import 'package:goalmate/data/models/user_model.dart';
import 'package:goalmate/routes/route_names.dart';
import '../../../view_model/goal_view_model.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_texts.dart';
import '../../../core/constants/app_icons.dart';

class GoalListScreen extends StatefulWidget {
  const GoalListScreen({super.key});

  @override
  State<GoalListScreen> createState() => _GoalListScreenState();
}

class _GoalListScreenState extends State<GoalListScreen> {
  final GoalViewModel goalViewModel = Get.put(GoalViewModel());
  final TextEditingController _searchController = TextEditingController();
  String _filter = 'all';
  UserModel? user;

  @override
  void initState() {
    super.initState();
    _initUserAndGoals();
  }

  Future<void> _initUserAndGoals() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      Get.offAllNamed(RouteNames.login);
      return;
    }

    final fetchedUser = await _fetchUserFromFirestore(currentUser.uid);
    if (fetchedUser == null) {
      Get.offAllNamed(RouteNames.login);
      return;
    }

    setState(() => user = fetchedUser);
    await goalViewModel.fetchGoals();
  }

  Future<UserModel?> _fetchUserFromFirestore(String uid) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        data['uid'] = doc.id;
        return UserModel.fromMap(data);
      }
    } catch (e) {
      print("❌ Error fetching user: $e");
    }
    return null;
  }

  Future<bool> _showDeleteConfirmationDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Delete Goal'),
        content: const Text('Are you sure you want to delete this goal?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userInitial = user?.email.isNotEmpty == true ? user!.email[0].toUpperCase() : '?';

    return Scaffold(
      drawer: user != null ? _buildDrawer(theme, userInitial) : null,

      appBar: AppBar(

        title: Text(
          AppTexts.goalsTitle,
          style: AppStyles.headingStyle.copyWith(color: AppColors.text(context)),
        ),
        backgroundColor: theme.colorScheme.primary,
        centerTitle: true,
        actions: [
          if (user != null)
            Padding(
              padding: const EdgeInsets.only(right: AppSizes.s16),
              child: CircleAvatar(
                backgroundColor: AppColors.white,
                child: Text(
                  userInitial,
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : Obx(() => Column(
        children: [
          _buildTaskStatus(context),
          _buildFilterChips(),
          Padding(
            padding: const EdgeInsets.all(AppSizes.s16),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search goals...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),

              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(child: _buildGoalList()),
        ],
      )),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: theme.colorScheme.primary,
        onPressed: () => Get.toNamed(RouteNames.addEditGoal),
        label: const Row(
          children: [
            Icon(AppIcons.add, color: AppColors.white),
            // SizedBox(width: AppSizes.s4),

          ],
        ),
      ),
    );
  }

  Drawer _buildDrawer(ThemeData theme, String userInitial) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: theme.colorScheme.primary),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.background(context),
                  radius: 25,
                  child: Text(
                    userInitial,
                    style: TextStyle(
                      fontSize: 24,
                      color: AppColors.text(context),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.s12),
                Expanded(
                  child: Text(
                    user?.name ?? AppTexts.noEmail,
                    style: TextStyle(
                      color: AppColors.text(context),
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(AppIcons.profile),
            title: const Text(AppTexts.myProfile),
            onTap: () => Get.toNamed(RouteNames.profile),
          ),
          ListTile(
            leading: const Icon(AppIcons.settings),
            title: const Text(AppTexts.settings),
            onTap: () => Get.toNamed(RouteNames.settings),
          ),
          ListTile(
            leading: const Icon(AppIcons.logout),
            title: const Text(AppTexts.logout),
            onTap: () => Get.offAllNamed(RouteNames.login),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskStatus(BuildContext context) {
    final theme = Theme.of(context);
    final goals = goalViewModel.goals;
    int totalCount = goals.length;
    int inProgressCount = goals.where((g) => g.status == 'inprogress').length;
    int doneCount = goals.where((g) => g.status == 'complete').length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s20, vertical: AppSizes.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('My tasks', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSizes.s16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _statusBadge(Icons.access_time, 'All Tasks', '$totalCount tasks', Colors.pinkAccent),
              _statusBadge(Icons.sync, 'In Progress', '${totalCount - doneCount - inProgressCount} tasks', Colors.orangeAccent),
              _statusBadge(Icons.check_circle, 'Done', '$doneCount tasks', Colors.green),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(IconData icon, String title, String count, Color color) {
    return Column(
      children: [
        CircleAvatar(backgroundColor: color, child: Icon(icon, color: Colors.white)),
        const SizedBox(height: AppSizes.s8),
        Text(title),
        Text(count, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildFilterChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
      child: Wrap(
        spacing: 8,
        children: [
          _buildChip('all', 'All', Colors.grey),
          _buildChip('inprogress', 'In Progress', Colors.orange),
          _buildChip('complete', 'Completed', Colors.green),
        ],
      ),
    );
  }

  Widget _buildChip(String value, String label, Color color) {
    final isSelected = _filter == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: color.withOpacity(0.3),
      onSelected: (_) => setState(() => _filter = value),
      labelStyle: TextStyle(
        color: isSelected ? color : AppColors.text(context),
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildGoalList() {
    final goals = goalViewModel.goals;

    final filteredGoals = goals.where((goal) {
      final searchText = _searchController.text.toLowerCase();
      final matchesFilter = _filter == 'all' || goal.status.toLowerCase() == _filter;
      final matchesSearch = goal.title.toLowerCase().contains(searchText) ||
          goal.description.toLowerCase().contains(searchText);
      return matchesFilter && matchesSearch;
    }).toList();

    if (filteredGoals.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(AppIcons.empty, size: 72, color: AppColors.text(context).withOpacity(0.3)),
            const SizedBox(height: AppSizes.s12),
            Text(
              AppTexts.noGoalsFound,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.text(context).withOpacity(0.4),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: filteredGoals.length,
      padding: const EdgeInsets.all(AppSizes.s16),
      separatorBuilder: (_, __) => const SizedBox(height: AppSizes.s12),
      itemBuilder: (context, index) {
        final goal = filteredGoals[index];
        Color cardColor;
        switch (goal.status) {
          case 'complete':
            cardColor = Colors.green.shade100;
            break;
          case 'inprogress':
            cardColor = Colors.orange.shade100;
            break;
          default:
            cardColor = Colors.pink.shade100;
        }

        return InkWell(
          onTap: () => Get.toNamed(RouteNames.goalDetail, arguments: goal),
          child: Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(AppSizes.s12),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
              ],
            ),
            padding: const EdgeInsets.all(AppSizes.s16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(goal.title, style: TextStyle(
                        color: AppColors.textLight,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      ),
                      const SizedBox(height: AppSizes.s4),
                      Text(goal.description, style: TextStyle(
                        color: AppColors.grey,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () async {
                    final confirm = await _showDeleteConfirmationDialog(context);
                    if (confirm && goal.id != null) {
                      await goalViewModel.deleteGoal(goal.id!);
                    }
                  },
                ),
                Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black45),
              ],
            ),
          ),
        );
      },
    );
  }
}
