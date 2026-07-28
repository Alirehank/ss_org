import 'package:flutter/material.dart';
import 'package:mvp/presentation/widgets/detailed_action_button.dart';
import '../../domain/entities/screenshot_entity.dart';
import '../helpers/date_formatter.dart';
import '../helpers/screenshot_actions.dart';

class DetailBottomBar extends StatelessWidget {
  final ScreenshotEntity screenshot;
  final VoidCallback onShare;
  final VoidCallback onMove;
  final VoidCallback onDelete;

  const DetailBottomBar({
    super.key,
    required this.screenshot,
    required this.onShare,
    required this.onMove,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Colors.black.withOpacity(0.85),
            Colors.transparent,
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 40, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                DateFormatter.full(screenshot.dateScanned),
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              if (screenshot.extractedText.isNotEmpty)
                GestureDetector(
                  onTap: () => ScreenshotActions.showTextSheet(
                      context, screenshot.extractedText),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            screenshot.extractedText,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.open_in_full_rounded,
                            color: Colors.white.withOpacity(0.5),
                            size: 16),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  DetailActionButton(
                    icon: Icons.share_rounded,
                    label: 'Share',
                    onTap: onShare,
                  ),
                  const SizedBox(width: 10),
                  DetailActionButton(
                    icon: Icons.drive_file_move_rounded,
                    label: 'Move',
                    onTap: onMove,
                  ),
                  const SizedBox(width: 10),
                  DetailActionButton(
                    icon: Icons.delete_outline_rounded,
                    label: 'Delete',
                    onTap: onDelete,
                    isDestructive: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}