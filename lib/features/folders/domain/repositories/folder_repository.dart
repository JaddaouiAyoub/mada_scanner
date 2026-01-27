import '../../../../core/errors/result.dart';
import '../entities/folder.dart';

abstract class FolderRepository {
  Future<Result<void>> saveFolder(Folder folder);
  Future<Result<void>> deleteFolder(String folderId);
  Future<Result<List<Folder>>> getFolders();
}
