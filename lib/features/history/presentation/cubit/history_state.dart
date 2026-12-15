import 'package:equatable/equatable.dart';

import '../../domain/entities/history_entry.dart';

class HistoryState extends Equatable {
  final List<HistoryEntry> entries;

  final String query;

  final String? toast;

  const HistoryState({this.entries = const [], this.query = '', this.toast});

  List<HistoryEntry> get filtered {
    if (query.trim().isEmpty) return entries;
    return entries.where((e) => e.matches(query)).toList();
  }

  HistoryState copyWith({
    List<HistoryEntry>? entries,
    String? query,
    String? toast,
    bool clearToast = false,
  }) {
    return HistoryState(
      entries: entries ?? this.entries,
      query: query ?? this.query,
      toast: clearToast ? null : (toast ?? this.toast),
    );
  }

  @override
  List<Object?> get props => [entries, query, toast];
}
