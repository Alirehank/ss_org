import 'package:flutter/material.dart';
import 'package:mvp/presentation/widgets/detailed_bottom_bar.dart';
import 'package:mvp/presentation/widgets/detailed_top_bar.dart';
import 'package:provider/provider.dart';

import '../../core/enums/screenshot_category.dart';
import '../helpers/screenshot_actions.dart';
import '../viewmodels/detail_viewmodel.dart';
import '../widgets/detail_page_item.dart';

class DetailView extends StatefulWidget {
  const DetailView({super.key});

  @override
  State<DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<DetailView> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    final vm = context.read<DetailViewModel>();
    _pageController = PageController(initialPage: vm.currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handleDelete(BuildContext context, DetailViewModel vm) {
    ScreenshotActions.confirmDelete(
      context,
      vm,
      onDeleted: () {
        if (vm.isEmpty) return;
        if (_pageController.hasClients) {
          _pageController.jumpToPage(vm.currentIndex);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DetailViewModel>();

    if (vm.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
      return const Scaffold(backgroundColor: Colors.black);
    }

    final ss = vm.currentScreenshot;
    final cat = ScreenshotCategory.fromDisplayName(ss.category);

    return Scaffold(
      backgroundColor: Colors.black,
      body: vm.isProcessing
          ? const Center(
          child: CircularProgressIndicator(color: Colors.white))
          : Stack(
        children: [
          // Swipeable images
          PageView.builder(
            controller: _pageController,
            itemCount: vm.totalCount,
            onPageChanged: vm.onPageChanged,
            itemBuilder: (_, index) {
              return DetailPageItem(
                imagePath: vm.screenshots[index].imagePath,
              );
            },
          ),

          // Swipe hint
          if (vm.totalCount > 1) _swipeHint(),

          // Top bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: DetailTopBar(
              category: cat,
              pageLabel: vm.pageLabel,
              onBack: () => Navigator.pop(context),
              onMore: () =>
                  ScreenshotActions.showOptionsSheet(context, vm),
            ),
          ),

          // Bottom bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: DetailBottomBar(
              screenshot: ss,
              onShare: () =>
                  ScreenshotActions.share(context, ss.imagePath),
              onMove: () =>
                  ScreenshotActions.showMoveDialog(context, vm),
              onDelete: () => _handleDelete(context, vm),
            ),
          ),
        ],
      ),
    );
  }

  Widget _swipeHint() {
    return Positioned(
      bottom: 160,
      left: 0,
      right: 0,
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 1.0, end: 0.0),
          duration: const Duration(seconds: 3),
          builder: (_, opacity, child) => Opacity(
            opacity: opacity,
            child: child,
          ),
          child: Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.swipe_rounded,
                    color: Colors.white70, size: 18),
                SizedBox(width: 8),
                Text(
                  'Swipe to browse',
                  style:
                  TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}