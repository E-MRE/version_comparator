import 'package:version_comparator/version_comparator.dart';

final class MyStoreModel extends BaseStoreModel {
  @override
  final String appId;

  const MyStoreModel({required this.appId});

  @override
  String get storeUrl => 'https://itunes.apple.com/lookup';

  @override
  String get versionQuery => 'bundleId=$appId&country=tr';
}
