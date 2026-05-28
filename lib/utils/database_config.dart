import 'dart:convert';
import 'package:http/http.dart' as http;

/// Cấu hình kết nối PostgreSQL Neon qua HTTP API
/// Sử dụng Neon Serverless HTTP endpoint thay vì TCP socket
/// để hoạt động trên mọi platform (web, mobile, desktop)
class DatabaseConfig {
  static final DatabaseConfig _instance = DatabaseConfig._();
  factory DatabaseConfig() => _instance;
  DatabaseConfig._();

  static const String _host =
      'ep-patient-tooth-aobmb3oa.c-2.ap-southeast-1.aws.neon.tech';
  static const String _database = 'neondb';
  static const String _username = 'neondb_owner';
  static const String _password = 'npg_V4Yhox5DERWt';

  /// Neon HTTP SQL endpoint
  String get _apiUrl => 'https://$_host/sql';

  /// Thực thi SQL query qua HTTP.
  /// Trả về danh sách Map cho SELECT.
  Future<List<Map<String, dynamic>>> execute(
    String query, [
    List<dynamic>? params,
  ]) async {
    final body = jsonEncode({'query': query, 'params': params ?? []});

    final response = await http.post(
      Uri.parse(_apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Neon-Connection-String':
            'postgresql://$_username:$_password@$_host/$_database?sslmode=require',
      },
      body: body,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Database error (${response.statusCode}): ${response.body}',
      );
    }

    final data = jsonDecode(response.body);

    // Neon trả về format: { "fields": [...], "rows": [[...], ...] }
    // hoặc { "rows": [...], "columns": [...] }
    if (data is Map) {
      final fields = data['fields'] as List<dynamic>?;
      final rows = data['rows'] as List<dynamic>?;

      if (fields != null && rows != null) {
        return rows.map((row) {
          if (row is Map) {
             return Map<String, dynamic>.from(row);
          } else if (row is List) {
             final columnNames = fields.map((f) => f['name'] as String).toList();
             final map = <String, dynamic>{};
             for (var i = 0; i < columnNames.length; i++) {
               map[columnNames[i]] = i < row.length ? row[i] : null;
             }
             return map;
          }
          return <String, dynamic>{};
        }).toList();
      }
    }

    return [];
  }

  /// Khởi tạo database: tạo bảng products nếu chưa tồn tại
  Future<void> initDatabase() async {
    await execute('''
      CREATE TABLE IF NOT EXISTS products (
        id SERIAL PRIMARY KEY,
        name VARCHAR(255) NOT NULL,
        description TEXT DEFAULT '',
        cost_price DOUBLE PRECISION NOT NULL DEFAULT 0,
        selling_price DOUBLE PRECISION NOT NULL DEFAULT 0
      )
    ''');
  }
}
