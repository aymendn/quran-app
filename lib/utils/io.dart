import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

abstract class IO {
  static late String supportFolderPath;

  static Future<void> init() async {
    supportFolderPath = (await getApplicationSupportDirectory()).path;
  }

  static String joinPaths(
    String part1, [
    String? part2,
    String? part3,
    String? part4,
    String? part5,
    String? part6,
    String? part7,
    String? part8,
    String? part9,
    String? part10,
    String? part11,
    String? part12,
    String? part13,
    String? part14,
    String? part15,
    String? part16,
  ]) {
    return join(part1, part2, part3, part4, part5, part6, part7, part8, part9,
        part10, part11, part12, part13, part14, part15, part16);
  }
}
