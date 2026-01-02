import 'dart:async';
import '../../domain/models/workflow_item.dart';
import '../../data/repositories/workflow_repository.dart';

class WorkflowController {
  final WorkflowRepository _repository = WorkflowRepository();
  final _workflowsController = StreamController<List<WorkflowItem>>.broadcast();
  List<WorkflowItem> _workflows = [];

  Stream<List<WorkflowItem>> get workflowsStream => _workflowsController.stream;

  Future<void> loadWorkflows() async {
    try {
      _workflows = await _repository.getAllWorkflows();
      _workflowsController.add(_workflows);
    } catch (e) {
      _workflowsController.addError(e);
    }
  }

  Future<void> createWorkflow({
    required String title,
    String description = '',
  }) async {
    try {
      final workflow = WorkflowItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        description: description,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _repository.saveWorkflow(workflow);
      await loadWorkflows();
    } catch (e) {
      _workflowsController.addError(e);
    }
  }

  Future<void> updateWorkflow(WorkflowItem workflow) async {
    try {
      final updatedWorkflow = workflow.copyWith(
        updatedAt: DateTime.now(),
      );
      await _repository.saveWorkflow(updatedWorkflow);
      await loadWorkflows();
    } catch (e) {
      _workflowsController.addError(e);
    }
  }

  Future<void> deleteWorkflow(String id) async {
    try {
      await _repository.deleteWorkflow(id);
      await loadWorkflows();
    } catch (e) {
      _workflowsController.addError(e);
    }
  }

  Future<void> toggleWorkflowStatus(String id) async {
    try {
      final workflow = _workflows.firstWhere((w) => w.id == id);
      final updatedWorkflow = workflow.copyWith(
        isActive: !workflow.isActive,
        updatedAt: DateTime.now(),
      );
      await _repository.saveWorkflow(updatedWorkflow);
      await loadWorkflows();
    } catch (e) {
      _workflowsController.addError(e);
    }
  }

  void dispose() {
    _workflowsController.close();
  }
}

