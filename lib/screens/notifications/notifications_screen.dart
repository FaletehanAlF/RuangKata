import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/notification_model.dart';
import '../../services/notification_service.dart';

final notificationServiceProvider =
    Provider<NotificationService>((ref) => NotificationService());

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  List<NotificationModel> _items = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = ref.read(authServiceProvider).currentUser;
    if (user == null) {
      setState(() {
        _isLoading = false;
        _error = 'Belum masuk.';
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final items =
          await ref.read(notificationServiceProvider).getNotifications(user.id);
      setState(() {
        _items = items;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _markAll() async {
    final user = ref.read(authServiceProvider).currentUser;
    if (user == null) return;
    await ref.read(notificationServiceProvider).markAllAsRead(user.id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          TextButton(
            onPressed: _markAll,
            child: const Text('Tandai semua'),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Gagal memuat: $_error'),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _load,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : _items.isEmpty
                  ? const Center(child: Text('Belum ada notifikasi.'))
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _items.length,
                        itemBuilder: (context, index) {
                          final n = _items[index];
                          return Card(
                            color: n.isRead ? null : AppColors.primaryLight.withValues(alpha: 0.1),
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              title: Text(n.title),
                              subtitle: Text(n.message),
                              trailing: n.isRead
                                  ? null
                                  : const Icon(Icons.circle, size: 10, color: AppColors.primary),
                              onTap: () async {
                                if (!n.isRead) {
                                  await ref
                                      .read(notificationServiceProvider)
                                      .markAsRead(n.id);
                                  await _load();
                                }
                              },
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
