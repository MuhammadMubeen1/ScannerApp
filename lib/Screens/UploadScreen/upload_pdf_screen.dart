import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bwcimagescanner/Provider/upload_image_list_provider.dart';
import 'package:bwcimagescanner/Widgets/widget.dart';
import 'package:bwcimagescanner/utils/app_routes.dart';
import 'package:bwcimagescanner/utils/utils.dart';
import 'package:cool_alert/cool_alert.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../Api/api.dart';

class UploadPdfImageScreen extends StatefulWidget {
  final Map<dynamic, dynamic> userData;
  final String id;
  final String fileType;
  final dynamic refreshScreen;
  const UploadPdfImageScreen(
      {Key? key,
      required this.userData,
      required this.id,
      required this.refreshScreen,
      required this.fileType})
      : super(key: key);

  @override
  State<UploadPdfImageScreen> createState() => _UploadPdfImageScreenState();
}

class _UploadPdfImageScreenState extends State<UploadPdfImageScreen> {
  bool buildingCheck = false;
  late List<int> bytes;
  late File pdfFile;
  @override
  Widget build(BuildContext context) {
    List<dynamic> uploadList = context.watch<UploadImageListProvider>().images;
    return WillPopScope(
      onWillPop: () async {
        Provider.of<UploadImageListProvider>(context, listen: false)
            .emptyImageList();
        return true;
      },
      child: Scaffold(
        floatingActionButton: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: CustomButton(
            buttonColor: primaryColor,
            text: "Upload Image",
            height: 50,
            function: () async {
              CoolAlert.show(
                  context: context,
                  barrierDismissible: false,
                  type: CoolAlertType.loading,
                  lottieAsset: "assets/loader.json");

              final StreamedResponse response = await Api.uploadImagePdf(
                  token: widget.userData["data"]["oauth"]["access_token"],
                  id: widget.id,
                  path: pdfFile.path,
                  fileType: widget.fileType);

              if (response.statusCode == 200) {
                popPages();
              } else {
                showError("error", "invalid response");
              }
            },
            textColor: kWhite,
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        appBar: BaseAppBar(
            title: "Image Preview",
            appBar: AppBar(),
            automaticallyImplyLeading: true,
            leading: InkWell(
              onTap: () {
                Provider.of<UploadImageListProvider>(context, listen: false)
                    .emptyImageList();
                KRoutes.pop(context);
              },
              child: const Icon(
                Icons.arrow_back_ios,
                size: 15,
                color: Colors.black,
              ),
            ),
            widgets: [
              InkWell(
                  onTap: () {
                    setState(() {});
                  },
                  child: const Icon(
                    Icons.refresh,
                    color: kblack,
                  ))
            ],
            appBarHeight: 50),
        body: Column(
          children: [
            Expanded(
                child: buildingCheck
                    ? Container()
                    : PdfPreview(
                        useActions: false,
                        build: (format) => _generatePdf(format, uploadList))),
            const SizedBox(
              height: 10,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                CustomButton(
                    buttonColor: primaryColor,
                    text: "Cancel",
                    textColor: kWhite,
                    invert: true,
                    width: MediaQuery.of(context).size.width / 2.5,
                    function: () {
                      Provider.of<UploadImageListProvider>(context,
                              listen: false)
                          .emptyImageList();
                      KRoutes.pop(context);
                    }),
                CustomButton(
                  buttonColor: primaryColor,
                  text: "next",
                  textColor: kWhite,
                  invert: true,
                  function: () async {
                    XFile? photos = await ImagePicker()
                        .pickImage(source: ImageSource.camera);
                    if (photos != null) {
                      updateImages(photos);
                    }
                  },
                  width: MediaQuery.of(context).size.width / 2.5,
                )
              ],
            ),
            const SizedBox(
              height: 80,
            ),
          ],
        ),
      ),
    );
  }

  Future<Uint8List> _generatePdf(PdfPageFormat format, List uploadList) async {
    final pdf = pw.Document(version: PdfVersion.pdf_1_5, compress: true);

    for (var element in uploadList) {
      final showimage = pw.MemoryImage(base64Decode(element["file"]));

      pdf.addPage(
        pw.Page(
          pageFormat: format,
          build: (context) {
            return pw.Center(
              child: pw.Image(showimage, fit: pw.BoxFit.contain),
            );
          },
        ),
      );
    }
    bytes = await pdf.save();
    Directory appDocumentsDirectory =
        await getApplicationDocumentsDirectory(); // 1
    String appDocumentsPath = appDocumentsDirectory.path; // 2
    String filePath = '$appDocumentsPath/output.pdf'; // 3
    pdfFile = await File(filePath).writeAsBytes(bytes);
    return pdf.save();
  }

  popPages() {
    Provider.of<UploadImageListProvider>(context, listen: false)
        .emptyImageList();
    KRoutes.pop(context);
    Navigator.pop(context, widget.refreshScreen());
  }

  showError(String title, String text) {
    KRoutes.pop(context);
    CoolAlert.show(
        context: context,
        type: CoolAlertType.error,
        lottieAsset: "assets/error.json",
        title: title,
        text: text);
  }

  updateImages(XFile photos) async {
    CroppedFile? croppedFile = await ImageCropper().cropImage(
      sourcePath: photos.path,
      aspectRatioPresets: [
        CropAspectRatioPreset.square,
        CropAspectRatioPreset.ratio3x2,
        CropAspectRatioPreset.original,
        CropAspectRatioPreset.ratio4x3,
        CropAspectRatioPreset.ratio16x9
      ],
      uiSettings: [
        AndroidUiSettings(
            toolbarTitle: 'Cropper',
            toolbarColor: primaryColor,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false),
        IOSUiSettings(
          title: 'Cropper',
        ),
        WebUiSettings(
          context: context,
        ),
      ],
    );
    saveFile() async {
      await Provider.of<UploadImageListProvider>(context, listen: false)
          .updateImageList(croppedFile!);
    }

    await saveFile();
  }
}
