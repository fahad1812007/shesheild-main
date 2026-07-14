import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class AdminExportScreen extends ConsumerStatefulWidget {
  const AdminExportScreen({super.key});

  @override
  ConsumerState<AdminExportScreen> createState() => _AdminExportScreenState();
}

class _AdminExportScreenState extends ConsumerState<AdminExportScreen> {
  bool _isLoading = false;
  String _exportType = 'Reports';
  DateTimeRange? _dateRange;
  List<Map<String, dynamic>> _exportData = [];
  String _exportFormat = 'CSV';

  final List<String> _exportTypes = ['Reports', 'Users', 'Emergencies', 'Trips'];
  final List<String> _exportFormats = ['CSV', 'JSON'];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F080A) : const Color(0xFFFFF5F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Export Reports',
          style: GoogleFonts.spaceGrotesk(
            color: isDark ? Colors.white : const Color(0xFF3D1E29),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.help_outline_rounded, color: isDark ? Colors.white54 : Colors.grey[600]),
            onPressed: _showHelp,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('📊 Export Type', isDark),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _exportTypes.map((type) {
                final isSelected = _exportType == type;
                return ChoiceChip(
                  label: Text(type),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() => _exportType = type);
                    _loadPreviewData();
                  },
                  backgroundColor: isDark ? Colors.white10 : Colors.grey[100],
                  selectedColor: const Color(0xFFFF4A73),
                  labelStyle: GoogleFonts.poppins(
                    color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.grey[700]),
                    fontSize: 12,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            _buildSectionTitle('📅 Date Range', isDark),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _selectDateRange,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: isDark ? Colors.white24 : Colors.grey[300]!),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      _dateRange != null
                          ? '${DateFormat('dd MMM yyyy').format(_dateRange!.start)} - ${DateFormat('dd MMM yyyy').format(_dateRange!.end)}'
                          : 'Select Date Range',
                      style: GoogleFonts.poppins(
                        color: isDark ? Colors.white70 : Colors.grey[700],
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (_dateRange != null)
                  IconButton(
                    icon: Icon(Icons.clear_rounded, color: isDark ? Colors.white54 : Colors.grey[600]),
                    onPressed: () {
                      setState(() => _dateRange = null);
                      _loadPreviewData();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),

            _buildSectionTitle('📄 Export Format', isDark),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _exportFormats.map((format) {
                final isSelected = _exportFormat == format;
                return ChoiceChip(
                  label: Text(format),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() => _exportFormat = format);
                  },
                  backgroundColor: isDark ? Colors.white10 : Colors.grey[100],
                  selectedColor: const Color(0xFFFF4A73),
                  labelStyle: GoogleFonts.poppins(
                    color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.grey[700]),
                    fontSize: 12,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            _buildPreviewSection(isDark),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF4A73),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
               onPressed: _isLoading ? null : _exportReport,
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.download_rounded, color: Colors.white),
                          const SizedBox(width: 8),
                          Text(
                            'EXPORT ${_exportType.toUpperCase()}',
                            style: GoogleFonts.spaceGrotesk(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Text(
      title,
      style: GoogleFonts.spaceGrotesk(
        fontWeight: FontWeight.bold,
        fontSize: 16,
        color: isDark ? Colors.white : const Color(0xFF3D1E29),
      ),
    );
  }

  Widget _buildPreviewSection(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B0F14) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.withOpacity(0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '📋 Preview',
                style: GoogleFonts.spaceGrotesk(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: isDark ? Colors.white : const Color(0xFF3D1E29),
                ),
              ),
              Text(
                '${_exportData.length} records',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: isDark ? Colors.white54 : Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_exportData.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  'No data to preview\nLoad data by selecting export type',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: isDark ? Colors.white38 : Colors.grey[400],
                    fontSize: 13,
                  ),
                ),
              ),
            )
          else
            ..._exportData.take(5).map((item) {
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isDark ? Colors.white10 : Colors.grey[200]!,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF4A73).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.description_rounded,
                        color: Color(0xFFFF4A73),
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['title'] ?? item['name'] ?? 'Record ${_exportData.indexOf(item) + 1}',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          Text(
                            item['createdAt'] != null
                                ? DateFormat('dd MMM yyyy').format(item['createdAt'])
                                : 'N/A',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: isDark ? Colors.white54 : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: (item['status'] == 'verified' || item['status'] == 'resolved')
                            ? Colors.green.withOpacity(0.1)
                            : Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item['status'] ?? 'Active',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: (item['status'] == 'verified' || item['status'] == 'resolved')
                              ? Colors.green
                              : Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFFF4A73),
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _dateRange = picked);
      _loadPreviewData();
    }
  }

  Future<void> _loadPreviewData() async {
    setState(() => _isLoading = true);

    try {
      final collectionMap = {
        'Reports': 'reports',
        'Users': 'users',
        'Emergencies': 'emergency_events',
        'Trips': 'trips',
      };

      final collection = collectionMap[_exportType] ?? 'reports';
      Query<Map<String, dynamic>> query = FirebaseFirestore.instance.collection(collection);

      if (_dateRange != null) {
        query = query
            .where('createdAt', isGreaterThanOrEqualTo: _dateRange!.start)
            .where('createdAt', isLessThanOrEqualTo: _dateRange!.end);
      }

      final snapshot = await query.orderBy('createdAt', descending: true).limit(50).get();

      setState(() {
        _exportData = snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          if (data['createdAt'] is Timestamp) {
            data['createdAt'] = (data['createdAt'] as Timestamp).toDate();
          }
          return data;
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading data: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

 Future<void> _exportReport() async {
  if (_exportData.isEmpty)  {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No data to export. Please load data first.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      String content;
      String fileName;

      if (_exportFormat == 'CSV') {
        content = _generateCSV(_exportData);
        fileName = '${_exportType}_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv';
      } else {
        content = _generateJSON(_exportData);
        fileName = '${_exportType}_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.json';
      }

      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(content);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: '📊 $_exportType Export - She Shield Admin',
      );

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ $_exportType exported successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error exporting: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _generateCSV(List<Map<String, dynamic>> data) {
    if (data.isEmpty) return '';

    final headers = data.first.keys.join(',');
    final rows = data.map((row) {
      return row.values.map((value) {
        if (value is DateTime) {
          return DateFormat('yyyy-MM-dd HH:mm:ss').format(value);
        }
        if (value is String && value.contains(',')) {
          return '"$value"';
        }
        return value?.toString() ?? '';
      }).join(',');
    }).join('\n');

    return '$headers\n$rows';
  }

  String _generateJSON(List<Map<String, dynamic>> data) {
    final exportData = data.map((row) {
      final newRow = Map<String, dynamic>.from(row);
      if (newRow['createdAt'] is DateTime) {
        newRow['createdAt'] = DateFormat('yyyy-MM-dd HH:mm:ss').format(newRow['createdAt']);
      }
      return newRow;
    }).toList();
    return const JsonEncoder.withIndent('  ').convert(exportData);
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Export Help', style: GoogleFonts.spaceGrotesk()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('📊 Select export type (Reports, Users, etc.)', style: GoogleFonts.poppins(fontSize: 13)),
            const SizedBox(height: 8),
            Text('📅 Choose date range (optional)', style: GoogleFonts.poppins(fontSize: 13)),
            const SizedBox(height: 8),
            Text('📄 Choose format (CSV or JSON)', style: GoogleFonts.poppins(fontSize: 13)),
            const SizedBox(height: 8),
            Text('📥 Export and share file', style: GoogleFonts.poppins(fontSize: 13)),
          ],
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
}