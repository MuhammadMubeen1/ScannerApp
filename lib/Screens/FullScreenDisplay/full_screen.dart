import 'dart:convert';

import 'package:bwcimagescanner/Widgets/widget.dart';
import 'package:flutter/material.dart';

class FullScreenImage extends StatelessWidget {
  final dynamic image;
  final bool uploadedImage;
  const FullScreenImage(
      {Key? key, required this.image, this.uploadedImage = false})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BaseAppBar(
          title: "Image Preview",
          appBar: AppBar(),
          widgets: const [],
          automaticallyImplyLeading: true,
          appBarHeight: 50),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.1,
          maxScale: 10,
          child: uploadedImage
              ? Image.memory(
                  base64Decode(image),
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: double.infinity,
                )
              : Image.network(
                  image,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, object, R) {
                    return const CustomText(text: "Unable to load Image");
                  },
                ),
        ),
      ),
    );
  }
}
