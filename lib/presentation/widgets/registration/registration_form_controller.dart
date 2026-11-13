import 'package:material_ui/material_ui.dart';
import 'package:phonecodes/phonecodes.dart';

class RegistrationFormController {
  final formKey = GlobalKey<FormState>();
  final statusFieldKey = GlobalKey<FormFieldState<String>>();

  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final documentNumber = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  final skillsCtrl = TextEditingController();
  final notes = TextEditingController();
  final birthDateCtrl = TextEditingController();
  final membershipDateCtrl = TextEditingController();
  final decisionDateCtrl = TextEditingController();
  final baptismDateCtrl = TextEditingController();

  int currentStep = 0;
  String? documentType;
  String? gender;
  String? maritalStatus;
  String? selectedChurchId;
  String? selectedChurchName;
  String status = 'active';
  List<String> skills = [];
  DateTime? birthDate;
  DateTime? membershipDate;
  DateTime? decisionDate;
  DateTime? baptismDate;
  bool madeDecision = false;
  bool baptized = false;
  Country selectedCountry = Country.colombia;

  List<TextEditingController> get _allControllers => [
    firstName,
    lastName,
    documentNumber,
    email,
    phone,
    address,
    skillsCtrl,
    notes,
    birthDateCtrl,
    membershipDateCtrl,
    decisionDateCtrl,
    baptismDateCtrl,
  ];

  void dispose() {
    for (final c in _allControllers) {
      c.dispose();
    }
  }

  void reset() {
    formKey.currentState?.reset();
    for (final c in _allControllers) {
      c.clear();
    }
    currentStep = 0;
    documentType = null;
    gender = null;
    maritalStatus = null;
    selectedChurchId = null;
    selectedChurchName = null;
    birthDate = null;
    membershipDate = null;
    decisionDate = null;
    baptismDate = null;
    madeDecision = false;
    baptized = false;
    status = 'active';
    skills = [];
    statusFieldKey.currentState?.didChange('active');
  }
}
