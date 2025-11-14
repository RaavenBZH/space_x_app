import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:space_x_app/cubits/favorites_cubit.dart';
import 'package:space_x_app/cubits/launch_cubit.dart';
import 'package:space_x_app/models/launch.dart';
import 'package:space_x_app/services/launch_service.dart';
import 'package:space_x_app/ui/pages/launch_detail.page.dart';
import 'package:space_x_app/ui/widgets/grid_launch.widget.dart';
import 'package:space_x_app/ui/widgets/list_launch.widget.dart';
import 'package:space_x_app/ui/widgets/onboarding_widgets.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final firstLaunch = prefs.getBool('onboarding_done') != true;

  runApp(MyApp(showOnboarding: firstLaunch));
}

/// ======== APP ROOT ========

class MyApp extends StatelessWidget {
  final bool showOnboarding;
  const MyApp({super.key, required this.showOnboarding});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ViewModeCubit()),
        BlocProvider(create: (_) => LaunchCubit(LaunchService())),
        BlocProvider(create: (_) => FavoritesCubit()),
      ],
      child: MaterialApp(
        title: 'SpaceX App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: Colors.black,
        ),
        home: showOnboarding
            ? const OnboardingSection()
            : const LaunchHomePage(title: 'SpaceX Launches'),
      ),
    );
  }
}

/// ======== VIEW MODE CUBIT ========

enum ViewMode { list, grid }

class ViewModeCubit extends Cubit<ViewMode> {
  ViewModeCubit() : super(ViewMode.list);
  void toggle() => emit(state == ViewMode.list ? ViewMode.grid : ViewMode.list);
}

/// ======== ONBOARDING SECTION (widgets uniquement) ========

class OnboardingSection extends StatefulWidget {
  const OnboardingSection({super.key});

  @override
  State<OnboardingSection> createState() => _OnboardingSectionState();
}

class _OnboardingSectionState extends State<OnboardingSection> {
  final PageController _controller = PageController();
  int index = 0;

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LaunchHomePage(title: 'SpaceX Launches'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = onboardingWidgets; // importé depuis onboarding_widgets.dart

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: pages.length,
                onPageChanged: (i) => setState(() => index = i),
                itemBuilder: (_, i) => pages[i],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                pages.length,
                    (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.all(4),
                  width: i == index ? 12 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == index
                        ? Colors.white
                        : Colors.white.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: index == pages.length - 1
                  ? _finish
                  : () => _controller.nextPage(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOut,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                padding:
                const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
              ),
              child: Text(index == pages.length - 1 ? "Commencer 🚀" : "Suivant"),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

/// ======== HOME PAGE ========

class LaunchHomePage extends StatefulWidget {
  const LaunchHomePage({super.key, required this.title});
  final String title;

  @override
  State<LaunchHomePage> createState() => _LaunchHomePageState();
}

class _LaunchHomePageState extends State<LaunchHomePage> {
  bool showFavorites = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: LiquidAppBarWithFavorites(
        title: widget.title,
        showFavorites: showFavorites,
        onToggleFavorites: () {
          setState(() {
            showFavorites = !showFavorites;
          });
        },
      ),
      body: SafeArea(
        child: BlocBuilder<LaunchCubit, LaunchState>(
          builder: (context, state) {
            if (state is LaunchLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is LaunchError) {
              return Center(
                child: Text(
                  'Erreur : ${state.message}',
                  style: const TextStyle(color: Colors.redAccent),
                ),
              );
            } else if (state is LaunchLoaded) {
              final launches = state.launches;
              final favorites = context.watch<FavoritesCubit>().state.ids;

              final filtered = showFavorites
                  ? launches.where((l) => favorites.contains(l.id)).toList()
                  : launches;

              if (filtered.isEmpty) {
                return Center(
                  child: Text(
                    showFavorites
                        ? "Aucun favori enregistré 🤍"
                        : "Aucun lancement disponible",
                    style: const TextStyle(color: Colors.white70),
                  ),
                );
              }

              return BlocBuilder<ViewModeCubit, ViewMode>(
                builder: (context, mode) {
                  if (mode == ViewMode.list) {
                    return ListView.separated(
                      padding: const EdgeInsets.all(12),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => ListLaunchWidget(
                        launch: filtered[i],
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  LaunchDetailPage(launch: filtered[i]),
                            ),
                          );
                        },
                      ),
                    );
                  } else {
                    return GridView.builder(
                      padding: const EdgeInsets.all(12),
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (_, i) => GridLaunchWidget(
                        launch: filtered[i],
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  LaunchDetailPage(launch: filtered[i]),
                            ),
                          );
                        },
                      ),
                    );
                  }
                },
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}

/// ======== LIQUID APPBAR ========

class LiquidAppBarWithFavorites extends StatefulWidget
    implements PreferredSizeWidget {
  final String title;
  final bool showFavorites;
  final VoidCallback onToggleFavorites;

  const LiquidAppBarWithFavorites({
    super.key,
    required this.title,
    required this.showFavorites,
    required this.onToggleFavorites,
  });

  @override
  Size get preferredSize => const Size.fromHeight(65);

  @override
  State<LiquidAppBarWithFavorites> createState() =>
      _LiquidAppBarWithFavoritesState();
}

class _LiquidAppBarWithFavoritesState extends State<LiquidAppBarWithFavorites>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
    AnimationController(vsync: this, duration: const Duration(seconds: 12))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return ClipRRect(
          child: Stack(
            children: [
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(color: Colors.transparent),
              ),
              Container(color: Colors.black.withOpacity(0.25)),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.blue.withOpacity(0.15 + 0.05 * t),
                      Colors.purple.withOpacity(0.15 + 0.05 * (1 - t)),
                      Colors.cyan.withOpacity(0.10),
                    ],
                  ),
                ),
              ),
              AppBar(
                elevation: 0,
                backgroundColor: Colors.transparent,
                leading: BlocBuilder<ViewModeCubit, ViewMode>(
                  builder: (context, mode) => IconButton(
                    tooltip: 'Changer la disposition',
                    icon: Icon(
                      mode == ViewMode.list
                          ? Icons.grid_view_rounded
                          : Icons.view_list_rounded,
                      color: Colors.white,
                    ),
                    onPressed: () =>
                        context.read<ViewModeCubit>().toggle(),
                  ),
                ),
                title: Text(
                  widget.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
                centerTitle: true,
                actions: [
                  IconButton(
                    tooltip: 'Afficher les favoris',
                    icon: Icon(
                      widget.showFavorites
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: Colors.white,
                    ),
                    onPressed: widget.onToggleFavorites,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
