import 'package:flutter/material.dart';

const hijauTua = Color(0xFF163F29);
const hijauMuda = Color(0xFFA8F695);
const krem = Color(0xFFF9FAF5);
const teksUtama = Color(0xFF091F16);
const teksRedup = Color(0xFF52645A);
const garis = Color(0xFFDCE3D8);

ThemeData buatTema() {
    final dasar = ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
            seedColor: hijauTua,
            primary: hijauTua,
            surface: krem,
        ),
        scaffoldBackgroundColor: krem,
    );
    final border = OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: garis),
    );
    final bentuk = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));

    return dasar.copyWith(
        textTheme: dasar.textTheme.apply(
            bodyColor: teksUtama,
            displayColor: teksUtama,
        ),
        appBarTheme: const AppBarTheme(
            backgroundColor: krem,
            foregroundColor: teksUtama,
            elevation: 0,
            scrolledUnderElevation: 0,
            centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: border,
            enabledBorder: border,
            focusedBorder: border.copyWith(
                borderSide: const BorderSide(color: hijauTua, width: 1.5),
            ),
            hintStyle: TextStyle(color: teksRedup.withValues(alpha: 0.6)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
                backgroundColor: hijauTua,
                foregroundColor: Colors.white,
                minimumSize: const Size(64, 48),
                shape: bentuk,
                textStyle: const TextStyle(fontWeight: FontWeight.w600),
            ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: teksUtama,
                minimumSize: const Size(64, 48),
                side: const BorderSide(color: garis),
                shape: bentuk,
                textStyle: const TextStyle(fontWeight: FontWeight.w600),
            ),
        ),
        textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(foregroundColor: hijauTua),
        ),
        cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: garis),
            ),
        ),
        chipTheme: ChipThemeData(
            backgroundColor: Colors.white,
            selectedColor: hijauMuda,
            side: const BorderSide(color: garis),
            shape: const StadiumBorder(),
            labelStyle: const TextStyle(fontWeight: FontWeight.w600, color: teksUtama),
        ),
        navigationBarTheme: const NavigationBarThemeData(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            indicatorColor: hijauMuda,
        ),
    );
}
