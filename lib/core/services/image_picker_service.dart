import 'package:image_picker/image_picker.dart';

abstract interface class ImagePickerService {
  Future<XFile?> pickImage();
}

class ImagePickerServiceImpl implements ImagePickerService {
  ImagePickerServiceImpl({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<XFile?> pickImage() => _picker.pickImage(source: ImageSource.gallery);
}
