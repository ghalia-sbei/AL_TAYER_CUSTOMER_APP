import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

enum ProfileImagePickStatus { success, cancelled, permissionDenied, failure }

class ProfileImagePickResult {
  const ProfileImagePickResult._({
    required this.status,
    this.path,
    this.message,
  });

  const ProfileImagePickResult.success(String path)
      : this._(status: ProfileImagePickStatus.success, path: path);

  const ProfileImagePickResult.cancelled()
      : this._(status: ProfileImagePickStatus.cancelled);

  const ProfileImagePickResult.permissionDenied()
      : this._(
          status: ProfileImagePickStatus.permissionDenied,
          message: 'يرجى السماح بالوصول إلى الصور من إعدادات التطبيق',
        );

  const ProfileImagePickResult.failure(String message)
      : this._(status: ProfileImagePickStatus.failure, message: message);

  final ProfileImagePickStatus status;
  final String? path;
  final String? message;
}

class ProfileImagePickerService {
  ProfileImagePickerService({ImagePicker? imagePicker})
      : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;
  var _isPicking = false;

  Future<ProfileImagePickResult> pickFromGallery() async {
    if (_isPicking) {
      return const ProfileImagePickResult.cancelled();
    }

    _isPicking = true;
    try {
      final path = await _pickImage();
      if (path == null) {
        return const ProfileImagePickResult.cancelled();
      }
      return ProfileImagePickResult.success(path);
    } on MissingPluginException {
      return const ProfileImagePickResult.failure(
        'ميزة اختيار الصور غير متوفرة. أعد تثبيت التطبيق ثم حاول مرة أخرى.',
      );
    } on PlatformException catch (error) {
      if (_isPermissionError(error)) {
        final granted = await _requestGalleryPermission();
        if (!granted) {
          return const ProfileImagePickResult.permissionDenied();
        }

        final retryPath = await _pickImage();
        if (retryPath == null) {
          return const ProfileImagePickResult.cancelled();
        }
        return ProfileImagePickResult.success(retryPath);
      }

      return ProfileImagePickResult.failure(
        error.message ?? 'تعذر فتح معرض الصور. حاول مرة أخرى.',
      );
    } catch (_) {
      return const ProfileImagePickResult.failure(
        'تعذر فتح معرض الصور. حاول مرة أخرى.',
      );
    } finally {
      _isPicking = false;
    }
  }

  Future<String?> _pickImage() async {
    if (!kIsWeb && Platform.isAndroid) {
      final file = await _imagePicker.pickMedia(
        imageQuality: 85,
        requestFullMetadata: false,
      );
      return file?.path;
    }

    final file = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      requestFullMetadata: false,
    );
    return file?.path;
  }

  Future<bool> _requestGalleryPermission() async {
    var status = await Permission.photos.status;
    if (status.isGranted || status.isLimited) {
      return true;
    }

    status = await Permission.photos.request();
    if (status.isGranted || status.isLimited) {
      return true;
    }

    final storageStatus = await Permission.storage.request();
    return storageStatus.isGranted;
  }

  bool _isPermissionError(PlatformException error) {
    final code = error.code.toLowerCase();
    final message = (error.message ?? '').toLowerCase();

    return code.contains('permission') ||
        code.contains('denied') ||
        code.contains('photo_access_denied') ||
        message.contains('permission') ||
        message.contains('denied');
  }
}
