import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';
class MyHomePage extends StatefulWidget {

  final String text;
  final int state;
  MyHomePage({required this.text,
  required this.state,
  });


  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  bool _isNavigating = false;
  String searchQuery = ""; // متغير لتخزين نص البحث
  List<FileSystemEntity> allFiles = []; // لتخزين جميع الملفات
  List<FileSystemEntity> filteredFiles = []; // لتخزين الملفات بعد البحث
  bool isDescending = true; // للتحكم في ترتيب الملفات
  late TextEditingController _controller;
  @override

  void initState() {
    super.initState();

    _loadFiles();
    if(widget.state==1)
      {
    _isNavigating = true;
    _controller = TextEditingController(text: widget.text); // إعداد النص في TextField

    // إضافة مستمع لتحديث النص
    _controller.addListener(() {
      // تحقق مما إذا كان النص فارغاً
      if (_controller.text.isEmpty) {
        Navigator.pop(context); // العودة إلى الصفحة الأولى
      }
    });}
  }
  @override
  void dispose() {
    _controller.dispose(); // تأكد من التخلص من المتحكم
    super.dispose();
  }

  // تحميل الملفات
  Future<void> _loadFiles() async {
    final files = await listSavedFiles();
    setState(() {
      allFiles = files;
      _sortFiles(); // ترتيب الملفات عند تحميلها
      filteredFiles = files; // في البداية، عرض كل الملفات
    });
  }
  Future<List<FileSystemEntity>> listSavedFiles() async {
    // الحصول على الدليل حيث تُحفظ الملفات
    final directory = await getApplicationDocumentsDirectory();
    // جلب قائمة بالملفات في الدليل
    final files = directory.listSync();
    // تصفية الملفات ذات الامتداد ".pdf" فقط
    final pdfFiles = files.where((file) => file.path.endsWith('.pdf')).toList();
    return pdfFiles;
  }
  Future<void> openPdf(File file) async {
    final url = file.path;
    await OpenFile.open(url);
  }
  void shareFile(File filePath) {

    if (filePath.existsSync()) {
      Share.shareFiles([filePath.path], text: 'Check out this file!');
    } else {
      print("File does not exist.");
    }
  }
  // دالة لتحديث نتائج البحث
  void updateSearchResults(String query) {
    setState(() {
      searchQuery = query;
      filteredFiles = allFiles
          .where((file) =>
      file.path.split('/').last.toLowerCase().contains(query.toLowerCase()) &&
          FileSystemEntity.isFileSync(file.path) && // التحقق مما إذا كان ملفًا
          file.path.toLowerCase().endsWith('.pdf'))
          .toList(); // تصفية الملفات بناءً على نص البحث
    });
  }
  // ترتيب الملفات حسب التاريخ
  void _sortFiles() {
    setState(() {
      filteredFiles.sort((a, b) {
        // تحقق مما إذا كان كل من a و b هو ملف
        if (FileSystemEntity.isFileSync(a.path) && FileSystemEntity.isFileSync(b.path)) {
          try {
            final aModified = File(a.path).lastModifiedSync();
            final bModified = File(b.path).lastModifiedSync();
            return isDescending ? bModified.compareTo(aModified) : aModified.compareTo(bModified);
          } catch (e) {
            print("Error retrieving last modified time: $e");
            return 0; // إذا حدث خطأ، نعتبرهما متساويين
          }
        } else {
          return 0; // إذا لم يكن أحدهما ملف، يرجع 0
        }
      });
    });
  }

  // تبديل ترتيب الملفات (تصاعدي/تنازلي)
  void _toggleSortOrder() {
    setState(() {
      isDescending = !isDescending;
      _sortFiles(); // إعادة ترتيب الملفات
    });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:widget.state == 0? null:AppBar(
        automaticallyImplyLeading: false,
        title: Text('تطبيق تشخيص الملاريا', style: Theme.of(context).textTheme.headline1),
        centerTitle: true,
        elevation: 4.0,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text('ابحث عن تقرير', style: Theme.of(context).textTheme.headline2),
            ),
            SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: TextField(
                autofocus: true,
                controller: widget.state == 1 ? _controller : null,
                onChanged: updateSearchResults,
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
            ),
            Expanded(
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
                      itemCount: filteredFiles.length,
                      itemBuilder: (context, index) {
                        final file = filteredFiles[index];
                        final fileName = file.path.split('/').last;

                        // التحقق مما إذا كان العنصر هو ملف
                        if (!FileSystemEntity.isFileSync(file.path)) {
                          return SizedBox.shrink(); // تجاهل المجلدات
                        }

                        // الحصول على تاريخ آخر تعديل للملف
                        final lastModified = File(file.path).lastModifiedSync();

                        // التصميم باستخدام Card و ListTile
                        return Card(
                          elevation: 2,
                          child: ListTile(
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
            ),
          ],
        ),
      ),
    );
  }
}
