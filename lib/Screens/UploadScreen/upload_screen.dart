import 'dart:convert';

import 'package:bwcimagescanner/Provider/upload_image_list_provider.dart';
import 'package:bwcimagescanner/Screens/FullScreenDisplay/full_screen.dart';
import 'package:bwcimagescanner/Widgets/widget.dart';
import 'package:bwcimagescanner/utils/app_routes.dart';
import 'package:bwcimagescanner/utils/utils.dart';
import 'package:cool_alert/cool_alert.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../Api/api.dart';

class UploadImageScreen extends StatefulWidget {
  final Map<dynamic, dynamic> userData;
  final String id;
  final dynamic refreshScreen;
  const UploadImageScreen(
      {Key? key,
      required this.userData,
      required this.id,
      required this.refreshScreen})
      : super(key: key);

  @override
  State<UploadImageScreen> createState() => _UploadImageScreenState();
}

class _UploadImageScreenState extends State<UploadImageScreen> {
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

              final response = await Api.uploadImage(
                  token: widget.userData["data"]["oauth"]["access_token"],
                  id: widget.id,
                  imageList: uploadList);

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
            widgets: const [],
            appBarHeight: 50),
        body: Column(
          children: [
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                ),
                itemCount: uploadList.length,
                itemBuilder: (BuildContext context, int index) {
                  return InkWell(
                    onTap: () => KRoutes.push(
                        context,
                        FullScreenImage(
                          image: uploadList[index]["file"],
                          uploadedImage: true,
                        )),
                    child: Container(
                      margin: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: kWhite,
                          boxShadow: [
                            BoxShadow(
                                offset: const Offset(0, 0),
                                blurRadius: 2,
                                spreadRadius: 2,
                                color: kGrey.withOpacity(0.2))
                          ]),
                      child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.memory(
                            base64Decode(uploadList[index]["file"]),
                            height: MediaQuery.of(context).size.height * 0.7,
                            width: MediaQuery.of(context).size.width,
                            fit: BoxFit.cover,
                          )),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(
              height: 10,
            ),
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
