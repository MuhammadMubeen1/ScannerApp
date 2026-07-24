package com.example.bwcimagescanner;

import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.util.Base64;

import androidx.annotation.NonNull;

import org.opencv.android.OpenCVLoader;
import org.opencv.android.Utils;
import org.opencv.core.Core;
import org.opencv.core.CvType;
import org.opencv.core.Mat;
import org.opencv.core.Size;
import org.opencv.imgproc.Imgproc;

import java.io.ByteArrayOutputStream;
import java.util.ArrayList;

import io.flutter.Log;
import io.flutter.embedding.android.FlutterFragmentActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterFragmentActivity {
    String path;
    private static final String CHANNEL_METHOD_FINGERPRINT="com.example.bwcimagescanner/method_channel";
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), CHANNEL_METHOD_FINGERPRINT).setMethodCallHandler(
                (call, result) -> {
                    if ("colorMagic".equals(call.method)) {
                        path = call.argument("imagePath");
                        Bitmap bitmap= BitmapFactory.decodeFile(path);
                        final String status;
                        if (!OpenCVLoader.initDebug()) {
                            status = "Unable to load OpenCV!";
                            Log.e("OpenCV", status);
                            result.success(status);
                        }
                        else {
                           byte[] image= ProcessImage(bitmap);
                           String encodedfile = new String(Base64.encode(image, Base64.NO_WRAP));
                           result.success(encodedfile);
                        }

                    } else {
                        result.error("UNAVAILABLE", "Not implemented", "Try again");
                    }
                }
        );
    }

    private byte[] ProcessImage(Bitmap bitmap)
    {
        Mat mat=new Mat();
        Utils.bitmapToMat(bitmap,mat);
        ArrayList<Mat> dst = new ArrayList<>(3);
        ArrayList<Mat> normalResult = new ArrayList<>(3);
         int height=bitmap.getHeight();
                int width=bitmap.getWidth();
        Core.split(mat,dst);
        for (Mat plane:dst)
        {
            Mat kernel = Imgproc.getStructuringElement(Imgproc.MORPH_RECT, new Size((2*2)+1, (2*2)+1));
            Mat dilated_img = new Mat();
            Imgproc.dilate(plane,dilated_img,kernel);
            Mat bg_img=new Mat();
            Imgproc.medianBlur(dilated_img,bg_img,51);
            Mat diff_img=new Mat();
            Core.absdiff(plane,bg_img,diff_img);
            Core.bitwise_not( diff_img, diff_img );
            Mat norm_img=new Mat();
            Core.normalize(diff_img,norm_img,0,255,Core.NORM_MINMAX, CvType.CV_8UC1);
            normalResult.add(norm_img);
        }
            Mat normalPhoto=new Mat();
            Core.merge(normalResult,normalPhoto);
        Utils.matToBitmap(normalPhoto,bitmap);
        bitmap=Bitmap.createScaledBitmap(bitmap,1500,2000,true);
        ByteArrayOutputStream stream=new ByteArrayOutputStream();
        bitmap.compress(Bitmap.CompressFormat.JPEG,40,stream);
        return stream.toByteArray();
    }
}
