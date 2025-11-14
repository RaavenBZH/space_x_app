import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:space_x_app/cubits/favorites_cubit.dart';
import 'package:space_x_app/models/launch.dart';

class ListLaunchWidget extends StatelessWidget {
  const ListLaunchWidget({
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
        color: Colors.blueGrey.shade900,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              launch.links.patch.small ?? '',
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Image.asset(
                'assets/images/no_image.png',
                width: 80,
                height: 80,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        launch.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    BlocBuilder<FavoritesCubit, FavoritesState>(
                      builder: (context, state) {
                        final isFav = state.ids.contains(launch.id);
                        return IconButton(
                          icon: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: Colors.white70,
                            size: 20,
                          ),
                          onPressed: () {
                            context.read<FavoritesCubit>().toggleFavorite(launch.id);
                          },
                        );
                      },
                    )
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  launch.details ?? "Aucun détail disponible.",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 13,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  "🕓 ${formatDate(launch.dateUtc)}",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
                Text(
                  launch.success == true
                      ? "✅ Succès"
                      : (launch.success == false
                      ? "❌ Échec"
                      : "⏳ À venir"),
                  style: TextStyle(
                    color: launch.success == true
                        ? Colors.greenAccent
                        : Colors.redAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}