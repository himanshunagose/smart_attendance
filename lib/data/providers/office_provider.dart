import 'package:flutter/material.dart';
import 'package:smart_attendance/data/models/office_model.dart';
import 'package:smart_attendance/data/repositories/office_repository.dart';

class OfficeProvider with ChangeNotifier {
  final OfficeRepository _officeRepository = OfficeRepository();
  List<OfficeModel> _offices = [];
  bool _isLoading = false;

  List<OfficeModel> get offices => _offices;
  bool get isLoading => _isLoading;

  void fetchOffices() {
    _isLoading = true;
    _offices = _officeRepository.getAllOffices();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addOffice(OfficeModel office) async {
    await _officeRepository.addOffice(office);
    fetchOffices();
  }

  Future<void> updateOffice(OfficeModel office) async {
    await _officeRepository.updateOffice(office);
    fetchOffices();
  }

  Future<void> deleteOffice(String id) async {
    await _officeRepository.deleteOffice(id);
    fetchOffices();
  }
}
