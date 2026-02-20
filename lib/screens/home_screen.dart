import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/task_model.dart';
import 'add_task_screen.dart';
import '../services/connectivity_service.dart';
import 'dart:io';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  List<Task> tasks = [];
  String wifiStatus = "";
  late AnimationController _fabController;

  // Theme colors
  static const Color bgColor = Color(0xFF0F1117);
  static const Color surfaceColor = Color(0xFF1A1D27);
  static const Color cardColor = Color(0xFF232637);
  static const Color accentColor = Color(0xFFFF6B35);
  static const Color accentSoft = Color(0xFFFF6B3520);
  static const Color textPrimary = Color(0xFFF0F2FF);
  static const Color textSecondary = Color(0xFF8B90A8);
  static const Color successColor = Color(0xFF4ADE80);
  static const Color dangerColor = Color(0xFFFF4757);

  @override
  void initState() {
    super.initState();
    loadTasks();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    ConnectivityService.connectivityStream.listen((status) {
      setState(() => wifiStatus = status);
    });
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  Future loadTasks() async {
    tasks = await DatabaseHelper.instance.getTasks();
    setState(() {});
  }

  int get completedCount => tasks.where((t) => t.isCompleted == 1).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            _buildProgressBar(),
            const SizedBox(height: 8),
            Expanded(
              child: tasks.isEmpty ? _buildEmptyState() : _buildTaskList(),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFAB(context),
    );
  }

  Widget _buildHeader() {
    final bool isOnline =
        wifiStatus.toLowerCase().contains('wifi') ||
        wifiStatus.toLowerCase().contains('online') ||
        wifiStatus.toLowerCase().contains('connected');

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "My Tasks",
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "${tasks.length} total · $completedCount done",
                  style: TextStyle(
                    fontSize: 14,
                    color: textSecondary,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
          _buildStatusChip(isOnline),
        ],
      ),
    );
  }

  Widget _buildStatusChip(bool isOnline) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isOnline
            ? successColor.withOpacity(0.15)
            : dangerColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isOnline
              ? successColor.withOpacity(0.4)
              : dangerColor.withOpacity(0.4),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: isOnline ? successColor : dangerColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: isOnline
                      ? successColor.withOpacity(0.6)
                      : dangerColor.withOpacity(0.6),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            wifiStatus.isEmpty ? "Checking..." : wifiStatus,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isOnline ? successColor : dangerColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    final double progress = tasks.isEmpty ? 0.0 : completedCount / tasks.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOut,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  backgroundColor: cardColor,
                  valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                  minHeight: 5,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: accentSoft,
              shape: BoxShape.circle,
              border: Border.all(
                color: accentColor.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: Icon(Icons.check_rounded, size: 36, color: accentColor),
          ),
          const SizedBox(height: 20),
          Text(
            "All clear!",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: textPrimary,
              fontFamily: 'Georgia',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Add a task to get started",
            style: TextStyle(fontSize: 14, color: textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: tasks.length,
      itemBuilder: (_, i) {
        final task = tasks[i];
        final bool done = task.isCompleted == 1;
        return _buildTaskCard(task, done, i);
      },
    );
  }

  Widget _buildTaskCard(Task task, bool done, int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: done ? cardColor.withOpacity(0.5) : cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: done
              ? Colors.white.withOpacity(0.04)
              : accentColor.withOpacity(0.12),
          width: 1,
        ),
        boxShadow: done
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {},
          splashColor: accentColor.withOpacity(0.05),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Image thumbnail
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: Image.file(
                      File(task.imagePath),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: surfaceColor,
                        child: Icon(
                          Icons.image_not_supported_rounded,
                          color: textSecondary,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Task info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: done ? textSecondary : textPrimary,
                          decoration: done ? TextDecoration.lineThrough : null,
                          decorationColor: textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (task.description.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          task.description,
                          style: TextStyle(fontSize: 12, color: textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (task.location.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              size: 12,
                              color: accentColor.withOpacity(0.8),
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                task.location,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: accentColor.withOpacity(0.8),
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                // Actions
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildCheckbox(task, done),
                    const SizedBox(height: 4),
                    _buildDeleteButton(task),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckbox(Task task, bool done) {
    return GestureDetector(
      onTap: () async {
        task.isCompleted = done ? 0 : 1;
        await DatabaseHelper.instance.updateTask(task);
        loadTasks();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: done ? successColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: done ? successColor : textSecondary.withOpacity(0.4),
            width: 1.8,
          ),
        ),
        child: done
            ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
            : null,
      ),
    );
  }

  Widget _buildDeleteButton(Task task) {
    return GestureDetector(
      onTap: () async {
        await DatabaseHelper.instance.deleteTask(task.id!);
        loadTasks();
      },
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: dangerColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.delete_outline_rounded, size: 16, color: dangerColor),
      ),
    );
  }

  Widget _buildFAB(BuildContext context) {
    return FloatingActionButton.extended(
      backgroundColor: accentColor,
      foregroundColor: Colors.white,
      elevation: 8,
      icon: const Icon(Icons.add_rounded, size: 22),
      label: const Text(
        "New Task",
        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      onPressed: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddTaskScreen()),
        );
        if (result == true) loadTasks();
      },
    );
  }
}
