import 'package:flutter_bloc/flutter_bloc.dart';

import '../constants/storage_keys.dart';
import '../services/local_storage_service.dart';
import 'accessibility_state.dart';

class AccessibilityCubit extends Cubit<AccessibilityState> {
  final LocalStorageService storage;

  AccessibilityCubit(this.storage) : super(const AccessibilityState());

  Future<void> ensureLoaded() async {
    emit(
      AccessibilityState(
        largeText: storage.getBool(StorageKeys.largeText) ?? false,
        highContrast: storage.getBool(StorageKeys.highContrast) ?? false,
      ),
    );
  }

  Future<void> setLargeText(bool value) async {
    emit(state.copyWith(largeText: value));
    try {
      await storage.setBool(StorageKeys.largeText, value);
    } catch (_) {}
  }

  Future<void> setHighContrast(bool value) async {
    emit(state.copyWith(highContrast: value));
    try {
      await storage.setBool(StorageKeys.highContrast, value);
    } catch (_) {}
  }
}
