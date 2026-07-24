import 'dart:convert';
import 'dart:io';

import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;

class Api {
  static String baseUrl = "http://epicupload.bwcapp.net/api/";
  static login({
    required String username,
    required String password,
  }) async {
    var response = await http.post(
        Uri.parse(
          "${baseUrl}scan/login",
        ),
        body: {
          "username": username,
          "password": password,
        });

    return response;
  }

  static signUp({
    required String phone,
    required String email,
    required String password,
    required String mobile,
    required String name,
  }) async {
    var response = await http
        .post(Uri.parse("${baseUrl}scan/verification-contact"), headers: {
      "token": 'z^`&KyZ((m5WH"{k'
    }, body: {
      "phone": phone,
      "email": email,
      "password": password,
      "mobile": mobile,
      "name": name,
    });
    return response;
  }

  static getSocieties() async {
    try {
      var response = await http.get(
        Uri.parse("${baseUrl}scan/get-societies"),
      );
      return response;
    } on SocketException {
      throw const SocketException("No internet");
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  static getSocietyInformation(code, id, token) async {
    try {
      var response = await http.get(
          Uri.parse("${baseUrl}scan/scancode?$code&society_id=$id"),
          headers: {
            "last_login_token": token,
          });

      return response;
    } on SocketException {
      throw const SocketException("No internet");
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  static getImages(String token, String id) async {
    try {
      var response = await http.get(
          Uri.parse("${baseUrl}scan/existing-images?scan_log_id=$id"),
          headers: {
            "last_login_token": token,
          });
      return response;
    } on SocketException {
      throw const SocketException("No internet");
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  static uploadImage(
      {required String token,
      required String id,
      required List imageList}) async {
    try {
      var requestBody = {
        "scan_log_id": id,
        "images": json.encoder.convert(imageList),
        "file_type": "file"
      };
      var response = await http.post(Uri.parse("${baseUrl}scan/scan-images"),
          headers: {
            "last_login_token": token,
          },
          body: requestBody);

      return response;
    } on SocketException {
      throw const SocketException("No internet");
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  static uploadImagePdf(
      {required String token,
      required String id,
      required String path,
      required String fileType}) async {
    try {
      var url = Uri.parse("${baseUrl}scan/scan-images");
      Map<String, String> headers = {"last_login_token": token};
      var request = http.MultipartRequest('POST', url);
      request.files.add(http.MultipartFile('images',
          File(path).readAsBytes().asStream(), File(path).lengthSync(),
          filename: path.split("/").last));
      request.fields['file_type'] = fileType.toLowerCase();
      request.fields['scan_log_id'] = id;
      request.headers.addAll(headers);
      var res = await request.send();
      return res;
    } on SocketException {
      throw const SocketException("No internet");
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    }
  }
}
