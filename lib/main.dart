import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'utils/database_config.dart';
import 'viewmodels/bill_viewmodel.dart';
import 'viewmodels/printer_viewmodel.dart';
import 'viewmodels/product_viewmodel.dart';
import 'views/main_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Khởi tạo database (tạo bảng nếu chưa có)
  try {
    await DatabaseConfig().initDatabase();
  } catch (e) {
    debugPrint('⚠️ Không thể kết nối database: $e');
  }

  runApp(const QuickBillApp());
}

class QuickBillApp extends StatelessWidget {
  const QuickBillApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BillViewModel()),
        ChangeNotifierProvider(create: (_) => PrinterViewModel()),
        ChangeNotifierProvider(create: (_) => ProductViewModel()),
      ],
      child: MaterialApp(
        title: 'QuickBill',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1565C0),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          fontFamily: 'Roboto',
          appBarTheme: const AppBarTheme(centerTitle: false, elevation: 0),
          cardTheme: CardThemeData(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            isDense: true,
          ),
        ),
        home: const MainShell(),
      ),
    );
  }
}
