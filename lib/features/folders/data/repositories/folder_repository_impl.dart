import 'package:dartz/dartz.dart';
import 'package:hive/hive.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/result.dart';
import '../models/folder_model.dart';
import '../../domain/repositories/folder_repository.dart';
import '../../domain/entities/folder.dart';

class FolderRepositoryImpl implements FolderRepository {
  final Box<FolderModel> _folderBox;

  FolderRepositoryImpl(this._folderBox);

  @override
  Future<Result<void>> saveFolder(Folder folder) async {
    try {
      final folderModel = FolderModel.fromEntity(folder);
      await _folderBox.put(folder.id, folderModel);
      return const Right(null);
    } catch (e) {
      return Left(StorageException('Failed to save folder: $e'));
    }
  }

  @override
  Future<Result<void>> deleteFolder(String folderId) async {
    try {
      await _folderBox.delete(folderId);
      return const Right(null);
    } catch (e) {
      return Left(StorageException('Failed to delete folder: $e'));
    }
  }

  @override
  Future<Result<List<Folder>>> getFolders() async {
    try {
      final folders = _folderBox.values.toList();
      return Right(folders);
    } catch (e) {
      return Left(StorageException('Failed to get folders: $e'));
    }
  }
}
