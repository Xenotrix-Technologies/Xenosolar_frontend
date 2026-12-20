import 'dart:convert';
import 'dart:io';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:universal_html/html.dart' as html;

String? filePath;
List<Map<String, dynamic>> jsonData = [];

Future<List<Map<String, dynamic>>> pickAndLoadExcelFile() async {
  FilePickerResult? result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: ['xlsx'],
  );

  if (result != null) {
    var file = result.files.single;
    Uint8List? bytes = file.bytes;

    if (bytes == null && file.path != null && !kIsWeb) {
      final File localFile = File(file.path!);
      bytes = await localFile.readAsBytes();
    }

    if (bytes != null) {
      if (kIsWeb) {
        return _decodeAndProcessExcel(bytes);
      } else {
        return await compute(_decodeAndProcessExcel, bytes);
      }
    }
  }
  return [];
}

List<Map<String, dynamic>> _decodeAndProcessExcel(Uint8List bytes) {
  var excel = Excel.decodeBytes(bytes);

  if (excel.sheets.isNotEmpty) {
    var sheet = excel.sheets.values.first;
    return processSheet(sheet);
  }
  return [];
}

List<Map<String, dynamic>> processSheet(Sheet sheet) {
  List<Map<String, dynamic>> data = [];
  if (sheet.rows.isEmpty) return data;
  var headerRow = sheet.rows[0];

  var customKeys = {
    'Name': 'Name',
    'Mobile': 'Mobile',
  };

  var rows = sheet.rows;
  if (rows.length <= 1) return data;

  for (var i = 1; i < rows.length; i++) {
    var row = rows[i];
    Map<String, dynamic> rowData = {};

    bool isEmptyRow = true;

    for (var j = 0; j < headerRow.length; j++) {
      if (j >= row.length) break;
      var header = cleanHeader(headerRow[j]?.value?.toString() ?? "");
      var value = row[j]?.value;

      if (header.isNotEmpty) {
        var customKey = customKeys[header] ?? header;
        var convertedValue = _convertCellValueToString(value);
        rowData[customKey] = convertedValue;

        if (convertedValue != null && convertedValue.isNotEmpty) {
          isEmptyRow = false;
        }
      }
    }

    if (!isEmptyRow) {
      data.add(rowData);
    }
  }

  jsonData = data;
  return jsonData;
}

String cleanHeader(String header) {
  String cleanedHeader = header.trim().replaceAll(RegExp(r'\u00A0'), '');
  return cleanedHeader;
}

dynamic _convertCellValueToString(dynamic value) {
  if (value is String) {
    return value;
  } else if (value is int) {
    return value.toString();
  } else if (value is double) {
    return value.toString();
  } else if (value is DateTime) {
    return value.toIso8601String();
  } else if (value is num) {
    return value.toString();
  } else if (value == null) {
    return "";
  }
  String stringValue = value.toString();
  if (stringValue.endsWith('.0')) {
    return stringValue.substring(0, stringValue.length - 2);
  }
  return stringValue;
}

Future<void> exportToExcel({
  required List<String> headers,
  required List<Map<String, dynamic>> data,
  required String fileName,
}) async {
  try {
    final excel = Excel.createExcel();
    final sheet = excel['Sheet1'];

    for (int i = 0; i < headers.length; i++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
        ..value = TextCellValue(headers[i])
        ..cellStyle = CellStyle(
          bold: true,
          horizontalAlign: HorizontalAlign.Center,
        );
    }

    for (int rowIndex = 0; rowIndex < data.length; rowIndex++) {
      final rowData = data[rowIndex];
      for (int colIndex = 0; colIndex < headers.length; colIndex++) {
        final header = headers[colIndex];
        final cellValue = rowData[header]?.toString() ?? '';
        sheet
            .cell(CellIndex.indexByColumnRow(
                columnIndex: colIndex, rowIndex: rowIndex + 1))
            .value = TextCellValue(cellValue);
      }
    }

    for (int i = 0; i < headers.length; i++) {
      sheet.setColumnAutoFit(i);
    }

    final safeFileName =
        fileName.endsWith('.xlsx') ? fileName : '$fileName.xlsx';

    final bytes = excel.encode();
    if (bytes == null) {
      throw 'Failed to encode Excel file';
    }

    if (kIsWeb) {
      final base64 = base64Encode(bytes);
      final dataUri =
          'data:application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;base64,$base64';

      final anchor = html.AnchorElement(href: dataUri)
        ..setAttribute('download', safeFileName)
        ..setAttribute('style', 'display: none');

      html.document.body?.append(anchor);
      anchor.click();
      anchor.remove();

      print('Excel file download initiated in web browser (data URI method)');
      return;
    }

    Directory? directory;
    if (Platform.isAndroid) {
      directory = await getExternalStorageDirectory();
      directory ??= Directory('/storage/emulated/0/Download');
    } else if (Platform.isIOS) {
      directory = await getApplicationDocumentsDirectory();
    } else {
      throw 'Platform not supported';
    }

    final filePath = '${directory.path}/$safeFileName';
    final file = File(filePath);
    await file.writeAsBytes(bytes);

    print('Excel file exported successfully: $filePath');
  } catch (e) {
    print('Error exporting to Excel: $e');
    rethrow;
  }
}

Future<void> saveBytesAsExcel({
  required List<int> bytes,
  required String fileName,
}) async {
  try {
    final safeFileName =
        fileName.endsWith('.xlsx') ? fileName : '$fileName.xlsx';

    if (kIsWeb) {
      final base64 = base64Encode(bytes);
      final dataUri =
          'data:application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;base64,$base64';

      final anchor = html.AnchorElement(href: dataUri)
        ..setAttribute('download', safeFileName)
        ..setAttribute('style', 'display: none');

      html.document.body?.append(anchor);
      anchor.click();
      anchor.remove();

      print('Excel file download initiated in web browser (data URI method)');
      return;
    }

    Directory? directory;
    if (Platform.isAndroid) {
      directory = await getExternalStorageDirectory();
      directory ??= Directory('/storage/emulated/0/Download');
    } else if (Platform.isIOS) {
      directory = await getApplicationDocumentsDirectory();
    } else {
      throw 'Platform not supported';
    }

    final filePath = '${directory.path}/$safeFileName';
    final file = File(filePath);
    await file.writeAsBytes(bytes);

    print('Excel file saved successfully: $filePath');
  } catch (e) {
    print('Error saving raw Excel bytes: $e');
    rethrow;
  }
}
