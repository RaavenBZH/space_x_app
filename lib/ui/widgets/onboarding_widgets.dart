import 'package:flutter/material.dart';

final List<Widget> onboardingWidgets = [
  const OnboardingCard(
    title: "Bienvenue sur SpaceX App 🚀",
    subtitle:
    "Explorez tous les lancements SpaceX — passés et futurs — en un clin d’œil.",
    icon: Icons.rocket_launch_rounded,
  ),
  const OnboardingCard(
    title: "Suivez chaque mission 🌍",
    subtitle:
    "Consultez les détails de chaque vol, les dates, les résultats et les patchs officiels.",
    icon: Icons.public,
  ),
  const OnboardingCard(
    title: "Ajoutez vos favoris 🤍",
    subtitle:
    "Marquez les lancements que vous aimez et retrouvez-les facilement plus tard.",
    icon: Icons.favorite,
  ),
];

class OnboardingCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const OnboardingCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(30.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 100),
          const SizedBox(height: 40),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white70,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
