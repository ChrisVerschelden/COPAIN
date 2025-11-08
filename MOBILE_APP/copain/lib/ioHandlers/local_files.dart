import 'dart:core';

import 'package:path_provider/path_provider.dart';
import 'dart:io';


class LocalFilesManagement {
  LocalFilesManagement();

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> get _localAppDataFile async {
    final path = await _localPath;
    return File('$path/data.json');
  }

  Future<List<String>> listOfFiles(String rootPath) async {
    final path = '${await _localPath}/$rootPath';
    return Directory(path).listSync().map((item) => item.path).toList();
  }

  Future<File> writeAppData(data) async {
    final file = await _localAppDataFile;
    // Write the file
    return file.writeAsString(data);
  }

  Future<String> readAppData() async {
    try {
      final file = await _localAppDataFile;
      // Read the file
      final contents = await file.readAsString();

      return contents;
    } catch (e) {
      // If encountering an error, return 0
      return "no data";
    }
  }

  
}
  