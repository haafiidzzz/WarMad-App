import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/cart_provider.dart';
import 'providers/category_provider.dart';
import 'providers/product_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/transaction_provider.dart';
import 'screens/dashboard_screen.dart';

void main() {
  runApp(const KasirWarungApp());
}

/// Helper pengganti GoogleFonts.poppins(...), memakai font Poppins
/// yang sudah dibundel lokal lewat pubspec.yaml (assets/fonts/).
/// Tidak butuh koneksi internet, jadi tampilan konsisten di semua device.
TextStyle _poppins({
  double? fontSize,
  FontWeight? fontWeight,
  double? height,
  Color? color,
}) {
  return TextStyle(
    fontFamily: 'Poppins',
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: height,
    color: color,
  );
}

class KasirWarungApp extends StatelessWidget {
  const KasirWarungApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32));

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: MaterialApp(
        title: 'Kasir Warung',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: colorScheme,
          scaffoldBackgroundColor: colorScheme.surface,
          visualDensity: VisualDensity.comfortable,
          iconTheme: const IconThemeData(size: 28),
          fontFamily: 'Poppins',
          textTheme: TextTheme(
            bodyLarge: _poppins(fontSize: 18, height: 1.4),
            bodyMedium: _poppins(fontSize: 16, height: 1.4),
            bodySmall: _poppins(fontSize: 14, height: 1.3),
            titleLarge: _poppins(fontSize: 24, fontWeight: FontWeight.w700),
            titleMedium: _poppins(fontSize: 18, fontWeight: FontWeight.w600),
            titleSmall: _poppins(fontSize: 16, fontWeight: FontWeight.w600),
            labelLarge: _poppins(fontSize: 16, fontWeight: FontWeight.w600),
          ).apply(
            bodyColor: colorScheme.onSurface,
            displayColor: colorScheme.onSurface,
          ),
          appBarTheme: AppBarTheme(
            backgroundColor: colorScheme.surface,
            foregroundColor: colorScheme.onSurface,
            elevation: 0,
            scrolledUnderElevation: 2,
            centerTitle: false,
            toolbarHeight: 64,
            titleTextStyle: _poppins(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          cardTheme: CardThemeData(
            elevation: 0,
            color: colorScheme.surfaceContainerLow,
            margin: const EdgeInsets.symmetric(vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.outlineVariant, width: 1.2),
            ),
          ),
          listTileTheme: ListTileThemeData(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            minVerticalPadding: 14,
            titleTextStyle: _poppins(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
            subtitleTextStyle: _poppins(fontSize: 15, color: colorScheme.onSurfaceVariant),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              minimumSize: const Size(64, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              textStyle: _poppins(fontSize: 17, fontWeight: FontWeight.w600),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(64, 52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              textStyle: _poppins(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              minimumSize: const Size(64, 48),
              textStyle: _poppins(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          floatingActionButtonTheme: FloatingActionButtonThemeData(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            extendedTextStyle: _poppins(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            labelStyle: _poppins(fontSize: 16),
            hintStyle: _poppins(fontSize: 16, color: colorScheme.onSurfaceVariant),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          snackBarTheme: SnackBarThemeData(
            contentTextStyle: _poppins(fontSize: 15, color: colorScheme.onInverseSurface),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        home: const DashboardScreen(),
      ),
    );
  }
}