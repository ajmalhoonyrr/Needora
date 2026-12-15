import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../repository/customer_repository.dart';
import '../../../model/models.dart';

/// C-36 My addresses.
class AddressesController extends GetxController {
  AddressesController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  RxList<Address> get addresses => _repo.addresses;

  void edit(Address a) => Get.toNamed(AppRoutes.cAddressEdit, arguments: {'addressId': a.id});

  void addNew() => Get.toNamed(AppRoutes.cAddressEdit);
}
