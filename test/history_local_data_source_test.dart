import 'dart:convert';

import 'package:besbasa/core/constants/storage_keys.dart';
import 'package:besbasa/core/services/local_storage_service.dart';
import 'package:besbasa/features/history/data/datasources/history_local_data_source.dart';
import 'package:besbasa/features/history/data/models/summary_model.dart';
import 'package:besbasa/features/history/domain/entities/history_entry.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeStorage implements LocalStorageService {
  final Map<String, Object?> values = {};

  @override
  String? getString(String key) => values[key] as String?;

  @override
  bool? getBool(String key) => values[key] as bool?;

  @override
  Future<void> setString(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> setBool(String key, bool value) async {
    values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    values.remove(key);
  }
}

SummaryModel _model(String id, {int ms = 1730000000000, String text = 'نص'}) =>
    SummaryModel(
      id: id,
      createdAtMs: ms,
      originalText: text,
      points: const ['نقطة'],
      explanation: 'شرح',
      keywords: const ['كلمة'],
      originalWordCount: 40,
      summaryWordCount: 5,
    );

void main() {
  late _FakeStorage storage;
  late HistoryLocalDataSourceImpl dataSource;

  setUp(() {
    storage = _FakeStorage();
    dataSource = HistoryLocalDataSourceImpl(storage);
  });

  group('HistoryLocalDataSourceImpl', () {
    test('الحفظ والتحميل بيرجعوا نفس البيانات مرتّبة الأحدث الأول', () async {
      await dataSource.save(_model('old', ms: 1000));
      await dataSource.save(_model('new', ms: 2000));

      final loaded = await dataSource.loadAll();

      expect(loaded.map((model) => model.id), ['new', 'old']);
    });

    test('الحفظ لنفس المعرف بيستبدل مش بيتكرر', () async {
      await dataSource.save(_model('same', ms: 1000, text: 'قديم'));
      await dataSource.save(_model('same', ms: 2000, text: 'جديد'));

      final loaded = await dataSource.loadAll();

      expect(loaded.length, 1);
      expect(loaded.single.originalText, 'جديد');
    });

    test('السجل محدود بـ 50 مدخل', () async {
      for (var i = 0; i < 55; i++) {
        await dataSource.save(_model('id-$i', ms: 1000 + i));
      }

      final loaded = await dataSource.loadAll();

      expect(loaded.length, HistoryLocalDataSourceImpl.maxEntries);
      expect(loaded.first.id, 'id-54');
      expect(loaded.last.id, 'id-5');
    });

    test('النص الأصلي الطويل بيتقص قبل التخزين', () async {
      await dataSource.save(_model('long', text: 'ك' * 900));

      final loaded = await dataSource.loadAll();

      expect(
        loaded.single.originalText.length,
        HistoryEntry.maxStoredChars + 1,
      );
    });

    test('ملف سجل بايظ بيتعزل بدل ما يتمسح من غير أثر', () async {
      storage.values[StorageKeys.history] = '{not json';

      final loaded = await dataSource.loadAll();

      expect(loaded, isEmpty);
      expect(storage.values[StorageKeys.history], isNull);
      expect(storage.values[StorageKeys.historyCorrupt], '{not json');
    });

    test('بعد عزل السجل البايظ الحفظ بيرجع يشتغل', () async {
      storage.values[StorageKeys.history] = jsonEncode([
        {'id': 1},
      ]);

      expect(await dataSource.loadAll(), isEmpty);
      await dataSource.save(_model('fresh'));
      final loaded = await dataSource.loadAll();

      expect(loaded.single.id, 'fresh');
    });

    test('clearAll بيمسح السجل', () async {
      await dataSource.save(_model('a'));

      await dataSource.clearAll();

      expect(await dataSource.loadAll(), isEmpty);
    });

    test('delete بيشيل مدخل واحد بس', () async {
      await dataSource.save(_model('a', ms: 1));
      await dataSource.save(_model('b', ms: 2));

      await dataSource.delete('a');

      expect((await dataSource.loadAll()).map((model) => model.id), ['b']);
    });
  });
}
