import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bwcimagescanner/Screens/FullScreenDisplay/full_screen.dart';
import 'package:bwcimagescanner/Screens/QRScreen/qr_screen.dart';
import 'package:bwcimagescanner/Screens/UploadScreen/upload_pdf_screen.dart';
import 'package:bwcimagescanner/Widgets/custom_button.dart';
import 'package:bwcimagescanner/Widgets/custom_text.dart';
import 'package:bwcimagescanner/utils/app_routes.dart';
import 'package:bwcimagescanner/utils/utils.dart';
import 'package:cool_alert/cool_alert.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:path/path.dart' as p;
import '../Api/api.dart';
import '../Api/functionality.dart';
import '../Provider/upload_image_list_provider.dart';
import '../Screens/UploadScreen/upload_screen.dart';

class ImageGrid extends StatefulWidget {
  final Map convertedData;
  final Map<dynamic, dynamic> userData;
  const ImageGrid(
      {Key? key, required this.convertedData, required this.userData})
      : super(key: key);

  @override
  State<ImageGrid> createState() => _ImageGridState();
}

class _ImageGridState extends State<ImageGrid> {
  final TextEditingController _controller = TextEditingController();
  int? selectedIndex;
  List fileFormats = [
    {
      "name": "File",
      "lottie":
          "https://assets1.lottiefiles.com/private_files/lf30_a5ghwfwe.json"
    },
    {
      "name": "Transfer",
      "lottie": "https://assets8.lottiefiles.com/packages/lf20_pbdrsjah.json"
    },
    {
      "name": "APR",
      "lottie": "https://assets1.lottiefiles.com/packages/lf20_7fmryqpe.json"
    },
    {
      "name": "Merging",
      "lottie": "https://assets9.lottiefiles.com/packages/lf20_taqzxgdf.json"
    },
    {
      "name": "Possession",
      "lottie": "https://assets1.lottiefiles.com/packages/lf20_fVZbXa.json"
    },
    {
      "name": "Other",
      "lottie": "https://assets3.lottiefiles.com/packages/lf20_xykizcsz.json"
    }
  ];
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Api.getImages(
          widget.userData["data"]["oauth"]["access_token"],
          widget.convertedData["data"]["verification"]["scan_log_id"]
              .toString()),
      builder: (BuildContext context, AsyncSnapshot snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (snapshot.data != null && snapshot.data.statusCode == 200) {
            var cvtData = jsonDecode(snapshot.data.body);
            return DefaultTabController(
              length: (cvtData["data"]["existing_images"] as Map).keys.length,
              initialIndex: selectedIndex ?? 0,
              child: Scaffold(
                appBar: AppBar(
                  title: const CustomText(
                    text: "All Data",
                    fontsize: 20,
                  ),
                  centerTitle: true,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  automaticallyImplyLeading: false,
                  bottom: TabBar(
                      labelColor: kblack,
                      isScrollable: true,
                      tabs: (cvtData["data"]["existing_images"] as Map)
                          .keys
                          .map((e) => Tab(
                                text: capitalize(e),
                              ))
                          .toList()),
                ),
                bottomNavigationBar: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 5),
                  child: CustomButton(
                    height: 50,
                    buttonColor: primaryColor,
                    text: "Upload Images",
                    function: () async {
                      showDialog(
                        context: context,
                        builder: (context) {
                          return AlertDialog(
                            title:
                                const CustomText(text: "Select a File Format"),
                            content: SizedBox(
                              width: MediaQuery.of(context).size.width * .7,
                              child: GridView.builder(
                                shrinkWrap: true,
                                itemCount: fileFormats.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                        childAspectRatio: 0.8,
                                        crossAxisCount: 2),
                                itemBuilder: (context, index) {
                                  return InkWell(
                                    onTap: () async {
                                      if (fileFormats[index]["name"] !=
                                          "Merging") {
                                        selectedIndex = index;
                                        KRoutes.pop(context);
                                        XFile? photos = await ImagePicker()
                                            .pickImage(
                                                source: ImageSource.camera);

                                        if (photos != null) {
                                          pushPage(photos, selectedIndex);
                                        }
                                      } else {
                                        showDialog(
                                          context: context,
                                          builder: (context) {
                                            return AlertDialog(
                                              title: const CustomText(
                                                  text:
                                                      "Select QR or Enter REG"),
                                              content: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  CustomButton(
                                                      buttonColor: primaryColor,
                                                      text: "Scan QR",
                                                      textColor: kWhite,
                                                      function: () {
                                                        KRoutes.pop(context);
                                                        KRoutes.push(
                                                            context,
                                                            QRScreen(
                                                              isMerge: true,
                                                              function: () {
                                                                KRoutes.pop(
                                                                    context);
                                                                Functionality
                                                                    .openDialogue(
                                                                        context,
                                                                        _controller,
                                                                        true,
                                                                        () async {
                                                                  selectedIndex =
                                                                      index;
                                                                  XFile?
                                                                      photos =
                                                                      await ImagePicker().pickImage(
                                                                          source:
                                                                              ImageSource.camera);

                                                                  if (photos !=
                                                                      null) {
                                                                    pushPage(
                                                                        photos,
                                                                        selectedIndex);
                                                                  }
                                                                });
                                                              },
                                                            ));
                                                      }),
                                                  const SizedBox(
                                                    height: 15,
                                                  ),
                                                  CustomButton(
                                                    buttonColor: primaryColor,
                                                    text: "Enter Reg No",
                                                    function: () {
                                                      KRoutes.pop(context);
                                                      Functionality
                                                          .openDialogue(
                                                              context,
                                                              _controller,
                                                              true, () async {
                                                        selectedIndex = index;
                                                        XFile? photos =
                                                            await ImagePicker()
                                                                .pickImage(
                                                                    source: ImageSource
                                                                        .camera);

                                                        if (photos != null) {
                                                          pushPage(photos,
                                                              selectedIndex);
                                                        }
                                                      });
                                                    },
                                                    textColor: kWhite,
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        );
                                      }
                                    },
                                    child: Card(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          LottieBuilder.network(
                                            fileFormats[index]["lottie"],
                                            width: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.2,
                                            fit: BoxFit.contain,
                                          ),
                                          CustomText(
                                              text: fileFormats[index]["name"]),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      );
                    },
                    textColor: kWhite,
                  ),
                ),
                body: TabBarView(
                    children: (cvtData["data"]["existing_images"] as Map)
                        .keys
                        .map((e) => dynamicFiles(cvtData, e))
                        .toList()),
              ),
            );
          } else {
            return Center(
                child: CustomButton(
              buttonColor: primaryColor,
              height: 50,
              text: "Try Again",
              function: () => setState(() {}),
              textColor: kWhite,
            ));
          }
        } else {
          return GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
            ),
            itemCount: 6,
            itemBuilder: (BuildContext context, int index) {
              return Shimmer.fromColors(
                baseColor: kGrey.withOpacity(0.3),
                highlightColor: kGrey,
                child: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: kGrey.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              );
            },
          );
        }
      },
    );
  }

  Widget dynamicFiles(cvtData, String name) {
    return (cvtData["data"]["existing_images"][name].length == 0)
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                LottieBuilder.asset(
                  "assets/empty.json",
                  width: MediaQuery.of(context).size.width / 2,
                  repeat: false,
                ),
                const CustomText(text: "No images found")
              ],
            ),
          )
        : GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
            ),
            itemCount: cvtData["data"]["existing_images"][name].length,
            itemBuilder: (BuildContext context, int index) {
              if (!(p.extension(cvtData["data"]["existing_images"][name][index]
                      ["images"]) ==
                  ".pdf")) {
                return InkWell(
                  onTap: () => KRoutes.push(
                      context,
                      FullScreenImage(
                          image: cvtData["data"]["existing_images"][name][index]
                              ["images"])),
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: kGrey.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.network(
                        cvtData["data"]["existing_images"][name][index]
                            ["images"],
                        errorBuilder: (context, object, R) {
                          return const Center(
                            child: CustomText(
                              text: "Invalid Image",
                            ),
                          );
                        },
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                );
              } else {
                return InkWell(
                  onTap: () {
                    openFile(
                        url: cvtData["data"]["existing_images"][name][index]
                            ["images"],
                        fileName: "bwcpdf");
                  },
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: kGrey.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Image.asset(
                            "assets/pdf.png",
                            height: 50,
                          ),
                          CustomText(
                              text: cvtData["data"]["existing_images"][name]
                                      [index]["name"]
                                  .toString())
                        ],
                      ),
                    ),
                  ),
                );
              }
            },
          );
  }

  pushPage(XFile photos, selectedIndex) async {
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
    popAlert() {
      KRoutes.pop(context);
      if (selectedIndex == 0) {
        KRoutes.push(
            context,
            UploadImageScreen(
              userData: widget.userData,
              id: widget.convertedData["data"]["verification"]["scan_log_id"]
                  .toString(),
              refreshScreen: () => setState(() {}),
            ));
      } else {
        KRoutes.push(
          context,
          UploadPdfImageScreen(
            userData: widget.userData,
            id: widget.convertedData["data"]["verification"]["scan_log_id"]
                .toString(),
            refreshScreen: () => setState(() {}),
            fileType: fileFormats[selectedIndex]["name"],
          ),
        );
      }
    }

    CoolAlert.show(
        context: context,
        barrierDismissible: false,
        type: CoolAlertType.loading,
        lottieAsset: "assets/loader.json");

    saveFile() async {
      await Provider.of<UploadImageListProvider>(context, listen: false)
          .updateImageList(croppedFile!);
    }

    await saveFile();
    popAlert();
  }

  Future openFile({required String url, String? fileName}) async {
    PermissionStatus storageStatus = await Permission.storage.status;

    if (storageStatus.isDenied) {
      await Permission.manageExternalStorage.request();
      await Permission.storage.request().then((value) {
        if (value.isDenied) {
          Fluttertoast.showToast(msg: "Please enable storage permission");
        }
      });
    } else if (storageStatus.isPermanentlyDenied) {
      Fluttertoast.showToast(
          msg: "Please enable storage permission from settings");
    } else {
      CoolAlert.show(
          context: context,
          type: CoolAlertType.loading,
          lottieAsset: "assets/loader.json");
      final file = await downloadFile(url, fileName);
      if (file == null) {
        popAlert();
        Fluttertoast.showToast(
            msg: "File didn't download",
            backgroundColor: Colors.red,
            textColor: kWhite);
      } else {
        popAlert();
        OpenFilex.open(file.path);
      }
    }
  }

  popAlert() {
    KRoutes.pop(context);
  }

  Future<File?> downloadFile(String url, String? fileName) async {
    try {
      if (await Permission.storage.isGranted) {
        late final String appStorage;
        if (Platform.isIOS) {
          final path = await getApplicationDocumentsDirectory();
          appStorage = path.path;
        } else {
          final path = await getApplicationDocumentsDirectory();
          appStorage = path.path;
        }

        final file = File("$appStorage/$fileName.pdf");
        final response = await Dio().get(url,
            options: Options(
                responseType: ResponseType.bytes,
                followRedirects: false,
                receiveTimeout: 0));
        final raf = file.openSync(mode: FileMode.write);
        raf.writeFromSync(response.data);
        await raf.close();
        return file;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  String capitalize(string) {
    return "${string[0].toUpperCase()}${string.substring(1).toLowerCase()}";
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
