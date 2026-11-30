import 'package:flutter/material.dart';
import 'package:myportfolio_mobile/models/experience.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({super.key, required this.experience});
  final Experience experience;

  String _date(DateTime? value) => value == null
      ? 'Not set'
      : '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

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
          Text('Start date: ${_date(experience.startedAt)}'),
          Text('End date: ${_date(experience.endedAt)}'),
          Text('Duration: ${experience.duration ?? 0} months'),
          Text('ID: ${experience.id ?? 'Not available'}'),
          Text('Stars: ${experience.starCount}'),
          Text(
            'Starred by: ${experience.starredByNames.isEmpty ? 'Nobody' : experience.starredByNames}',
          ),
          Text('Starred by you: ${experience.isStarred ? 'Yes' : 'No'}'),
        ],
      ),
    ),
  );
}
