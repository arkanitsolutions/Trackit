import 'package:injectable/injectable.dart';
import 'package:isar/isar.dart';
import '../../../../core/error/exceptions.dart';
import '../models/media_item_model.dart';
import '../models/reading_progress_model.dart';

abstract class LocalDataSource {
  Future<void> initialize();
  Future<List<MediaItemModel>> getAllItems();
  Future<List<MediaItemModel>> getItemsByType(String type);
  Future<List<MediaItemModel>> getItemsByStatus(String status);
  Future<MediaItemModel?> getItemById(String id);
  Future<void> saveItem(MediaItemModel item);
  Future<void> deleteItem(String id);
  Future<void> saveProgress(ReadingProgressModel progress);
  Future<ReadingProgressModel?> getProgress(String mediaId);
}

@LazySingleton(as: LocalDataSource)
class LocalDataSourceImpl implements LocalDataSource {
  final Isar _isar;

  LocalDataSourceImpl(this._isar);

  @override
  Future<void> initialize() async {
    // Isar is now injected and already initialized
    // This method is kept for backward compatibility
  }

  Isar get isar => _isar;

  @override
  Future<List<MediaItemModel>> getAllItems() async {
    try {
      return await isar.mediaItemModels.where().findAll();
    } catch (e) {
      throw CacheException('Failed to get all items: $e');
    }
  }

  @override
  Future<List<MediaItemModel>> getItemsByType(String type) async {
    try {
      return await isar.mediaItemModels
          .filter()
          .typeEqualTo(type)
          .findAll();
    } catch (e) {
      throw CacheException('Failed to get items by type: $e');
    }
  }

  @override
  Future<List<MediaItemModel>> getItemsByStatus(String status) async {
    try {
      return await isar.mediaItemModels
          .filter()
          .statusEqualTo(status)
          .findAll();
    } catch (e) {
      throw CacheException('Failed to get items by status: $e');
    }
  }

  @override
  Future<MediaItemModel?> getItemById(String id) async {
    try {
      return await isar.mediaItemModels
          .filter()
          .itemIdEqualTo(id)
          .findFirst();
    } catch (e) {
      throw CacheException('Failed to get item by id: $e');
    }
  }

  @override
  Future<void> saveItem(MediaItemModel item) async {
    try {
      await isar.writeTxn(() async {
        // Check if item already exists
        final existing = await isar.mediaItemModels
            .filter()
            .itemIdEqualTo(item.itemId)
            .findFirst();

        if (existing != null) {
          // Update existing item
          item.id = existing.id;
        }

        await isar.mediaItemModels.put(item);
      });
    } catch (e) {
      throw CacheException('Failed to save item: $e');
    }
  }

  @override
  Future<void> deleteItem(String id) async {
    try {
      await isar.writeTxn(() async {
        final item = await isar.mediaItemModels
            .filter()
            .itemIdEqualTo(id)
            .findFirst();

        if (item != null) {
          await isar.mediaItemModels.delete(item.id);
        }
      });
    } catch (e) {
      throw CacheException('Failed to delete item: $e');
    }
  }

  @override
  Future<void> saveProgress(ReadingProgressModel progress) async {
    try {
      await isar.writeTxn(() async {
        // Check if progress already exists
        final existing = await isar.readingProgressModels
            .filter()
            .progressIdEqualTo(progress.progressId)
            .findFirst();

        if (existing != null) {
          // Update existing progress
          progress.id = existing.id;
        }

        await isar.readingProgressModels.put(progress);
      });
    } catch (e) {
      throw CacheException('Failed to save progress: $e');
    }
  }

  @override
  Future<ReadingProgressModel?> getProgress(String mediaId) async {
    try {
      return await isar.readingProgressModels
          .filter()
          .mediaIdEqualTo(mediaId)
          .findFirst();
    } catch (e) {
      throw CacheException('Failed to get progress: $e');
    }
  }
}

