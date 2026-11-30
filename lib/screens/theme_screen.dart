import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/app_settings.dart';

class ThemeScreen extends StatelessWidget {
  const ThemeScreen({super.key});

  static const Color darkBlue = Color(0xff2949A8);

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          settings.text('theme'),
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: ListView(
        children: [

          Container(
            padding: const EdgeInsets.all(20),
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xff1E1E1E)
                : const Color(0xffF5F6FA),

            child: Text(
              settings.text('choose_theme'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          RadioListTile<ThemeMode>(
            value: ThemeMode.light,
            groupValue: settings.themeMode,

            activeColor: darkBlue,

            title: Text(
              settings.text('light'),
              style: const TextStyle(
                fontSize: 17,
              ),
            ),

            onChanged: (value) {
              if (value != null) {
                settings.setTheme(value);
              }
            },
          ),

          RadioListTile<ThemeMode>(
            value: ThemeMode.dark,
            groupValue: settings.themeMode,

            activeColor: darkBlue,

            title: Text(
              settings.text('dark'),
              style: const TextStyle(
                fontSize: 17,
              ),
            ),

            onChanged: (value) {
              if (value != null) {
                settings.setTheme(value);
              }
            },
          ),
        ],
      ),
    );
  }
}