import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:provider/provider.dart' hide Locator;

import '../../core/enums/screenshot_category.dart';
import '../../di/locator.dart';
import '../viewmodels/home_viewmodel.dart';
import '../viewmodels/category_viewmodel.dart';
import '../widgets/category_card.dart';
import '../widgets/no_permission_view.dart';
import '../widgets/scan_progress_widgets.dart';
import '../widgets/stats_banner.dart';
import 'category_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  bool _hasPermission = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _init() async {
    final ps = await PhotoManager.requestPermissionExtend();
    if (ps.isAuth || ps.hasAccess) {
      if (mounted) {
        setState(() => _hasPermission = true);
        context.read<HomeViewModel>().initialize();
      }
    } else {
      if (mounted) setState(() => _hasPermission = false);
    }
  }

  Future<void> _openCategory(ScreenshotCategory cat) async {
    final loc = Locator.instance;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => CategoryViewModel(
            getByCategory: loc.getScreenshotsByCategory,
            category: cat.displayName,
          )..loadScreenshots(),
          child: const CategoryView(),
        ),
      ),
    );
    if (mounted) context.read<HomeViewModel>().loadCounts();
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasPermission) {
      return Scaffold(body: NoPermissionView(onRetry: _init));
    }

    final vm = context.watch<HomeViewModel>();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: vm.refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // App bar
            SliverAppBar(
              expandedHeight: 120,
              floating: true,
              snap: true,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                title: Text(
                  'Screenshot\nOrganizer',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                    height: 1.2,
                  ),
                ),
              ),
              actions: [
                if (!vm.isScanning)
                  IconButton(
                    onPressed: vm.scanScreenshots,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                const SizedBox(width: 8),
              ],
            ),

            // Banner + section title
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    if (vm.isScanning)
                      ScanProgressWidget(
                          progress: vm.progress, status: vm.status)
                    else
                      StatsBanner(vm: vm),
                    const SizedBox(height: 20),
                    Text('Categories',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('Pull down to scan for new screenshots',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: Colors.grey)),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // Category grid
            vm.isLoaded
                ? SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.95,
                ),
                delegate: SliverChildBuilderDelegate(
                      (_, i) {
                    final cat = ScreenshotCategory.values[i];
                    return CategoryCard(
                      category: cat,
                      count: vm.countFor(cat),
                      onTap: () => _openCategory(cat),
                    );
                  },
                  childCount: ScreenshotCategory.values.length,
                ),
              ),
            )
                : const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}