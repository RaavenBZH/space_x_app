import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:space_x_app/cubits/favorites_cubit.dart';
import 'package:space_x_app/models/launch.dart';

class GridLaunchWidget extends StatelessWidget {
  const GridLaunchWidget({
    super.key,
    required this.launch,
    required this.onTap,
  });

  final Launch launch;
  final VoidCallback onTap;

  String formatDate(DateTime date) {
    final local = date.toLocal();
    return 'Le ${DateFormat('dd/MM/yyyy').format(local)} à ${DateFormat('HH:mm').format(local)}';
  }

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade800,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Center(
                  child: Image.network(
                    launch.links.patch.large ?? '',
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Image.asset(
                      'assets/images/no_image.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: BlocBuilder<FavoritesCubit, FavoritesState>(
                    builder: (context, state) {
                      final isFav = state.ids.contains(launch.id);
                      return IconButton(
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: Colors.white70,
                        ),
                        onPressed: () {
                          context.read<FavoritesCubit>().toggleFavorite(launch.id);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            launch.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 5),
          Text(
            formatDate(launch.dateUtc),
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          Text(
            launch.success == true
                ? "✅ Succès"
                : (launch.success == false ? "❌ Échec" : "⏳ À venir"),
            style: TextStyle(
              color: launch.success == true
                  ? Colors.greenAccent
                  : Colors.redAccent,
              fontSize: 12,
            ),
          ),
        ],
      ),
    ),
  );
}
