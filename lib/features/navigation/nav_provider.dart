import 'package:flutter_riverpod/flutter_riverpod.dart';

// This keeps track of the current bottom nav index
final navigationProvider = StateProvider<int>((ref) => 0);