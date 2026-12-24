import 'package:android_file_picker/android_file_picker.dart';
import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:fluxer_app/features/chat/utils/attachments/filename_utils.dart';

typedef ComposerUploadFile = ({
  XFile file,
  String? displayFilename,
  String? galleryAssetId,
  String? sourceUri,
});

typedef GallerySelectionChange = ({
  List<ComposerUploadFile> added,
  Set<String> removedAssetIds,
});

ComposerUploadFile composerUploadFile(
  XFile file, {
  String? displayFilename,
  String? galleryAssetId,
  String? sourceUri,
}) {
  return (
    file: file,
    displayFilename: displayFilename,
    galleryAssetId: galleryAssetId,
    sourceUri: sourceUri,
  );
}

List<ComposerUploadFile> composerUploadFiles(Iterable<XFile> files) {
  return files.map(composerUploadFile).toList(growable: false);
}

ComposerUploadFile composerUploadFileFromImagePicker(XFile file) {
  return composerUploadFile(
    file,
    displayFilename: uploadFilenameOverrideFromPickerXFile(file),
  );
}

List<ComposerUploadFile> composerUploadFilesFromImagePicker(
  Iterable<XFile> files,
) {
  return files.map(composerUploadFileFromImagePicker).toList(growable: false);
}

ComposerUploadFile? composerUploadFileFromPlatformFile(PlatformFile file) {
  final Uri? source = file is AndroidPlatformFile
      ? file.safHandle?.uri
      : null;
  return composerUploadFile(
    file.xFile,
    displayFilename: file.name,
    sourceUri: source != null && source.scheme == 'content'
        ? source.toString()
        : null,
  );
}

List<ComposerUploadFile> composerUploadFilesFromPlatformFiles(
  Iterable<PlatformFile> files,
) {
  return files
      .map(composerUploadFileFromPlatformFile)
      .whereType<ComposerUploadFile>()
      .toList(growable: false);
}
