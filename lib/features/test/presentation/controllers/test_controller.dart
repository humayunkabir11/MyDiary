import 'package:get/get.dart';
import '../../domain/usecase/test_usecase.dart';

class TestController extends GetxController {
  final TestUseCase? testUseCase;
  TestController({this.testUseCase});
}