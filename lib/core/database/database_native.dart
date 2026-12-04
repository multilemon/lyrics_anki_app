import 'dart:typed_data';

import 'package:sqlite3/common.dart';
import 'package:sqlite3/sqlite3.dart';

Future<CommonSqlite3> getSqlite3() async {
  return sqlite3;
}

Future<Uint8List> exportDatabase(CommonDatabase db) async {
  throw UnsupportedError(
    'Native SQLite export is not supported in this build.',
  );
}
