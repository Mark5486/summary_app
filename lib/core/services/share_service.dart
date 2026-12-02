import 'package:share_plus/share_plus.dart';

abstract interface class ShareService {
  Future<void> shareText(String text, {String? subject});
}

class ShareServiceImpl implements ShareService {
  const ShareServiceImpl();

  @override
  Future<void> shareText(String text, {String? subject}) async {
    await SharePlus.instance.share(ShareParams(text: text, subject: subject));
  }
}
