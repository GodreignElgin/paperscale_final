import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageHelper {
  static const String _sharedPrefKey = 'saved_calculations';
  static const String _fileName = 'saved_calculations.json';

  /// Get the local storage file path
  static Future<File> _getLocalFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_fileName');

  }

  /// Save Calculation to Shared Preferences and Local Storage
  static Future<void> saveCalculation(
      String clientName,
      String paperType,
      String length,
      String breadth,
      String gazette,
      String? totalLength,
      String? totalBreadth,
      String? totalWeight,
      ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> savedCalculations = prefs.getStringList(_sharedPrefKey) ?? [];

    // Debugging prints
    print("Saving - Client Name: $clientName");
    print("Saving - Paper Type: $paperType");
    print("Saving - Length: $length");
    print("Saving - Breadth: $breadth");
    print("Saving - Gazette: $gazette");
    print("Saving - Total Length: $totalLength");
    print("Saving - Total Breadth: $totalBreadth");
    print("Saving - Total Weight: $totalWeight");

    Map<String, dynamic> calculation = {
      "clientName": clientName,
      "paperType": paperType,
      "length": length.isNotEmpty ? length : "0",
      "breadth": breadth.isNotEmpty ? breadth : "0",
      "gazette": gazette.isNotEmpty ? gazette : "0",
      "totalLength": totalLength ?? "0",
      "totalBreadth": totalBreadth ?? "0",
      "totalWeight": totalWeight ?? "0",
    };

    savedCalculations.add(jsonEncode(calculation));

    // Save to Shared Preferences
    await prefs.setStringList(_sharedPrefKey, savedCalculations);

    // Save to Local Storage
    await _saveToFile(savedCalculations);
  }

  /// Load Saved Items from Local Storage First, Then Sync with Shared Preferences
  static Future<List<Map<String, dynamic>>> loadSavedItems() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> savedData = prefs.getStringList(_sharedPrefKey) ?? [];

    if (savedData.isEmpty) {
      print("SharedPreferences is empty, loading from local file...");
      savedData = await _loadFromFile();
      if (savedData.isNotEmpty) {
        print("Loaded from file and syncing with SharedPreferences...");
        await prefs.setStringList(_sharedPrefKey, savedData);
      }
    }

    print("Final Loaded Data: $savedData");

    return savedData.map((item) => jsonDecode(item) as Map<String, dynamic>).toList();
  }

  /// Delete Saved Item from Both Storages
  static Future<void> deleteSavedItem(int index) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> savedCalculations = prefs.getStringList(_sharedPrefKey) ?? [];

    if (index >= 0 && index < savedCalculations.length) {
      savedCalculations.removeAt(index);
      await prefs.setStringList(_sharedPrefKey, savedCalculations);
      await _saveToFile(savedCalculations);
    }
  }

  /// Update Calculation in Both Shared Preferences and Local Storage
  static Future<void> updateCalculation(
      int index,
      String clientName,
      String paperType,
      String length,
      String breadth,
      String gazette,
      String? totalLength,
      String? totalBreadth,
      String? totalWeight,
      ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> savedCalculations = prefs.getStringList(_sharedPrefKey) ?? [];
    List<Map<String, dynamic>> calculations = savedCalculations
        .map((item) => jsonDecode(item) as Map<String, dynamic>)
        .toList();

    if (index >= 0 && index < calculations.length) {
      calculations[index] = {
        "clientName": clientName,
        "paperType": paperType,
        "length": length.isNotEmpty ? length : "0",
        "breadth": breadth.isNotEmpty ? breadth : "0",
        "gazette": gazette.isNotEmpty ? gazette : "0",
        "totalLength": totalLength ?? "0",
        "totalBreadth": totalBreadth ?? "0",
        "totalWeight": totalWeight ?? "0",
      };

      savedCalculations = calculations.map((item) => jsonEncode(item)).toList();
      await prefs.setStringList(_sharedPrefKey, savedCalculations);
      await _saveToFile(savedCalculations);
    }
  }

  /// Save data to Local Storage (File)
  static Future<void> _saveToFile(List<String> data) async {
    try {
      File file = await _getLocalFile();
      await file.writeAsString(jsonEncode(data));
      String content = await file.readAsString();
      List<dynamic> jsonData = jsonDecode(content);
      print("📄 File Content: $jsonData");
      print("📂 File exists at: ${file.path}");
    } catch (e) {
      print('Error saving to file: $e');
    }
  }

  /// Load data from Local Storage (File)
  static Future<List<String>> _loadFromFile() async {
    try {
      File file = await _getLocalFile();
      if (!file.existsSync()) return [];
      String contents = await file.readAsString();
      List<dynamic> jsonData = jsonDecode(contents);
      return jsonData.cast<String>();
    } catch (e) {
      print('Error loading from file: $e');
      return [];
    }
  }
}
