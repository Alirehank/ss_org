import 'dart:io';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/enums/screenshot_category.dart';
import '../viewmodels/detail_viewmodel.dart';

class ScreenshotActions {
  ScreenshotActions._();

  /// Share the screenshot image file.
  static Future<void> share(BuildContext context, String path) async {
    try {
      if (await File(path).exists()) {
        await Share.shareXFiles(
          [XFile(path)],
          text: 'Shared from Screenshot Organizer',
        );
      } else {
        _snack(context, 'Image file not found');
      }
    } catch (e) {
      _snack(context, 'Share failed: $e');
    }
  }

  /// Show delete confirmation dialog.
  static void confirmDelete(
      BuildContext context,
      DetailViewModel vm, {
        VoidCallback? onDeleted,
      }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.delete_rounded,
              color: Colors.red, size: 32),
        ),
        title: const Text('Delete Screenshot?'),
        content: const Text(
          'This removes it from the organizer.\n'
              'The original image stays on your device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await vm.deleteScreenshot();
              if (context.mounted) {
                if (ok) {
                  _snack(context, 'Screenshot removed');
                  onDeleted?.call();
                } else {
                  _snack(context, 'Delete failed');
                }
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  /// Show category picker dialog.
  static void showMoveDialog(BuildContext context, DetailViewModel vm) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Move to Category'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.separated(
            shrinkWrap: true,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemCount: ScreenshotCategory.values.length,
            itemBuilder: (_, i) {
              final cat = ScreenshotCategory.values[i];
              final isCurrent =
                  cat.displayName == vm.currentScreenshot.category;

              return ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: cat.color.withOpacity(isCurrent ? 0.2 : 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(cat.icon,
                      color: isCurrent ? cat.color : Colors.grey, size: 20),
                ),
                title: Text(
                  cat.displayName,
                  style: TextStyle(
                    fontWeight:
                    isCurrent ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                trailing: isCurrent
                    ? Icon(Icons.check_circle_rounded, color: cat.color)
                    : const Icon(Icons.chevron_right, color: Colors.grey),
                onTap: isCurrent
                    ? null
                    : () async {
                  Navigator.pop(ctx);
                  final ok =
                  await vm.moveToCategory(cat.displayName);
                  if (context.mounted) {
                    if (ok) {
                      Navigator.pop(context);
                      _snack(
                          context, 'Moved to ${cat.displayName}');
                    } else {
                      _snack(context, 'Move failed');
                    }
                  }
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
        ],
      ),
    );
  }

  /// Show bottom sheet with all options.
  static void showOptionsSheet(BuildContext context, DetailViewModel vm) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _sheetHandle(),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.share_rounded),
                title: const Text('Share'),
                onTap: () {
                  Navigator.pop(ctx);
                  share(context, vm.currentScreenshot.imagePath);
                },
              ),
              ListTile(
                leading: const Icon(Icons.drive_file_move_rounded),
                title: const Text('Move to category'),
                onTap: () {
                  Navigator.pop(ctx);
                  showMoveDialog(context, vm);
                },
              ),
              ListTile(
                leading: const Icon(Icons.text_snippet_rounded),
                title: const Text('View extracted text'),
                onTap: () {
                  Navigator.pop(ctx);
                  showTextSheet(
                      context, vm.currentScreenshot.extractedText);
                },
              ),
              ListTile(
                leading:
                const Icon(Icons.delete_rounded, color: Colors.red),
                title: const Text('Delete',
                    style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(ctx);
                  confirmDelete(context, vm);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Show extracted text in a draggable bottom sheet.
  static void showTextSheet(BuildContext context, String text) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.5,
        maxChildSize: 0.9,
        builder: (_, controller) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: _sheetHandle()),
              const SizedBox(height: 16),
              const Text(
                'Extracted Text',
                style:
                TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  controller: controller,
                  child: SelectableText(
                    text.isEmpty
                        ? 'No text could be extracted.'
                        : text,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: text.isEmpty ? Colors.grey : null,
                      fontStyle: text.isEmpty
                          ? FontStyle.italic
                          : FontStyle.normal,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _sheetHandle() {
    return Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  static void _snack(BuildContext context, String msg) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }
}