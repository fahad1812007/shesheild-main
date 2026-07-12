import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../services/user_service.dart';

class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  String _searchQuery = '';
  String _filterType = 'All';

  // ✅ Gold color constant
  static const Color goldColor = Color(0xFFFFD700);

  @override
  Widget build(BuildContext context) {
    final userService = ref.read(userServiceProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          // ✅ Search Bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white10 : Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark ? Colors.white24 : Colors.grey[300]!,
                      ),
                    ),
                    child: TextField(
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                      ),
                      onChanged: (value) =>
                          setState(() => _searchQuery = value.toLowerCase()),
                      decoration: InputDecoration(
                        hintText: 'Search users...',
                        hintStyle: TextStyle(
                          color: isDark ? Colors.white54 : Colors.grey[600],
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: isDark ? Colors.white54 : Colors.grey[600],
                        ),
                        border: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white10 : Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? Colors.white24 : Colors.grey[300]!,
                    ),
                  ),
                  child: DropdownButton<String>(
                    value: _filterType,
                    dropdownColor:
                        isDark ? const Color(0xFF1A0B10) : Colors.white,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black,
                      fontSize: 13,
                    ),
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: 'All', child: Text('All')),
                      DropdownMenuItem(value: 'user', child: Text('👤 Users')),
                      DropdownMenuItem(
                          value: 'admin', child: Text('👑 Admins')),
                      DropdownMenuItem(
                          value: 'blocked', child: Text('🚫 Blocked')),
                    ],
                    onChanged: (value) => setState(() => _filterType = value!),
                  ),
                ),
              ],
            ),
          ),

          // ✅ Users List
          Expanded(
            child: StreamBuilder<List<UserProfile>>(
              stream: userService.getAllUsers(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: TextStyle(
                          color: isDark ? Colors.white : Colors.black),
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFFFF4A73),
                    ),
                  );
                }

                var users = snapshot.data ?? [];

                // Apply filter
                if (_filterType == 'admin') {
                  users = users.where((u) => u.role == 'admin').toList();
                } else if (_filterType == 'blocked') {
                  users = users.where((u) => u.isBlocked).toList();
                }

                // Apply search
                if (_searchQuery.isNotEmpty) {
                  users = users
                      .where((u) =>
                          u.name.toLowerCase().contains(_searchQuery) ||
                          u.email.toLowerCase().contains(_searchQuery) ||
                          u.phone.contains(_searchQuery))
                      .toList();
                }

                if (users.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline_rounded,
                          size: 50,
                          color: isDark ? Colors.white38 : Colors.grey[400],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No users found',
                          style: TextStyle(
                            fontSize: 16,
                            color: isDark ? Colors.white38 : Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return _buildUserCard(user, isDark);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(UserProfile user, bool isDark) {
    final isBlocked = user.isBlocked;
    final isAdmin = user.role == 'admin';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Colors.white10 : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isBlocked
              ? Colors.red.withValues(alpha: 0.3)
              : (isAdmin
                  ? goldColor.withValues(alpha: 0.3)
                  : Colors.grey.withValues(alpha: 0.2)),
          width: isBlocked ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Profile Image/Avatar
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isAdmin
                      ? goldColor.withValues(alpha: 0.1)
                      : (isBlocked
                          ? Colors.red.withValues(alpha: 0.1)
                          : const Color(0xFFFF4A73).withValues(alpha: 0.1)),
                  border: Border.all(
                    color: isAdmin ? goldColor : const Color(0xFFFF4A73),
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: user.profileImageUrl != null &&
                          user.profileImageUrl!.isNotEmpty
                      ? Image.network(
                          user.profileImageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Center(
                              child: Text(
                                user.avatar ?? '👩',
                                style: const TextStyle(fontSize: 24),
                              ),
                            );
                          },
                        )
                      : Center(
                          child: Text(
                            user.avatar ?? '👩',
                            style: const TextStyle(fontSize: 24),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),

              // User Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          user.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (isAdmin)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: goldColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              '👑 Admin',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: goldColor,
                              ),
                            ),
                          ),
                        if (isBlocked)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '🚫 Blocked',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: Colors.red[700],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.email,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white54 : Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.phone_rounded,
                          size: 12,
                          color: isDark ? Colors.white38 : Colors.grey[500],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          user.phone,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.white38 : Colors.grey[500],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.bloodtype_rounded,
                          size: 12,
                          color: isDark ? Colors.white38 : Colors.grey[500],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          user.bloodGroup.isNotEmpty ? user.bloodGroup : 'N/A',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.white38 : Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Actions
              PopupMenuButton<String>(
                color: isDark ? const Color(0xFF1A0B10) : Colors.white,
                onSelected: (value) => _handleUserAction(user, value),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'view',
                    child: Row(
                      children: [
                        Icon(Icons.visibility_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('View Details'),
                      ],
                    ),
                  ),
                  if (!isAdmin)
                    PopupMenuItem(
                      value: isBlocked ? 'unblock' : 'block',
                      child: Row(
                        children: [
                          Icon(
                            isBlocked
                                ? Icons.lock_open_rounded
                                : Icons.block_rounded,
                            size: 18,
                            color: isBlocked ? Colors.green : Colors.red,
                          ),
                          const SizedBox(width: 8),
                          Text(isBlocked ? 'Unblock User' : 'Block User'),
                        ],
                      ),
                    ),
                  if (!isAdmin)
                    const PopupMenuItem(
                      value: 'make_admin',
                      child: Row(
                        children: [
                          Icon(Icons.admin_panel_settings_rounded,
                              size: 18, color: Color(0xFFFFD700)),
                          SizedBox(width: 8),
                          Text('Make Admin'),
                        ],
                      ),
                    ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_rounded, size: 18, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete User'),
                      ],
                    ),
                  ),
                ],
                child: Icon(
                  Icons.more_vert_rounded,
                  color: isDark ? Colors.white54 : Colors.grey[600],
                ),
              ),
            ],
          ),

          // ✅ Emergency Info
          if (user.emergencyNote.isNotEmpty || user.address.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.red.withValues(alpha: 0.1),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.emergency_rounded,
                    size: 14,
                    color: Colors.red[700],
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (user.address.isNotEmpty)
                          Text(
                            '📍 ${user.address}',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? Colors.white60 : Colors.grey[700],
                            ),
                          ),
                        if (user.emergencyNote.isNotEmpty)
                          Text(
                            '📝 ${user.emergencyNote}',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? Colors.white60 : Colors.grey[700],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _handleUserAction(UserProfile user, String action) async {
    final userService = ref.read(userServiceProvider);

    switch (action) {
      case 'view':
        _showUserDetailsDialog(user);
        break;

      case 'block':
        await userService.toggleBlockUser(user.id, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('🚫 ${user.name} blocked'),
              backgroundColor: Colors.red),
        );
        break;

      case 'unblock':
        await userService.toggleBlockUser(user.id, false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('✅ ${user.name} unblocked'),
              backgroundColor: Colors.green),
        );
        break;

      case 'make_admin':
        await userService.updateUserRole(user.id, 'admin');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('👑 ${user.name} is now admin'),
              backgroundColor: goldColor),
        );
        break;

      case 'delete':
        _confirmDeleteUser(user);
        break;
    }
  }

  void _showUserDetailsDialog(UserProfile user) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A0B10) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Text(
              user.avatar ?? '👩',
              style: const TextStyle(fontSize: 32),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                user.name,
                style: GoogleFonts.spaceGrotesk(
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _detailRow('📧 Email', user.email, isDark),
              _detailRow('📱 Phone', user.phone, isDark),
              _detailRow('🩸 Blood Group',
                  user.bloodGroup.isNotEmpty ? user.bloodGroup : 'N/A', isDark),
              _detailRow(
                  '🎂 Date of Birth',
                  user.dateOfBirth.isNotEmpty ? user.dateOfBirth : 'N/A',
                  isDark),
              _detailRow('👤 Gender',
                  user.gender.isNotEmpty ? user.gender : 'N/A', isDark),
              _detailRow('📍 Address',
                  user.address.isNotEmpty ? user.address : 'N/A', isDark),
              _detailRow(
                  '📝 Medical Notes',
                  user.emergencyNote.isNotEmpty ? user.emergencyNote : 'N/A',
                  isDark),
              _detailRow('👑 Role', user.role, isDark),
              _detailRow(
                  '🚫 Status', user.isBlocked ? 'Blocked' : 'Active', isDark),
              if (user.createdAt != null)
                _detailRow('📅 Joined',
                    DateFormat('dd MMM yyyy').format(user.createdAt!), isDark),
              if (user.updatedAt != null)
                _detailRow('🔄 Updated',
                    DateFormat('dd MMM yyyy').format(user.updatedAt!), isDark),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white54 : Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteUser(UserProfile user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User'),
        content: Text('Are you sure you want to delete ${user.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final userService = ref.read(userServiceProvider);
              await userService.deleteUser(user.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text('🗑️ ${user.name} deleted'),
                    backgroundColor: Colors.red),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
