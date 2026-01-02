import 'package:flutter/material.dart';
import '../widgets/workflow_list_widget.dart';
import '../widgets/workflow_fab_widget.dart';
import '../controllers/workflow_controller.dart';

class WorkflowHomePage extends StatefulWidget {
  const WorkflowHomePage({super.key});

  @override
  State<WorkflowHomePage> createState() => _WorkflowHomePageState();
}

class _WorkflowHomePageState extends State<WorkflowHomePage> {
  late final WorkflowController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WorkflowController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mobile Workflow'),
        elevation: 2,
      ),
      body: WorkflowListWidget(controller: _controller),
      floatingActionButton: WorkflowFabWidget(controller: _controller),
    );
  }
}

