import 'dart:convert';

import 'package:bwcimagescanner/Api/api.dart';
import 'package:bwcimagescanner/Provider/user_data_provider.dart';
import 'package:bwcimagescanner/Screens/Authentication/login.dart';

import 'package:bwcimagescanner/Widgets/custom_loader.dart';
import 'package:bwcimagescanner/Widgets/images_grid.dart';
import 'package:bwcimagescanner/Widgets/widget.dart';
import 'package:bwcimagescanner/utils/app_routes.dart';
import 'package:bwcimagescanner/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../QRScreen/qr_screen.dart';

class DetailScreen extends StatefulWidget {
  final String? code, id;
  final bool isScan;
  final bool isMerge;
  final VoidCallback? function;

  const DetailScreen(
      {Key? key,
      required this.code,
      required this.id,
      required this.isScan,
      required this.isMerge,
      required this.function})
      : super(key: key);

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  @override
  Widget build(BuildContext context) {
    var userData = Provider.of<UserDataProvider>(context).userData;
    var selectedSociety =
        Provider.of<SelectedSoceityProvider>(context).selectedSoceity;

    return widget.isMerge
        ? mergePage(userData)
        : detailPage(selectedSociety, userData);
  }

  Widget mergePage(userData) {
    return Scaffold(
      appBar: BaseAppBar(
          title: "Merge Info",
          appBar: AppBar(),
          automaticallyImplyLeading: true,
          widgets: const [],
          appBarHeight: 50),
      body: Center(
        child: FutureBuilder(
          future: Api.getSocietyInformation(widget.code, widget.id,
              userData["data"]["oauth"]["access_token"]),
          builder: (BuildContext context, AsyncSnapshot snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              if (snapshot.data != null && snapshot.data.statusCode == 200) {
                final convertedData = jsonDecode(snapshot.data.body);

                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    children: [
                      LottieBuilder.network(
                        "https://assets9.lottiefiles.com/packages/lf20_taqzxgdf.json",
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            text: convertedData["data"]["verification"]
                                    ["reg_number"]
                                .toString(),
                            fontWeight: FontWeight.bold,
                          ),
                          const Icon(Icons.arrow_forward_outlined),
                          CustomText(
                            text: convertedData["data"]["verification"]
                                    ["merge_into_reg"]
                                .toString(),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 40,
                      ),
                      CustomButton(
                        buttonColor: primaryColor,
                        text: "Capture Images",
                        function: () {
                          KRoutes.pop(context);
                          KRoutes.pop(context);
                          widget.function!();
                        },
                        textColor: kWhite,
                      )
                    ],
                  ),
                );
              } else if (snapshot.data.statusCode == 501) {
                logoutUser();
                return const CustomText(text: "Token Expired login again");
              } else {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    LottieBuilder.asset(
                      "assets/notVerified.json",
                      repeat: false,
                      width: MediaQuery.of(context).size.width / 2,
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    const CustomText(
                      text: "Sorry no Merge data found",
                      fontsize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    const SizedBox(
                      height: 40,
                    ),
                    CustomButton(
                        buttonColor: primaryColor,
                        text: "Next",
                        textColor: kWhite,
                        function: () {
                          KRoutes.pop(context);
                          if (widget.isScan == true) {
                            KRoutes.push(
                                context,
                                QRScreen(
                                  isMerge: widget.isMerge,
                                  function: widget.function,
                                ));
                          }
                        })
                  ],
                );
              }
            } else {
              return const CustomLoader();
            }
          },
        ),
      ),
    );
  }

  Widget detailPage(String? selectedSociety, userData) {
    return Scaffold(
      appBar: BaseAppBar(
          title: "Verification Screen",
          appBar: AppBar(),
          automaticallyImplyLeading: true,
          widgets: const [],
          appBarHeight: 50),
      body: Center(
        child: FutureBuilder(
          future: Api.getSocietyInformation(widget.code, widget.id,
              userData["data"]["oauth"]["access_token"]),
          builder: (BuildContext context, AsyncSnapshot snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              if (snapshot.data != null && snapshot.data.statusCode == 200) {
                final convertedData = jsonDecode(snapshot.data.body);

                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const CustomText(
                            text: "Project name:",
                            fontWeight: FontWeight.bold,
                          ),
                          CustomText(
                            text: selectedSociety.toString().substring(
                                  0,
                                  selectedSociety.toString().indexOf('@'),
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const CustomText(
                            text: "Registration number:",
                            fontWeight: FontWeight.bold,
                          ),
                          CustomText(
                            text: convertedData["data"]["verification"]
                                    ["reg_number"]
                                .toString(),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const CustomText(
                            text: "Name:",
                            fontWeight: FontWeight.bold,
                          ),
                          CustomText(
                              text: convertedData["data"]["verification"]
                                      ["member_name"]
                                  .toString())
                        ],
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const CustomText(
                            text: "Serial no:",
                            fontWeight: FontWeight.bold,
                          ),
                          CustomText(
                              text: convertedData["data"]["verification"]
                                      ["serial_no"]
                                  .toString())
                        ],
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const CustomText(
                            text: "Form no:",
                            fontWeight: FontWeight.bold,
                          ),
                          CustomText(
                              text: convertedData["data"]["verification"]
                                      ["form_no"]
                                  .toString())
                        ],
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const CustomText(
                            text: "Plot size:",
                            fontWeight: FontWeight.bold,
                          ),
                          CustomText(
                              text: convertedData["data"]["verification"]
                                      ["plot_size"]
                                  .toString())
                        ],
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const CustomText(
                            text: "Security code :",
                            fontWeight: FontWeight.bold,
                          ),
                          CustomText(
                              text: convertedData["data"]["verification"]
                                      ["security_code"]
                                  .toString())
                        ],
                      ),
                      const Divider(),
                      const SizedBox(
                        height: 5,
                      ),
                      Expanded(
                          child: ImageGrid(
                        convertedData: convertedData,
                        userData: userData,
                      )),
                    ],
                  ),
                );
              } else if (snapshot.data.statusCode == 501) {
                logoutUser();
                return const CustomText(text: "Token Expired login again");
              } else {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    LottieBuilder.asset(
                      "assets/notVerified.json",
                      repeat: false,
                      width: MediaQuery.of(context).size.width / 2,
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    const CustomText(
                      text: "Sorry no data found",
                      fontsize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    const SizedBox(
                      height: 40,
                    ),
                    CustomButton(
                        buttonColor: primaryColor,
                        text: "Next",
                        textColor: kWhite,
                        function: () {
                          KRoutes.pop(context);
                          if (widget.isScan == true) {
                            KRoutes.push(
                                context,
                                QRScreen(
                                  isMerge: widget.isMerge,
                                  function: widget.function,
                                ));
                          }
                        })
                  ],
                );
              }
            } else {
              return const CustomLoader();
            }
          },
        ),
      ),
    );
  }

  logoutUser() async {
    SharedPreferences user = await SharedPreferences.getInstance();
    user.clear();
    logout();
    Fluttertoast.showToast(msg: "Token Expired, Please Login again");
  }

  logout() {
    Provider.of<LoginInfoProvider>(context, listen: false)
        .changeLoginStatus(false);
    KRoutes.pushAndRemoveUntil(context, const Login());
  }
}
