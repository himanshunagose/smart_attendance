import 'package:hive/hive.dart';
import 'package:smart_attendance/core/constants/app_constants.dart';
import 'package:smart_attendance/data/models/office_model.dart';
import 'package:uuid/uuid.dart';

class OfficeRepository {
  final Box<OfficeModel> _officeBox = Hive.box<OfficeModel>(AppConstants.officeBox);

  List<OfficeModel> getAllOffices() {
    return _officeBox.values.toList();
  }

  Future<void> addOffice(OfficeModel office) async {
    final id = const Uuid().v4();
    final newOffice = OfficeModel(
      id: id,
      name: office.name,
      address: office.address,
      latitude: office.latitude,
      longitude: office.longitude,
      radius: office.radius,
    );
    await _officeBox.put(id, newOffice);
  }

  Future<void> updateOffice(OfficeModel office) async {
    await _officeBox.put(office.id, office);
  }

  Future<void> deleteOffice(String id) async {
    await _officeBox.delete(id);
  }
}
