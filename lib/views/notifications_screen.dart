import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/notification_service.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0A0306) : const Color(0xFFFFF5F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Notifications',
          style: GoogleFonts.spaceGrotesk(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all_rounded),
            onPressed: () {
              NotificationService.markAllAsRead();
              _showSnackBar('All notifications marked as read');
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: NotificationService.getUserNotifications(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final notifications = snapshot.data!;
          if (notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_off_rounded,
                    size: 60,
                    color: isDark ? Colors.grey[600] : Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No notifications yet',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notif = notifications[index];
              final isRead = notif['isRead'] ?? false;
              final type = notif['type'] ?? 'general';

              return _buildNotificationCard(
                notif: notif,
                isRead: isRead,
                type: type,
                isDark: isDark,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildNotificationCard({
    required Map<String, dynamic> notif,
    required bool isRead,
    required String type,
    required bool isDark,
  }) {
    IconData icon;
    Color color;

    switch (type) {
      case 'emergency':
        icon = Icons.sos_rounded;
        color = Colors.red;
        break;
      case 'trip':
        icon = Icons.share_location_rounded;
        color = Colors.blue;
        break;
      case 'safety':
        icon = Icons.warning_rounded;
        color = Colors.orange;
        break;
      default:
        icon = Icons.notifications_rounded;
        color = const Color(0xFFFF4A73);
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isRead
          ? isDark
              ? const Color(0xFF1A0B10)
              : Colors.white
          : isDark
              ? const Color(0xFF2A1A22)
              : const Color(0xFFFFF0F2),
      shape: const RoundedRectangleBorder(
          // borderRadius: BorderRadius.circular(12),
          // side: Border.all(
          //   color: isDark ? const Color(0xFFFF1493).withValues(alpha:0.15) : const Color(0xFFFFD1DC),
          //   width: isRead ? 0 : 1.5,
          // ),
          ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          notif['title'] ?? 'Notification',
          style: GoogleFonts.poppins(
            fontWeight: isRead ? FontWeight.w500 : FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          notif['body'] ?? '',
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!isRead)
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFFFF4A73),
                  shape: BoxShape.circle,
                ),
              ),
            const SizedBox(height: 4),
            Text(
              notif['timestamp']?.toDate().toLocal().toString().split(' ')[0] ??
                  '',
              style: GoogleFonts.poppins(
                fontSize: 9,
                color: isDark ? Colors.grey[500] : Colors.grey[400],
              ),
            ),
          ],
        ),
        onTap: () {
          if (!isRead) {
            NotificationService.markAsRead(notif['id']);
          }
          _showDetailDialog(notif);
        },
      ),
    );
  }

  void _showDetailDialog(Map<String, dynamic> notif) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          notif['title'] ?? 'Notification',
          style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              notif['body'] ?? '',
              style: GoogleFonts.poppins(fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              'Type: ${notif['type'] ?? 'General'}',
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
            ),
            Text(
              'Received: ${notif['timestamp']?.toDate().toLocal().toString() ?? 'Unknown'}',
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xFFFF4A73),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
