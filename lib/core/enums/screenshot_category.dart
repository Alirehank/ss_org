import 'package:flutter/material.dart';

enum ScreenshotCategory {
  payments(
    displayName: 'Payments',
    icon: Icons.account_balance_wallet_rounded,
    color: Color(0xFF00C853),
    keywords: [
      'payment', 'transaction', 'rs', 'paid', 'easypaisa',
      'jazzcash', 'bank', 'receipt', 'amount', 'credited',
      'debited', 'transfer', 'upi', 'wallet', 'balance', 'invoice',
    ],
  ),
  shopping(
    displayName: 'Shopping',
    icon: Icons.shopping_bag_rounded,
    color: Color(0xFFFF9100),
    keywords: [
      'order', 'delivery', 'tracking', 'shipped', 'daraz',
      'amazon', 'cart', 'purchase', 'flipkart', 'dispatched',
      'out for delivery', 'delivered',
    ],
  ),
  otp(
    displayName: 'OTP / Codes',
    icon: Icons.lock_rounded,
    color: Color(0xFFFF1744),
    keywords: [
      'otp', 'verification code', 'security code', 'one-time',
      'one time password', 'verify', 'pin code',
      'authentication code', '2fa', 'two factor',
    ],
  ),
  chats(
    displayName: 'Chats',
    icon: Icons.forum_rounded,
    color: Color(0xFF2979FF),
    keywords: [
      'message', 'chat', 'whatsapp', 'messenger', 'telegram',
      'inbox', 'sent', 'received', 'imessage', 'signal',
    ],
  ),
  others(
    displayName: 'Others',
    icon: Icons.folder_rounded,
    color: Color(0xFF78909C),
    keywords: [],
  );

  final String displayName;
  final IconData icon;
  final Color color;
  final List<String> keywords;

  const ScreenshotCategory({
    required this.displayName,
    required this.icon,
    required this.color,
    required this.keywords,
  });

  static ScreenshotCategory fromDisplayName(String name) {
    return ScreenshotCategory.values.firstWhere(
          (c) => c.displayName == name,
      orElse: () => ScreenshotCategory.others,
    );
  }

  static ScreenshotCategory categorize(String text) {
    if (text.isEmpty) return others;
    final lower = text.toLowerCase();
    for (final category in ScreenshotCategory.values) {
      if (category == others) continue;
      for (final keyword in category.keywords) {
        if (lower.contains(keyword.toLowerCase())) return category;
      }
    }
    return others;
  }
}