import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../Services/api_service.dart';

final imageUploadNotifier = StateNotifierProvider<ImageUploadProvider, ImageState>((ref) {
  return ImageUploadProvider(ref);
});

class ImageUploadProvider extends StateNotifier<ImageState> {

  Ref ref;

  ImageUploadProvider(this.ref) : super(ImageState(false, const AsyncLoading(), 'initial'));

  Future<String>  imageUpload(File imageFile, String userId) async {
    state = _loading();
    final data = await ref.read(apiProvider).uploadImage(imageFile,userId);
    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  Future<Map<String, dynamic>> imageUploadBytes(List<int> tes, String filename, String userId) async {
    state = _loading();
    final res = await ref.read(apiProvider).uploadImageBytes(bytes: tes, filename: filename, userId: userId);
    state = _dataState(res.raw.toString()); // store the map if you want
    return res.raw;
  }


  ImageState _dataState(String entity) {
    return ImageState(false, AsyncData(entity), '');
  }

  ImageState _loading() {
    return ImageState(true, state.id, '');
  }

  ImageState _errorState(String errMsg) {
    return ImageState(false, state.id, errMsg);
  }

}

class ImageState {
  bool isLoading;
  AsyncValue<String> id;
  String error;

  ImageState(this.isLoading,this.id, this.error);


}





