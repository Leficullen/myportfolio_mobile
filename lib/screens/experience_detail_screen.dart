import 'package:flutter/material.dart';
import 'package:myportfolio_mobile/models/experience.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({super.key, required this.experience});
  final Experience experience;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(experience.title)),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (experience.thumbnail != null && experience.thumbnail!.isNotEmpty)
            Image.network(
              experience.thumbnail!,
              errorBuilder: (_, _, _) => const Text('Image unavailable'),
            ),
          Text(
            experience.title,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Text(experience.description),
          const SizedBox(height: 12),
          Text(
            'Category: ${experience.categoryDisplay ?? experience.category}',
          ),
          Text('Status: ${experience.ongoing ? 'Ongoing' : 'Completed'}'),
        ],
      ),
    ),
  );
}
