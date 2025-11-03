
import 'package:flutter/foundation.dart';
import '../models/service_history_entry.dart';

class ServiceHistoryService extends ChangeNotifier {
  final List<ServiceHistoryEntry> _history = [];

  List<ServiceHistoryEntry> get history => List.unmodifiable(_history);

  List<ServiceHistoryEntry> get foodNeededHistory =>
      _history.where((entry) => entry.foodNeeded).toList();

  List<ServiceHistoryEntry> get foodNotNeededHistory =>
      _history.where((entry) => !entry.foodNeeded).toList();

  void addEntry(ServiceHistoryEntry entry) {
    _history.insert(0, entry); // Add at the beginning for most recent first
    notifyListeners();
  }

  void addMultipleEntries(List<ServiceHistoryEntry> entries) {
    for (var entry in entries) {
      _history.insert(0, entry);
    }
    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
    notifyListeners();
  }
}
