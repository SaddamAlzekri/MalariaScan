import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:open_file/open_file.dart';
import 'searchreport.dart';
import 'class_profilescreen.dart';
import 'detections.dart';
import 'package:flutter_vision/flutter_vision.dart';
import 'package:share_plus/share_plus.dart';
class MalariaDiagnosisApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Malaria Diagnosis',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blueGrey,
        accentColor: Colors.teal,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        textTheme: const TextTheme(
          headline1: TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold, color: Colors.white),
          headline2: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold, color: Colors.teal),
          bodyText1: TextStyle(fontSize: 16.0, color: Colors.black54),
        ),
      ),
      home: MainScreen(),
    );
  }
}
class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}
class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final List<Widget> _pages = [
    HomePage(),
    MyHomePage(text:'',state:0 ,), // تأكد من أن لديك HomePage2 أو استبداله بأحد الصفحات الموجودة لديك
    ProfileScreen(), // تأكد من أن لديك ProfileScreen
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('تطبيق تشخيص الملاريا', style: Theme.of(context).textTheme.headline1),
        centerTitle: true,
        elevation: 4.0,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.insert_drive_file),
            label: 'التقارير ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'الاعدادات',
          ),
        ],
        currentIndex: _currentIndex,
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        elevation: 8.0,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _controller = TextEditingController();
  String searchQuery = ""; // متغير لتخزين نص البحث
  List<FileSystemEntity> allFiles = []; // لتخزين جميع الملفات
  bool isDescending = true;
  bool _isNavigating = false;
  @override
  void initState() {
    _loadFiles();
    super.initState();
    // إضافة مستمع لتحديث النص
    _controller.addListener(() {
      // تحقق مما إذا كان النص غير فارغ
      if (_controller.text.isNotEmpty && !_isNavigating) {
        _isNavigating = true;
        // انتقل إلى الصفحة الثانية مع النص
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MyHomePage(
              text: _controller.text,
              state: 1,
            ),
          ),
        ).then((value) {
          _isNavigating = false;
          // إعادة تعيين النص في TextField عند العودة
          _controller.clear();
        });
      }
    });
  }
  @override
  void dispose() {
    _controller.dispose(); // تأكد من التخلص من المتحكم
    super.dispose();
  }
  final picker = ImagePicker();
  Future<void> _pickImage(int cam_or_sto) async {
    XFile? pickedFile;
    // التحقق من مصدر الصورة (الكاميرا أو المعرض)
    if (cam_or_sto == 0) {
      pickedFile = await picker.pickImage(source: ImageSource.gallery);

    } else {
      pickedFile = await picker.pickImage(source: ImageSource.camera);
    }
    if(pickedFile!= null)
    {
      Navigator.push(
        context,
        MaterialPageRoute(
              builder: (context) => YoloImageV8(vision: FlutterVision(),cam_or_sto1: 1,pickedFile: pickedFile,),
        ),
      );
    }
  }
  Future<void> _loadFiles() async {
    final files = await listSavedFiles();
    setState(() {
      allFiles = files;
    });
  }
  void shareFile(File filePath) {
    if (filePath.existsSync()) {
      Share.shareFiles([filePath.path], text: 'Check out this file!');
    } else {
      print("File does not exist.");
    }
  }
  void _showOptionsMenu(BuildContext context, Offset offset, int index,File file,final lastModified) {
    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        offset.dx, // موضع المحور X
        offset.dy, // موضع المحور Y
        offset.dx + 1,
        offset.dy + 1,
      ),
      items: [
        PopupMenuItem(
          value: 'share',
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children:  [
              Container(
                  child: Icon(Icons.share, color: Colors.teal)), // أيقونة الحذف
              SizedBox(width: 8), // مسافة صغيرة بين الأيقونة والنص
              Text('مشاركة'),
            ],
          ),
        ),
      ],
    ).then((value) {
   if (value == 'share') {
        shareFile(file);
      }
    });
  }
  Future<List<FileSystemEntity>> listSavedFiles() async {
    final directory = await getApplicationDocumentsDirectory();
    // الحصول على جميع الملفات في الدليل
    final files = directory.listSync();
    final pdfFiles = files.where((file) => file.path.endsWith('.pdf')).toList();
    // تصفية الملفات فقط (تجاهل المجلدات)
    final onlyFiles = pdfFiles.where((file) => FileSystemEntity.isFileSync(file.path)).toList();
    // فرز الملفات بناءً على تاريخ التعديل (الأحدث أولاً)
    onlyFiles.sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
    // الحصول على آخر عشرة ملفات
    final lastTenFiles = onlyFiles.take(10).toList();
    return lastTenFiles;
  }
  Future<void> openPdf(File file) async {
    final url = file.path;
    await OpenFile.open(url);
  }
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ابحث عن تقرير', style: Theme.of(context).textTheme.headline2),
              SizedBox(height: 16),
              TextField(
                controller: _controller,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.search, color: Colors.teal),
                  hintText: 'ابحث عن تقرير',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: BorderSide(color: Colors.tealAccent),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: BorderSide(color: Colors.teal, width: 2.0),
                  ),
                ),
              ),
                  SizedBox(height: 16),
                  Text('الخيارات', style: Theme.of(context).textTheme.headline2),
                  SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      MaterialButton(
                        onPressed: () {
                          _pickImage(0);
                        },
                        child: CategoryIcon(icon: Icons.add_photo_alternate, label: 'تحميل صورة'),
                      ),

                      MaterialButton(
                        onPressed: () {
                          // اذهب إلى صفحة الكاميرا
                          _pickImage(1);
                        },
                        child: CategoryIcon(icon: Icons.add_a_photo, label: 'الكاميرا'),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
              Text('التقارير الاخيرة', style: Theme.of(context).textTheme.headline2),
                  Container(
                    height: 300,
                    child: FutureBuilder<List<FileSystemEntity>>(
                      future: listSavedFiles(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return Center(child: CircularProgressIndicator());
                        } else if (snapshot.hasError) {
                          return Center(child: Text('Error fetching files'));
                        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return Center(child: Text('No PDF files found'));
                        } else {
                          return ListView.builder(
                            itemCount: allFiles.length,
                            itemBuilder: (context, index) {
                              final file = allFiles[index];
                              final fileName = file.path.split('/').last;
                              final lastModified = File(file.path).lastModifiedSync();
                              return Card(
                                elevation: 2,
                                child: ListTile(
                                  contentPadding: EdgeInsets.all(0),
                                  leading: Icon(Icons.description, color: Colors.teal), // لون الأيقونة
                                  title: Text(fileName), // استخدام اسم الملف
                                  subtitle: Text('تاريخ التعديل: $lastModified'), // عرض تاريخ التعديل
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton(
                                        onPressed: () {
                                          openPdf(File(file.path)); // فتح ملف PDF
                                        },
                                        child: Text('فتح', style: TextStyle(color: Colors.teal)),
                                      ),
                                      GestureDetector(
                                          onTapDown: (TapDownDetails details) {
                                            // الحصول على الموضع  للنقرة
                                            Offset globalPosition = details.globalPosition;
                                            // عرض قائمة الخيارات عند الموضع الحالي
                                            _showOptionsMenu(context, globalPosition, index,File(file.path), lastModified);
                                          },
                                          child: IconButton(
                                            icon: Icon(Icons.more_vert,color: Colors.teal,),
                                            onPressed: () {
                                              // إذا كنت تحتاج إلى تنفيذ أي شيء إضافي عند الضغط على الزر.
                                            },
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        }
                      },
                    ),
                  ),],
          ),
        ),
      ),
    );
  }
}
class CategoryIcon extends StatelessWidget {
  final IconData icon;
  final String label;

  const CategoryIcon({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(12.0),
          decoration: BoxDecoration(
            color: Colors.teal,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                spreadRadius: 2,
                blurRadius: 5,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 32.0),
        ),
        SizedBox(height: 8),
        Text(label, style: TextStyle(color: Colors.teal)),
      ],
    );
  }
}
