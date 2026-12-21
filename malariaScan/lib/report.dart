import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:open_file/open_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:ui' as ui;
import 'package:intl/intl.dart';
import 'dart:ui';
import 'pdffile/cccc.dart';
import 'pdffile/pagepdf.dart';
import 'uinew.dart';

class MedicalReportView extends StatefulWidget {
  String disease;
  String severity;
  String notes;
  MedicalReportView({
    required this.disease,
    required this.severity,
    required this.notes,
  });

  @override
  State<MedicalReportView> createState() => _MedicalReportViewState();
}

class _MedicalReportViewState extends State<MedicalReportView> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController diseaseController = TextEditingController();
  final TextEditingController severityController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  String selectedGender = 'ذكر';
  final _formKey = GlobalKey<FormState>();

  DateTime selectedDate = DateTime.now();

  Future<File> genpdf(sick invoice) async {
    final pdf = pw.Document();
    final fontData = await rootBundle.load('assets/Amiri-BoldItalic.ttf');
    final arabicFont = pw.Font.ttf(fontData);
    pdf.addPage(
      pw.MultiPage(
        build: (pw.Context context) => [
          buildPdfPage(arabicFont, invoice),
        ],
      ),
    );
    return await savepdf("${invoice.name}.pdf", pdf);
  }

  Future<File> savepdf(String filename, pw.Document pdf) async {
    final bytes = await pdf.save();
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$filename');
    await file.writeAsBytes(bytes);
    return file;
  }

  Future openpdf(File file) async {
    final url = file.path;
    await OpenFile.open(url);
  }

  initfiled() {
    nameController.text = "";
    ageController.text = "";
    diseaseController.text = widget.disease;
    severityController.text = widget.severity;
    notesController.text = widget.notes;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'بيانات المريض ',
          style: TextStyle(fontSize: 23.0, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 4.0,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                bool? confirmSave = await showConfirmationDialog(context);
                if (confirmSave == true) {
                  final alldata = await sick(
                    name: nameController.text,
                    age: int.parse(ageController.text),
                    datetoday: DateFormat('yyyy-MM-dd').format(selectedDate),
                    gander: selectedGender,
                    states: severityController.text,
                    anynote: notesController.text,
                    malariatype: diseaseController.text,
                  );
                  final filepdf = await genpdf(alldata);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MalariaDiagnosisApp(),
                    ),
                  );

                  //openpdf(filepdf);
                }
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Directionality(
          textDirection: ui.TextDirection.rtl,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(
                      children: [
                        SizedBox(height: 20),
                      ],
                    ),
                  ),
                  buildTextField('الاسم', nameController, Icons.person),
                  buildTextField1('العمر', ageController, Icons.calendar_today, isNumeric: true),
                  buildGenderDropdown(),
                  buildDateField(context),
                  buildTextField('نوع المرض', diseaseController, Icons.local_hospital),
                  buildTextField('حدة المرض', severityController, Icons.thermostat),
                  buildTextField('ملاحظات', notesController, Icons.note),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTextField1(String label, TextEditingController controller, IconData icon, {bool isNumeric = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        textDirection: ui.TextDirection.rtl,
        keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
        inputFormatters: isNumeric ? [FilteringTextInputFormatter.digitsOnly] : [],
        decoration: InputDecoration(
          labelText: label,
          hintText: 'أدخل $label',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.tealAccent, width: 2),
          ),
          suffixIcon: Icon(icon, color: Colors.teal, size: 30),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.teal, width: 2),
          ),
        ),
        style: const TextStyle(fontSize: 18),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'الرجاء إدخال $label';
          }
          if (isNumeric) {
            final int? enteredNumber = int.tryParse(value);
            if (enteredNumber == null || enteredNumber < 1 || enteredNumber > 120) {
              return 'العمر المخل اكبر من المتوقع ';
            }
          }
          return null;
        },
        onTap: () {
          if (isNumeric) {
            SystemChannels.textInput.invokeMethod('TextInput.show');
          }
        },
      ),
    );
  }

  Widget buildTextField(String label, TextEditingController controller, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        textDirection: ui.TextDirection.rtl,
        decoration: InputDecoration(
          labelText: label,
          hintText: 'أدخل $label',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.tealAccent, width: 2),
          ),
          suffixIcon: Icon(icon, color: Colors.teal, size: 30),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.teal, width: 2),
          ),
        ),
        style: TextStyle(fontSize: 18),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'الرجاء إدخال $label';
          }
          return null;
        },
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    initfiled();
  }

  Widget buildGenderDropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        value: selectedGender,
        items: [
          DropdownMenuItem(value: 'ذكر', child: Text('ذكر')),
          DropdownMenuItem(value: 'أنثى', child: Text('أنثى')),
        ],
        onChanged: (value) {
          if (value != null) {
            selectedGender = value;
          }
        },
        decoration: InputDecoration(
          labelText: 'الجنس',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.tealAccent),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Colors.teal, width: 2.0),
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'الرجاء اختيار الجنس';
          }
          return null;
        },
      ),
    );
  }

  Widget buildDateField(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: TextEditingController(text: DateFormat('yyyy-MM-dd').format(selectedDate)),
        readOnly: true,
        decoration: InputDecoration(
          labelText: 'تاريخ اليوم',
          hintText: 'تاريخ اليوم سيتم تعبئته تلقائيًا',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.black45, width: 2),
          ),
          suffixIcon: Icon(Icons.calendar_today, color: Colors.teal, size: 30),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.teal, width: 2),
          ),
        ),
        onTap: () async {
          DateTime? picked = await showDatePicker(
            context: context,
            initialDate: selectedDate,
            firstDate: DateTime(2000),
            lastDate: DateTime.now(),
          );
          if (picked != null && picked != selectedDate) {
            setState(() {
              selectedDate = picked;
            });
          }
        },
      ),
    );
  }

  Future<bool?> showConfirmationDialog(BuildContext context) async {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('تأكيد'),
          content: Text('هل تريد حفظ التقرير؟'),
          actions: [
            TextButton(
              child: Text('إلغاء'),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            TextButton(
              child: Text('تأكيد'),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );
  }
}
