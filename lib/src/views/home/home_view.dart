import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:todo/src/controllers/home_controller/add_task_controller/add_task_controller.dart';
import 'package:todo/src/controllers/home_controller/fetch_task_controller/fetch_task_controller.dart';
import 'package:todo/src/controllers/home_controller/home_controller.dart';
import 'package:todo/src/resources/app_utils/app_utils.dart';
import 'package:todo/src/routes/app_routes.dart';
import 'package:todo/src/views/home/widgets/add_task_bottom_sheet.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with TickerProviderStateMixin {
  final HomeController homeController = Get.find<HomeController>();
  final FetchTaskController fetchTaskController =
      Get.find<FetchTaskController>();
  final AddTaskController addTaskController = Get.find<AddTaskController>();

  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;

  late AnimationController _waveController;
  late Animation<double> _waveAnimation;

  String userName = '';

  @override
  void initState() {
    super.initState();
    _initializeAnimation();
    _fetchUserName();
  }

  void _initializeAnimation() {
    _waveController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _waveAnimation = Tween<double>(begin: 0.0, end: 0.4).animate(
      CurvedAnimation(parent: _waveController, curve: Curves.elasticInOut),
    );

    // Start the waving animation
    _startWavingAnimation();
  }

  void _startWavingAnimation() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _waveController.repeat(reverse: true);
      }
    });
  }

  @override
  void dispose() {
    _waveController.stop();
    _waveController.dispose();
    super.dispose();
  }

  Future<void> _fetchUserName() async {
    try {
      final uid = firebaseAuth.currentUser?.uid;
      if (uid != null) {
        final snapshot = await FirebaseDatabase.instance
            .ref('users/$uid')
            .get();
        if (snapshot.exists && mounted) {
          final data = snapshot.value as Map;
          setState(() {
            userName = data['name'] ?? '';
          });
        }
      }
    } catch (e) {
      // Handle error silently
    }
  }

  String _getFirstName(String fullName) {
    if (fullName.isEmpty) return '';
    return fullName.split(' ').first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              Container(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              userName.isNotEmpty
                                  ? 'Hello ${_getFirstName(userName)}!'
                                  : 'Hello!',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.6),
                                    fontWeight: FontWeight.w400,
                                  ),
                            ),
                            const SizedBox(width: 8),
                            AnimatedBuilder(
                              animation: _waveAnimation,
                              builder: (context, child) {
                                return Transform.rotate(
                                  angle: _waveAnimation.value,
                                  child: Text(
                                    '👋',
                                    style: TextStyle(fontSize: 20),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'My Tasks',
                          style: Theme.of(context).textTheme.headlineLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 32,
                              ),
                        ),
                      ],
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Theme.of(
                              context,
                            ).shadowColor.withValues(alpha: 0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        onPressed: () {
                          Get.toNamed(AppRoutes.profile);
                        },
                        icon: Icon(
                          Icons.person_outline_rounded,
                          size: 28,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        padding: const EdgeInsets.all(12),
                      ),
                    ),
                  ],
                ),
              ),
              // Tasks Section
              Expanded(
                child: Obx(() {
                  if (fetchTaskController.items.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(32),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest
                                  .withValues(alpha: 0.3),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.task_alt_outlined,
                              size: 64,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'No tasks yet',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).colorScheme.onSurface
                                      .withValues(alpha: 0.8),
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap the + button to add your first task',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface
                                      .withValues(alpha: 0.6),
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: fetchTaskController.items.length,
                    itemBuilder: (context, index) {
                      final task = fetchTaskController.items[index];
                      final isCompleted = task['isComplete'] ?? false;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer
                              .withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Theme.of(
                              context,
                            ).colorScheme.outline.withValues(alpha: 0.1),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(
                                context,
                              ).shadowColor.withValues(alpha: 0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              // Custom Checkbox
                              GestureDetector(
                                onTap: () {
                                  final id = task['id'].toString();
                                  final uid = firebaseAuth.currentUser!.uid;

                                  FirebaseDatabase.instance
                                      .ref('users/$uid/tasks')
                                      .child(id)
                                      .update({
                                        'isComplete': !isCompleted,
                                        'status': !isCompleted
                                            ? 'Completed'
                                            : 'Pending',
                                      });
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: isCompleted
                                        ? const Color(0xFF4CAF50)
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: isCompleted
                                          ? const Color(0xFF4CAF50)
                                          : Theme.of(context)
                                                .colorScheme
                                                .outline
                                                .withValues(alpha: 0.3),
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: isCompleted
                                      ? const Icon(
                                          Icons.check,
                                          size: 16,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Task Content
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      task['task'] ?? '',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        decoration: isCompleted
                                            ? TextDecoration.lineThrough
                                            : TextDecoration.none,
                                        color: isCompleted
                                            ? Theme.of(context)
                                                  .colorScheme
                                                  .onSurface
                                                  .withValues(alpha: 0.4)
                                            : Theme.of(
                                                context,
                                              ).colorScheme.onSurface,
                                      ),
                                    ),
                                    if (task['desc'] != null &&
                                        task['desc'].toString().isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        task['desc'],
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: isCompleted
                                              ? Theme.of(context)
                                                    .colorScheme
                                                    .onSurface
                                                    .withValues(alpha: 0.4)
                                              : Theme.of(context)
                                                    .colorScheme
                                                    .onSurface
                                                    .withValues(alpha: 0.7),
                                          decoration: isCompleted
                                              ? TextDecoration.lineThrough
                                              : TextDecoration.none,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isCompleted
                                            ? const Color(
                                                0xFF4CAF50,
                                              ).withValues(alpha: 0.1)
                                            : const Color(
                                                0xFFFFA726,
                                              ).withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        task['status'] ?? 'Pending',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: isCompleted
                                              ? const Color(0xFF4CAF50)
                                              : const Color(0xFFFFA726),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Delete Button
                              GestureDetector(
                                onTap: () {
                                  final id = task['id'].toString();
                                  final uid = firebaseAuth.currentUser!.uid;

                                  FirebaseDatabase.instance
                                      .ref('users/$uid/tasks')
                                      .child(id)
                                      .remove();

                                  AppUtils.isSuccessSnackbar(
                                    'Success',
                                    'Task Deleted',
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .errorContainer
                                        .withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.delete_outline,
                                    size: 20,
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () {
            Get.bottomSheet(const AddTaskBottomSheet());
          },
          backgroundColor: Theme.of(context).colorScheme.primary,
          elevation: 0,
          child: Icon(
            Icons.add,
            color: Theme.of(context).colorScheme.onPrimary,
            size: 28,
          ),
        ),
      ),
    );
  }
}
