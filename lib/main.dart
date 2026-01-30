import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const NBIRegistrationApp());
}

class NBIRegistrationApp extends StatelessWidget {
  const NBIRegistrationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NBI Clearance Registration',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF2b0b0b),
        fontFamily: 'Arial',
        brightness: Brightness.dark,
      ),
      home: const RegistrationPage(),
    );
  }
}

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _firstNameController = TextEditingController();
  final _middleNameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _motherFirstController = TextEditingController();
  final _motherMiddleController = TextEditingController();
  final _motherLastController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _confirmPassController = TextEditingController();

  bool _termsAccepted = false;
  String? _selectedGender;
  String? _selectedCivilStatus;
  DateTime? _selectedBirthDate;

  final Color _borderColor = const Color(0xFFc97c1c);
  final Color _fillColor = const Color(0xFF381212);
  final Color _textColor = const Color(0xFFd1d1d1);

  @override
  void dispose() {
    _firstNameController.dispose();
    _middleNameController.dispose();
    _surnameController.dispose();
    _motherFirstController.dispose();
    _motherMiddleController.dispose();
    _motherLastController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _passController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  Future<void> _validateAndSubmit() async {
    // 1. Mandatory validation for all except middle names 
    if (_firstNameController.text.isEmpty ||
        _surnameController.text.isEmpty ||
        _motherFirstController.text.isEmpty ||
        _motherLastController.text.isEmpty ||
        _mobileController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passController.text.isEmpty ||
        _confirmPassController.text.isEmpty ||
        _selectedGender == null ||
        _selectedCivilStatus == null ||
        _selectedBirthDate == null) {
      _showFeedback("Error: All fields are required.", isError: true); // [cite: 99, 114]
      return;
    }

    // 2. Email domain validation [cite: 97]
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(_emailController.text)) {
      _showFeedback("Error: Please enter a valid email address with a proper domain.", isError: true); // [cite: 97, 99]
      return;
    }

    // 3. Mobile number validation [cite: 96]
    if (_mobileController.text.length != 11) {
      _showFeedback("Error: Mobile number must be exactly 11 digits.", isError: true); // [cite: 96, 99]
      return;
    }

    // 4. Password match validation [cite: 98]
    if (_passController.text != _confirmPassController.text) {
      _showFeedback("Error: Passwords do not match.", isError: true); // [cite: 98, 99]
      return;
    }

    if (!_termsAccepted) {
      _showFeedback("Error: You must accept the terms of service.", isError: true); // [cite: 99, 112]
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('jobseekers').add({
        'firstName': _firstNameController.text.toUpperCase(),
        'middleName': _middleNameController.text.toUpperCase(),
        'surname': _surnameController.text.toUpperCase(),
        'sex': _selectedGender, // [cite: 79]
        'civilStatus': _selectedCivilStatus,
        'birthDate': _selectedBirthDate?.toIso8601String(),
        'motherMaidenName': {
          'first': _motherFirstController.text,
          'middle': _motherMiddleController.text,
          'last': _motherLastController.text,
        },
        'mobile': _mobileController.text,
        'email': _emailController.text,
        'createdAt': FieldValue.serverTimestamp(),
      }); // [cite: 10, 114]

      _showFeedback("Success: Registration completed!"); // [cite: 99]
      _clearForm();
    } catch (e) {
      _showFeedback("Error: Failed to save data. $e", isError: true); // [cite: 99]
    }
  }

  void _clearForm() {
    _firstNameController.clear();
    _middleNameController.clear();
    _surnameController.clear();
    _motherFirstController.clear();
    _motherMiddleController.clear();
    _motherLastController.clear();
    _mobileController.clear();
    _emailController.clear();
    _passController.clear();
    _confirmPassController.clear();
    setState(() {
      _termsAccepted = false;
      _selectedGender = null;
      _selectedCivilStatus = null;
      _selectedBirthDate = null;
    });
  }

  void _showFeedback(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: isError ? Colors.redAccent : Colors.green),
    ); // [cite: 99]
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2005),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(colorScheme: ColorScheme.dark(primary: _borderColor, surface: _fillColor)),
        child: child!,
      ),
    ); // [cite: 80, 102]
    if (picked != null) setState(() => _selectedBirthDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("NBI Jobseeker Portal"), backgroundColor: const Color(0xFF3f1111)),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("REGISTER AS FIRST TIME JOBSEEKER", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)), // [cite: 81]
                  const Divider(color: Colors.white24),
                  Row(children: [
                    Expanded(child: _buildDropdown("Sex", _selectedGender, ["Male", "Female"], (val) => setState(() => _selectedGender = val))), // [cite: 79, 92]
                    const SizedBox(width: 15),
                    Expanded(child: _buildDropdown("Civil Status", _selectedCivilStatus, ["SINGLE", "MARRIED", "SEPARATED", "WIDOW", "DIVORCED", "ANNULLED", "WIDOWER", "SINGLE PARENT"], (val) => setState(() => _selectedCivilStatus = val))), // [cite: 83, 105]
                  ]),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => _selectDate(context),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: _fillColor, border: Border.all(color: _borderColor), borderRadius: BorderRadius.circular(4)),
                      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text(_selectedBirthDate == null ? "Select Birth Date" : "${_selectedBirthDate!.month}/${_selectedBirthDate!.day}/${_selectedBirthDate!.year}", style: TextStyle(color: _textColor)), // [cite: 80, 102]
                        const Icon(Icons.calendar_month, color: Colors.white, size: 18),
                      ]),
                    ),
                  ),
                  _buildTextInput(_firstNameController, "First Name (EX DAVID JR, JOHN III)"), // [cite: 106]
                  _buildTextInput(_middleNameController, "Middle Name"), // [cite: 107]
                  _buildTextInput(_surnameController, "Surname"), // [cite: 108]
                  const SizedBox(height: 10),
                  const Text("Mother's Maiden Name", style: TextStyle(color: Colors.white, fontSize: 12)), // [cite: 116]
                  Row(children: [
                    Expanded(child: _buildTextInput(_motherFirstController, "First Name")), // [cite: 117]
                    const SizedBox(width: 10),
                    Expanded(child: _buildTextInput(_motherMiddleController, "Middle Name")), // [cite: 118]
                    const SizedBox(width: 10),
                    Expanded(child: _buildTextInput(_motherLastController, "Last Name")), // [cite: 119]
                  ]),
                  _buildTextInput(_mobileController, "Mobile Number (09XXXXXXXXX)", isNumber: true, maxLength: 11), // [cite: 96, 120]
                  _buildTextInput(_emailController, "Enter new Email Address"), // [cite: 97, 121]
                  Row(children: [
                    Expanded(child: _buildTextInput(_passController, "Enter new Password", obscure: true)), // [cite: 109]
                    const SizedBox(width: 10),
                    Expanded(child: _buildTextInput(_confirmPassController, "Confirm new Password", obscure: true)), // [cite: 111]
                  ]),
                  Row(children: [
                    Checkbox(value: _termsAccepted, onChanged: (v) => setState(() => _termsAccepted = v!), checkColor: Colors.black, fillColor: MaterialStateProperty.all(Colors.white)),
                    const Text("READ and ACCEPT TERMS OF SERVICES", style: TextStyle(color: Colors.white, fontSize: 11)), // [cite: 112]
                  ]),
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: _validateAndSubmit,
                      style: ElevatedButton.styleFrom(backgroundColor: _fillColor, side: BorderSide(color: _borderColor, width: 2)),
                      child: Text("SIGN UP", style: TextStyle(color: _borderColor, fontWeight: FontWeight.bold)), // [cite: 122]
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(color: Color(0xFFc97c1c), thickness: 2),
          Expanded(
            flex: 1,
            child: Container(
              color: const Color(0xFF240808),
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('jobseekers').orderBy('createdAt', descending: true).snapshots(), // [cite: 115]
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final docs = snapshot.data!.docs;
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;
                      return Card(
                        color: _fillColor,
                        child: ListTile(
                          title: Text("${data['firstName']} ${data['surname']}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), // [cite: 115]
                          subtitle: Text("Email: ${data['email']}\nMobile: ${data['mobile']}", style: const TextStyle(color: Colors.white70, fontSize: 12)), // [cite: 115]
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.redAccent),
                            onPressed: () => FirebaseFirestore.instance.collection('jobseekers').doc(docs[index].id).delete(), // [cite: 115]
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextInput(TextEditingController ctrl, String hint, {bool isNumber = false, int? maxLength, bool obscure = false}) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(color: _fillColor, border: Border.all(color: _borderColor), borderRadius: BorderRadius.circular(4)),
      child: TextField(
        controller: ctrl,
        obscureText: obscure,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        maxLength: maxLength,
        style: TextStyle(color: _textColor, fontSize: 13),
        decoration: InputDecoration(hintText: hint, hintStyle: const TextStyle(color: Colors.grey, fontSize: 12), border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), counterText: ""),
      ),
    );
  }

  Widget _buildDropdown(String hint, String? value, List<String> items, ValueChanged<String?> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: _fillColor, border: Border.all(color: _borderColor), borderRadius: BorderRadius.circular(4)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(hint, style: TextStyle(color: _textColor, fontSize: 12)),
          dropdownColor: _fillColor,
          isExpanded: true,
          onChanged: onChanged,
          items: items.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(color: Colors.white, fontSize: 13)))).toList(),
        ),
      ),
    );
  }
}