import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class PushNotificationPage extends StatelessWidget {
  const PushNotificationPage({
    super.key,
    required this.title,
    required this.body,
    required this.data,
  });

  final String? title;
  final String? body;
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text('notification_details'.tr())),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Icon(
            Icons.notifications_active_outlined,
            size: 48,
            color: colors.primary,
          ),
          const SizedBox(height: 16),
          if (title?.isNotEmpty == true)
            Text(
              title!,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
          if (body?.isNotEmpty == true) ...[
            const SizedBox(height: 12),
            Text(body!, textAlign: TextAlign.center),
          ],
          if (data.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              'notification_data'.tr(),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            SelectableText(const JsonEncoder.withIndent('  ').convert(data)),
          ],
        ],
      ),
    );
  }
}
