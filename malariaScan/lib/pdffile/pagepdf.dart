
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'cccc.dart';

pw.Widget buildPdfPage(pw.Font arabicFont,sick invoice) {
  return pw.Directionality(
    textDirection: pw.TextDirection.rtl,
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        // العنوان الرئيسي
        pw.Row(
          children: [
            pw.Expanded(
              child: pw.Container(
                color: PdfColors.teal,
                height: 100,
                child: pw.Center(
                  child: pw.Text(
                    'تقرير الفحص الطبي',
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                      font: arabicFont,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 20),
        // قسم المعلومات الشخصية
        pw.Text(
          'معلومات المريض:',
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, font: arabicFont),
        ),
        pw.SizedBox(height: 10),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.start,
                      children: [
                        pw.Container(
                          width: 150,
                          height: 30,
                          padding: const pw.EdgeInsets.only(right: 25),
                          child: pw.Text(
                           " العمر: "+invoice.age.toString()+"",
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: arabicFont),
                          ),
                        ),
                        pw.Container(
                          width: 120,
                          height: 30,
                          child: pw.Text(
                           "الجنس: "+ invoice.gander+"",
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: arabicFont),
                          ),
                        ),
                        pw.Container(
                          width: 220,
                          height: 30,
                          padding: const pw.EdgeInsets.only(right: 15),
                          child: pw.Text(
                            "الاسم:"+ invoice.name+"",
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: arabicFont),
                          ),
                        ),
                      ],
                    ),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.Container(
              width: 220,
              height: 30,
              padding: const pw.EdgeInsets.only(right: 5),
              child: pw.Text(
                " التاريخ: "+ invoice.datetoday+"",
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: arabicFont),
              ),
            ),
          ],
        ),

        pw.SizedBox(height: 10),
        pw.SizedBox(height: 20),
        // قسم البيانات الطبية
        pw.Text(
          'البيانات الطبية:',
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, font: arabicFont),
        ),
        pw.SizedBox(height: 10),
        pw.Table(
          border: pw.TableBorder.all(),
          children: [
            pw.TableRow(
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.all(8.0),
                  child: pw.Align(
  alignment: pw.Alignment.center, // توسيط النص
  child: pw.Text(
                    'حده المرض ',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: arabicFont),
                  ),)
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(8.0),
                  child: pw.Align(
  alignment: pw.Alignment.center, // توسيط النص
  child: pw.Text(
                    'النوع ',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: arabicFont),
                  ),)
                ),

                pw.Padding(
                  padding: const pw.EdgeInsets.all(8.0),
                  child: pw.Align(
                    alignment: pw.Alignment.center, // توسيط النص
                    child: pw.Align(
  alignment: pw.Alignment.center, // توسيط النص
  child: pw.Text(
                      'نوع الفحص',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: arabicFont),
                    ),
                  ),
                ),)
              ],
            ),
            pw.TableRow(
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.all(8.0),
                  child:pw.Align(
                  alignment: pw.Alignment.center, // توسيط النص
                  child: pw.Text(
                    ''+invoice.states,
                    style: pw.TextStyle(font: arabicFont),
                  ),)
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(8.0),
                  child:pw.Align(
  alignment: pw.Alignment.center, // توسيط النص
  child: pw.Text(
                    ''+invoice.malariatype,
                    style: pw.TextStyle(font: arabicFont),
                  ),)
                ),

                pw.Padding(
                  padding: const pw.EdgeInsets.all(8.0),
                  child: pw.Align(
  alignment: pw.Alignment.center, // توسيط النص
  child: pw.Text(
                    'الملاريا ',
                    style: pw.TextStyle(font: arabicFont),
                  ),)
                ),
              ],
            ),

          ],
        ),
        pw.SizedBox(height: 20),
        // التوصيات الطبية
        pw.Text(
          'الملاحظات :',
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, font: arabicFont),
        ),
        pw.SizedBox(height: 10),
        pw.Text(
          ''+invoice.anynote,
          style: pw.TextStyle(fontSize: 14, color: PdfColors.black, font: arabicFont),
        ),
        pw.SizedBox(height: 20),
        // التوقيع
        pw.Text(
          'التوقيع :',
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, font: arabicFont),
        ),
        pw.SizedBox(height: 10),
        pw.Text(
          '',
          style: pw.TextStyle(fontSize: 14, color: PdfColors.black, font: arabicFont),
        ),
      ],
    ),
  );
}
