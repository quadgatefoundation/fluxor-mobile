import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WorkflowLocalStorage {
  static const String _workflowsKey = 'workflows';

  Future<List<Map<String, dynamic>>> getAllWorkflows() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final workflowsJson = prefs.getString(_workflowsKey);

      if (workflowsJson == null || workflowsJson.isEmpty) {
        return [];
      }

      final List<dynamic> decoded = jsonDecode(workflowsJson);
      return decoded.cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('Error loading workflows: $e');
      return [];
    }
  }

  Future<void> saveWorkflows(List<Map<String, dynamic>> workflows) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final workflowsJson = jsonEncode(workflows);
      await prefs.setString(_workflowsKey, workflowsJson);
    } catch (e) {
      debugPrint('Error saving workflows: $e');
      throw Exception('Failed to save workflows: $e');
    }
  }
}

