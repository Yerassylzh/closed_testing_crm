import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../database/database_helper.dart';
import '../models/developer_app.dart';

class TodayScreenshotsScreen extends StatefulWidget {
  const TodayScreenshotsScreen({super.key});

  @override
  State<TodayScreenshotsScreen> createState() => _TodayScreenshotsScreenState();
}

class _TodayScreenshotsScreenState extends State<TodayScreenshotsScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _groupedScreenshots = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPendingScreenshots();
  }

  Future<void> _loadPendingScreenshots() async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final data = await _dbHelper.getPendingScreenshotsGrouped(today);
    setState(() {
      _groupedScreenshots = data;
      _isLoading = false;
    });
  }

  Future<void> _markAllSentForDeveloper(int developerId) async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    // Get all pending mutual testing entries for this developer
    final pendingList = await _dbHelper.getMutualTestingForDeveloperWithPending(today, developerId);
    // Mark each as sent
    for (final mt in pendingList) {
      await _dbHelper.markScreenshotSent(mt.id!, today);
    }
    await _loadPendingScreenshots();
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  List<String> _splitConcat(String? value) {
    if (value == null || value.isEmpty) return [];
    return value.split(',');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_groupedScreenshots.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle,
              size: 64,
              color: Colors.green[300],
            ),
            const SizedBox(height: 16),
            const Text(
              'All caught up!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'No screenshots to send today',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPendingScreenshots,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _groupedScreenshots.length,
        itemBuilder: (context, index) {
          final item = _groupedScreenshots[index];
          final appNames = _splitConcat(item['app_names']);
          final appCount = appNames.length;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: Text(
                          item['developer_name'][0].toUpperCase(),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['developer_name'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'Testing $appCount of your app${appCount > 1 ? 's' : ''}',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chat_bubble_outline),
                        onPressed: () => _launchUrl(item['developer_chat_link']),
                        tooltip: 'Open chat',
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  // Show your apps they're testing
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Apps:',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...appNames.map((name) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.android, size: 16, color: Colors.grey),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                name,
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      )),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Show developer's apps
                  FutureBuilder<List<DeveloperApp>>(
                    future: _dbHelper.getDeveloperApps(item['developer_id']),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      final apps = snapshot.data!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Divider(height: 24),
                          Text(
                            'Their Apps (${apps.length}):',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...apps.map((app) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                const Icon(Icons.android, size: 16, color: Colors.grey),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    app.name,
                                    style: const TextStyle(fontWeight: FontWeight.w500),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.open_in_new, size: 18),
                                  onPressed: () => _launchUrl(app.link),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ),
                          )),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _markAllSentForDeveloper(item['developer_id']),
                      icon: const Icon(Icons.check),
                      label: const Text('Mark Screenshot Sent'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
