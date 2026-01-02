import 'dart:convert';
import 'package:flutter/services.dart';
import '../../domain/models/workflow_item.dart';
import '../datasources/workflow_local_storage.dart';

class WorkflowRepository {
  final WorkflowLocalStorage _localStorage = WorkflowLocalStorage();

  Future<List<WorkflowItem>> getAllWorkflows() async {
    try {
      final workflowsJson = await _localStorage.getAllWorkflows();
      return workflowsJson
          .map((json) => WorkflowItem.fromJson(json))
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    } catch (e) {
      return [];
    }
  }

  Future<WorkflowItem?> getWorkflowById(String id) async {
    try {
      final workflows = await getAllWorkflows();
      return workflows.firstWhere((w) => w.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> saveWorkflow(WorkflowItem workflow) async {
    try {
      final workflows = await getAllWorkflows();
      final existingIndex = workflows.indexWhere((w) => w.id == workflow.id);

      if (existingIndex >= 0) {
        workflows[existingIndex] = workflow;
      } else {
        workflows.add(workflow);
      }

      await _localStorage.saveWorkflows(
        workflows.map((w) => w.toJson()).toList(),
      );
    } catch (e) {
      throw Exception('Failed to save workflow: $e');
    }
  }

  Future<void> deleteWorkflow(String id) async {
    try {
      final workflows = await getAllWorkflows();
      workflows.removeWhere((w) => w.id == id);
      await _localStorage.saveWorkflows(
        workflows.map((w) => w.toJson()).toList(),
      );
    } catch (e) {
      throw Exception('Failed to delete workflow: $e');
    }
  }
}

