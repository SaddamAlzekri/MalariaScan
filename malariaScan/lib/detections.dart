import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'dart:async';
import 'package:flutter_vision/flutter_vision.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:ui' as ui;
import 'report.dart';

import 'package:image/image.dart' as img;
class YoloImageV8 extends StatefulWidget {
  final FlutterVision vision; // استخدام النموذج المحلي بدلاً من الشبكة
  int cam_or_sto1;
  XFile? pickedFile;

  YoloImageV8(
      {Key? key,
      required this.vision,
      required this.cam_or_sto1,
      required this.pickedFile})
      : super(key: key);

  @override
  State<YoloImageV8> createState() => _YoloImageV8State();
}

class ImageData {
  Uint8List imageBytes;
  ui.Image uiImage;
  List<dynamic>? detections;
  double imageWidth;
  double imageHeight;
  String statusMessage;

  ImageData({
    required this.imageBytes,
    required this.uiImage,
    this.detections,
    required this.imageWidth,
    required this.imageHeight,
    this.statusMessage = '',
  });
}

class _YoloImageV8State extends State<YoloImageV8> {
  late ScrollController _scrollController;
  int state = 1;
  int flag = 0;
  bool _isVisible = false;
  int count = 0;
  List<int> detection_not_done = [];
  String malariatype = "";
  int f = 0, m = 0, o = 0, v = 0;
  List<int> arrayCount = [];
  List<int> detection_done = [];
  late List<Map<String, dynamic>> yoloResults;

  List<ImageData> _imagesData = [];
  File? imageFile;
  int imageHeight = 1;
  int imageWidth = 1;
  bool isLoaded = false;
  final picker = ImagePicker();
  List<dynamic>? detections;

  void _scrollToItem(int index) {
    double position = index * MediaQuery.of(context).size.height / (1.23);
    print(position);
    _scrollController.animateTo(
      position,
      duration: Duration(seconds: 1),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _pickImage(int type) async {
    XFile? pickedFile;
    // التحقق من مصدر الصورة (الكاميرا أو المعرض)
    if (type == 0) {
      pickedFile = await picker.pickImage(source: ImageSource.gallery);
    } else if (type == 1) {
      pickedFile = await picker.pickImage(source: ImageSource.camera);
    }
    // إذا تم اختيار صورة
    if (pickedFile != null) {
      Uint8List imageBytes = await pickedFile.readAsBytes();
      // تحميل الصورة باستخدام مكتبة image
      img.Image? image = img.decodeImage(imageBytes);
      if (image != null) {
        // تغيير حجم الصورة إلى الحجم المطلوب (على سبيل المثال 416x416)
        img.Image resizedImage = img.copyResize(image, width: 640, height: 640);
        // تحويل الصورة المعدلة إلى Uint8List مرة أخرى
        Uint8List resizedImageBytes = Uint8List.fromList(img.encodePng(resizedImage));
        // تحميل الصورة المحجّمة كـ ui.Image
        ui.Image uiImage = await _loadUiImage(resizedImageBytes);
        // تحديث الحالة مع الصورة الجديدة
        setState(() {
          _imagesData.add(ImageData(
            imageBytes: resizedImageBytes,
            uiImage: uiImage,
            imageWidth: uiImage.width.toDouble(),
            imageHeight: uiImage.height.toDouble(),
            statusMessage: 'تم اختيار الصورة بنجاح!',
          ));
          detection_done.add(0);
          arrayCount.add(0);
        });
      }
    }
  }
  add() async {
    Uint8List? imageBytes = await widget.pickedFile?.readAsBytes();
    ui.Image uiImage = await _loadUiImage(imageBytes!);
    detection_done.add(0);
    arrayCount.add(0);
    setState(() {
      _imagesData.add(ImageData(
        imageBytes: imageBytes,
        uiImage: uiImage,
        imageWidth: uiImage.width.toDouble(),
        imageHeight: uiImage.height.toDouble(),
        statusMessage: 'تم اختيار الصورة بنجاح!',
      ));
    });
  }
  Future<ui.Image> _loadUiImage(Uint8List imageBytes) async {
    final Completer<ui.Image> completer = Completer();
    final img = MemoryImage(imageBytes);
    img.resolve(ImageConfiguration()).addListener(
      ImageStreamListener((ImageInfo image, bool synchronousCall) {
        completer.complete(image.image);
      }),
    );
    return await completer.future;
  }
  Future<void> _uploadAndProcessImage(int index) async {
    ImageData imageData = _imagesData[index];
    setState(() {
      imageData.statusMessage = 'جاري معالجة الصورة...';
    });
    if (_imagesData[index] == null) return; // التحقق من وجود صورة
    //yoloResults.clear();
    Uint8List byte = await imageData.imageBytes; // قراءة الصورة كـ bytes
    final image =
        await decodeImageFromList(byte); // فك شفرة الصورة للحصول على أبعادها
    imageHeight = image.height;
    imageWidth = image.width;
    // تحليل الصورة باستخدام النموذج المحلي
    detections = await widget.vision.yoloOnImage(
        bytesList: byte,
        imageHeight: image.height,
        imageWidth: image.width,
        iouThreshold: 0.8,
        confThreshold: 0.3,
        classThreshold: 0.3);
    if (detections != null) {
      setState(() {
        imageData.statusMessage = 'تمت معالجة الصورة بنجاح!';
        imageData.detections = detections;
      });
      detection_done[index] = 1;
      test_image();
      if (state == 1) {
        setState(() {
          _isVisible = false;
        });
      }
      for (var detection in detections!) {
        String tag = detection['tag'].toString().trim();
        print(tag);
        if (tag == "p-falciparum")
          f = f + 1;
        else if (detection['tag'].toString() == "p-malariae")
          m = m + 1;
        else if (detection['tag'].toString() == "p-ovale")
          o = o + 1;
        else if (detection['tag'].toString() == "p-vivax") v = v + 1;
      }
      count = f + m + o + v;
      int max1, max2;
      max1 = m;
      max2 = v;
      if (f >= m) max1 = f;
      if (o >= v) max2 = o;
      if (max1 <= max2) {
        malariatype = "p-ovale";
        if (v > o) malariatype = "p-vivax";
      } else {
        malariatype = "p-falciparum";
        if (m > f) malariatype = "p-malariae";
      }
      f = m = o = v = 0;
      arrayCount[index] = count;
      print(
          "resvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv");
      print(arrayCount);
      count = 0;
    } else {
      setState(() {
        imageData.statusMessage = "لم يتم اكتشاف أي كائنات.";
      });
    }
  }
  void _deleteImage(int index) {
    setState(() {
      _imagesData.removeAt(index);
      detection_done.removeAt(index);
      print("fffffff");
      arrayCount.removeAt(index);
    });
    test_image();
  }
  void _showOptionsMenu(BuildContext context, Offset offset, int index) {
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
          value: 'delete',
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(child: Icon(Icons.delete, color: Colors.teal)),
              // أيقونة الحذف
              SizedBox(width: 8),
              // مسافة صغيرة بين الأيقونة والنص
              Text('حذف'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'replace',
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Icon(Icons.swap_horiz, color: Colors.blue), // أيقونة الاستبدال
              SizedBox(width: 8),
              Text('استبدال'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'cancel',
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Icon(Icons.cancel, color: Colors.grey), // أيقونة الإلغاء
              SizedBox(width: 8),
              Text('إلغاء'),
            ],
          ),
        ),
      ],
    ).then((value) {
      if (value == 'delete') {
        _deleteImage(index);
        if (_imagesData.isEmpty) {
          Navigator.pop(context); // إذا كانت الصور فارغة، أغلق الشاشة
        }
      } else if (value == 'replace') {
        _replaceImage(index);
      }
    });
  }
  int cam_or_sto = 0;
  Future<void> _replaceImage(int index) async {
    XFile? pickedFile;
    // التحقق من مصدر الصورة (الكاميرا أو المعرض)
    if (cam_or_sto == 0) {
      pickedFile = await picker.pickImage(source: ImageSource.gallery);
    } else {
      pickedFile = await picker.pickImage(source: ImageSource.camera);
    }
    // إذا تم اختيار صورة
    if (pickedFile != null) {
      Uint8List imageBytes = await pickedFile.readAsBytes();
      ui.Image uiImage = await _loadUiImage(imageBytes);
      setState(() {
        _imagesData[index] = ImageData(
          imageBytes: imageBytes,
          uiImage: uiImage,
          imageWidth: uiImage.width.toDouble(),
          imageHeight: uiImage.height.toDouble(),
          statusMessage: 'تم استبدال الصورة بنجاح!',
        );
        detection_done[index] = 0;
        arrayCount[index] = 0;
        print(arrayCount.length);
        print(arrayCount[index]);
        countcell();
      });
    }
  }
  String countcell() {
    int sum = 0;
    for (int i = 0; i < arrayCount.length; i++) {
      print(arrayCount.length);
      sum += arrayCount[i];
      print(arrayCount[i]);
    }
    print(
        "ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd");
    print(sum);
    if (sum <= 10 && sum >= 1)
      return "خفيف";
    else if (sum <= 100 && sum > 10)
      return "متوسط";
    else if (sum == 0) {
      print("غير مصاب ");
      malariatype = "غير مصاب ";
      print("غير مصاب ");
      return "غير مصاب ";
    }
    return "حاده";
  }
  test_image() {
    print("dddddddddddddddddddddddddddddddddddddddfdffgggg");
    print(state);
    state = 1;
    detection_not_done.clear();
    for (int i = 0; i < detection_done.length; i++) {
      if (detection_done[i] != 1) {
        state = 0;
        print("in if state=========1");

        detection_not_done.add(i);
        //i=detection_done.length+1;
      }
      else
        _isVisible=false;
    }
  }
  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    loadYoloModel().then((value) {
      setState(() {
        _scrollController;
        yoloResults = [];
        isLoaded = true;
      });
    });
    add(); // استدعاء الدالة عند بدء تشغيل الصفحة
  }
  @override
  void dispose() async {
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.grey[200], // تغيير لون الخلفية
      appBar: AppBar(
        title: Text('تطبيق تشخيص الملاريا',style:TextStyle(fontSize: 23.0,
            fontWeight: FontWeight.bold, color: Colors.white),),
        centerTitle: true,
        elevation: 4.0,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        // إضافة زر في AppBar
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Expanded(
            child: _imagesData.isNotEmpty
                ? ListView.builder(
                    controller: _scrollController,
                    itemCount: _imagesData.length,
                    itemBuilder: (context, index) {
                      ImageData imageData = _imagesData[index];
                      return Card(
                        margin: EdgeInsets.all(1.0),
                        child: Column(
                          children: [
                            Stack(
                              children: [
                                Container(
                                  width: double.infinity,
                                  height: 520,
                                  child: imageData.uiImage != null
                                      ? CustomPaint(
                                          painter: DetectionPainter(
                                            image: imageData.uiImage,
                                            detections:
                                            imageData.detections ?? [],
                                            imageWidth: imageData.imageWidth,
                                            imageHeight: imageData.imageHeight,
                                          ),
                                        )
                                      : Container(),
                                ),
                                Positioned(
                                  child: GestureDetector(
                                    onTapDown: (TapDownDetails details) {
                                      // الحصول على الموضع  للنقرة
                                      Offset globalPosition =
                                          details.globalPosition;
                                      // عرض قائمة الخيارات عند الموضع الحالي
                                      _showOptionsMenu(
                                          context, globalPosition, index);
                                    },
                                    child: IconButton(
                                      icon: Icon(
                                        Icons.more_vert,
                                        color: Colors.white,
                                      ),
                                      onPressed: () {
                                        // إذا كنت تحتاج إلى تنفيذ أي شيء إضافي عند الضغط على الزر.
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                imageData.statusMessage,
                                style: TextStyle(
                                    color: Colors.teal,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                ElevatedButton(
                                  onPressed: () =>
                                      _uploadAndProcessImage(index),
                                  style: ElevatedButton.styleFrom(
                                    primary: Colors.teal,
                                    onPrimary: Colors.white,
                                  ),
                                  child: Text('معالجة الصورة'),
                                ),
                              ],
                            ),
                            SizedBox(height: 10),
                          ],
                        ),
                      );
                    },
                  )
                : const Center(
                    child: Text(
                      'لم يتم اختيار أي صور بعد.',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  ),
          ),
          Row(
            children: [
              Padding(
                padding: EdgeInsets.all(10),
                child: TextButton(
                  onPressed: () {
                    test_image();
                    print("gggggggggggggggggggggggggggggggggggg");
                    print(state);
                    if (state == 1) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MedicalReportView(
                            disease: countcell() == "غير مصاب "
                                ? "غير مصاب "
                                : malariatype,
                            severity: countcell(),
                            notes: "غير مصاب " == countcell() ? "غير مصاب " : "note",
                          ),
                        ),
                      );
                    } else {
                      if (_isVisible == false) {
                        setState(() {
                          _isVisible = true;
                        });
                        _scrollToItem(detection_not_done[flag]);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('هناك صوره او اكثر لم ينم معالجتها'),
                            backgroundColor: Colors.teal,
                          ),
                        );
                      } else {
                        print("fffffffffffffffffffffffffffffffffffffff");
                        print(flag);
                        if (flag == 0)
                          flag = 0;
                        else {
                          print(detection_not_done.length);
                          setState(() {
                            flag = flag - 1;
                          });
                        }
                        _scrollToItem(detection_not_done[flag]);
                      }
                    }
                  },
                  style: ButtonStyle(
                    backgroundColor:
                        MaterialStateProperty.all<Color>(Colors.teal),
                    padding: MaterialStateProperty.all<EdgeInsets>(
                        EdgeInsets.all(8)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    // لتجنب تمدد الـ Row بالكامل
                    children: [
                      // الأيقونة تتغير بناءً على قيمة _isVisible
                      _isVisible
                          ? const Icon(Icons.arrow_upward,
                              color: Colors.white) // أيقونة للسابق
                          : const Icon(Icons.save, color: Colors.white),
                      // أيقونة للحفظ
                      const SizedBox(width: 8),
                      // مسافة صغيرة بين الأيقونة والنص

                      // النص يتغير بناءً على قيمة _isVisible
                      _isVisible
                          ? const Text(
                              "السابق",
                              style: TextStyle(color: Colors.white),
                            )
                          : const Text(
                              "حفظ",
                              style: TextStyle(color: Colors.white),
                            ),
                    ],
                  ),
                ),
              ),
              Visibility(
                visible: _isVisible, // إذا كان true يظهر الزر، إذا false يختفي
                child: TextButton(
                  onPressed: () {
                    print(detection_not_done.length);
                    if (detection_not_done.length == flag + 1) {
                      print("ffffffggggggggffffffffffffffff");
                      flag = flag;
                    } else {
                      print("lllllllllllllllllllllllllllllllllllllllll");
                      flag = flag + 1;
                      _scrollToItem(detection_not_done[flag]);
                    }
                  },
                  style: ButtonStyle(
                    backgroundColor:
                        MaterialStateProperty.all<Color>(Colors.teal),
                    padding: MaterialStateProperty.all<EdgeInsets>(
                        EdgeInsets.all(8)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    // لتجنب التمدد الكامل للزر
                    children: const [
                      Icon(Icons.arrow_downward, color: Colors.white), // الأيقونة
                      SizedBox(width: 8), // مسافة صغيرة بين الأيقونة والنص
                      Text(
                        "التالي ",
                        style: TextStyle(color: Colors.white),
                      ), // النص
                    ],
                  ),
                ),
              ),
            ],
          )
        ],
      ),
      floatingActionButton: SpeedDial(
        icon: Icons.menu,
        // الأيقونة الرئيسية
        backgroundColor: Colors.teal,
        // لون خلفية الزر الرئيسي
        foregroundColor: Colors.white,
        // لون الأيقونة
        activeBackgroundColor: Colors.deepPurpleAccent,
        // لون خلفية الزر عند تفعيله
        activeForegroundColor: Colors.white,
        // لون الأيقونة عند تفعيل الزر
        buttonSize: const Size(60.0, 60.0),
        // حجم الزر الرئيسي
        childrenButtonSize: const Size(65.0, 65.0),
        // حجم الأزرار الفرعية
        visible: true,
        curve: Curves.bounceIn,
        // حركة الزر
        overlayColor: Colors.black,
        // لون التعتيم الخلفي
        overlayOpacity: 0.5,
        // شفافية التعتيم
        children: [
          SpeedDialChild(
            child:
                const Icon(Icons.add_a_photo, color: Colors.white, size: 32.0),
            backgroundColor: Colors.teal,
            // الخلفية للأزرار الفرعية
            foregroundColor: Colors.white,
            // اللون داخل الأيقونة
            label: 'الكاميرا',
            labelStyle: const TextStyle(fontSize: 18.0),
            onTap: () {
              _pickImage(1); // وظيفية الزر
            },
          ),
          SpeedDialChild(
            child: const Icon(Icons.add_photo_alternate,
                color: Colors.white, size: 32.0),
            backgroundColor: Colors.teal,
            // نفس لون الخلفية
            foregroundColor: Colors.white,
            // لون الأيقونة داخل الزر الفرعي
            label: 'تحميل صورة',
            labelStyle: const TextStyle(fontSize: 18.0),
            onTap: () {
              _pickImage(0); // نفس الوظيفة
            },
          ),
        ],
      ),
    );
  }
  Future<void> loadYoloModel() async {
    // تحميل النموذج من الملفات المحلية بدلاً من الشبكة
    await widget.vision.loadYoloModel(
      labels: 'assets/labels.txt',
      modelPath: 'assets/last_float16.tflite',
      modelVersion: "yolov8",
      quantization: false,
      numThreads: 2,
      useGpu: true,
    );
    setState(() {
      isLoaded = true;
    });
  }
}

class DetectionPainter extends CustomPainter {
  final ui.Image image;
  final List<dynamic> detections;
  final double imageWidth;
  final double imageHeight;

  DetectionPainter({
    required this.image,
    required this.detections,
    required this.imageWidth,
    required this.imageHeight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    final textPainter = TextPainter(
      textAlign: TextAlign.left,
      textDirection: ui.TextDirection.ltr,
    );

    // رسم الصورة
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final imgRect =
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    canvas.drawImageRect(image, imgRect, rect, Paint());
    // رسم المربعات والتسميات
    for (var detection in detections) {
      // الوصول إلى المربع والتسمية
      final box = detection['box'] as List<dynamic>;
      final tag = detection['tag'].toString();
      final confidence = (box[4] as double) * 100;
      // استخراج إحداثيات المربع
      final xMin = (box[0] as double) * size.width / imageWidth;
      final yMin = (box[1] as double) * size.height / imageHeight;
      final xMax = (box[2] as double) * size.width / imageWidth;
      final yMax = (box[3] as double) * size.height / imageHeight;

      // إنشاء التسمية مع نسبة الثقة
      final label = '$tag  %${confidence.toInt()}';
      final rect = Rect.fromLTRB(xMin, yMin, xMax, yMax);
      canvas.drawRect(rect, paint);

      // حساب حجم النص لرسم خلفية سوداء شفافة
      textPainter.text = TextSpan(
        text: label,
        style: TextStyle(color: Colors.white, fontSize: 14),
      );
      textPainter.layout();

      Paint textBackgroundPaint = Paint()
        ..color = Colors.black.withOpacity(0.6);

      double textWidth = textPainter.width + 4; // إضافة padding
      double textHeight = textPainter.height + 2;

      // رسم الخلفية السوداء خلف النص
      canvas.drawRect(
        Rect.fromLTWH(xMin, yMin - textHeight, textWidth, textHeight),
        textBackgroundPaint,
      );

      // رسم النص
      textPainter.paint(canvas, Offset(xMin + 2, yMin - textHeight + 1));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
