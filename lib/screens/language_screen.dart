import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/app_settings.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  static const Color darkBlue = Color(0xff2949A8);

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();

    final languages = [
      {
        'code': 'id',
        'name': 'Indonesia',
      },
      {
        'code': 'en',
        'name': 'English',
      },
      {
        'code': 'ms',
        'name': 'Melayu (Malaysia)',
      },
      {
        'code': 'zh',
        'name': '中文 (中国)',
      },
      {
        'code': 'en_sg',
        'name': 'English (Singapore)',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          settings.text('language'),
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
              settings.text('choose_language'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          ...languages.map(
            (language) {
              final code = language['code']!;
              final name = language['name']!;

              return RadioListTile<String>(
                value: code,
                groupValue: settings.language,

                activeColor: darkBlue,

                title: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 17,
                  ),
                ),

                onChanged: (value) {
                  if (value != null) {
                    settings.setLanguage(value);
                  }
                },
              );
            },
          ),
        ],
      ),
    );
  }
}