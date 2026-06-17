// OCR 文字识别 Plugin（Phase 3 降级方案 3.2-FB）
// 类名保持 PaddleOcrPlugin 以兼容 Flutter 端 Service 名称；
// 内部使用 ML Kit Text Recognition（Latin + Chinese 16.0.x）替代 Paddle-Lite。
// MethodChannel: "com.schoollife.app/ocr"
//
// 接口：
//   - recognizeFromPath({path: String}) -> String  // 异步返回识别结果
//   - recognizeFromCamera() -> 不支持，请使用图片模式
package com.schoollife.app.plugins.paddle;

import android.app.Activity;
import android.net.Uri;
import androidx.annotation.NonNull;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.embedding.engine.plugins.activity.ActivityAware;
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

import com.google.mlkit.vision.common.InputImage;
import com.google.mlkit.vision.text.Text;
import com.google.mlkit.vision.text.TextRecognition;
import com.google.mlkit.vision.text.TextRecognizer;
import com.google.mlkit.vision.text.chinese.ChineseTextRecognizerOptions;
import com.google.mlkit.vision.text.latin.TextRecognizerOptions;

import java.io.File;
import java.io.IOException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

public class PaddleOcrPlugin implements FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler {
    private static final String CHANNEL = "com.schoollife.app/ocr";

    private MethodChannel channel;
    private Activity activity;

    // 中文优先；如需回退拉丁文可另启 client
    private TextRecognizer chineseRecognizer;
    private TextRecognizer latinRecognizer;
    // 后台线程池（ML Kit 内部已自带线程池，这里用于回调 dispatch）
    private final ExecutorService executor = Executors.newSingleThreadExecutor();

    @Override
    public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
        channel = new MethodChannel(binding.getBinaryMessenger(), CHANNEL);
        channel.setMethodCallHandler(this);
        // 懒加载：实例化两个识别器（中文为主，拉丁为辅）
        chineseRecognizer = TextRecognition.getClient(
                new ChineseTextRecognizerOptions.Builder().build());
        latinRecognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS);
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
        if (call.method.equals("recognizeFromPath")) {
            String path = call.argument("path");
            if (path == null || path.isEmpty()) {
                result.error("INVALID_ARG", "path 不能为空", null);
                return;
            }
            recognizeFromPath(path, result);
        } else if (call.method.equals("recognizeFromCamera")) {
            // 简化版：不实现相机实时识别。请使用图片选择模式。
            result.error("UNSUPPORTED", "请使用图片识别模式（recognizeFromPath）", null);
        } else {
            result.notImplemented();
        }
    }

    /**
     * 从文件路径加载图片并执行 OCR。
     * 优先使用中文识别器；若识别结果为空再回退拉丁文识别器。
     */
    private void recognizeFromPath(String path, @NonNull MethodChannel.Result result) {
        if (activity == null) {
            result.error("NO_ACTIVITY", "Activity not attached", null);
            return;
        }
        try {
            Uri uri = Uri.fromFile(new File(path));
            InputImage image = InputImage.fromFilePath(activity, uri);

            // 优先中文识别
            chineseRecognizer.process(image)
                    .addOnSuccessListener(visionText -> {
                        String text = visionText.getText();
                        if (text != null && !text.trim().isEmpty()) {
                            result.success(text);
                        } else if (latinRecognizer != null) {
                            // 回退：拉丁文识别
                            latinRecognizer.process(image)
                                    .addOnSuccessListener(lt -> result.success(lt.getText()))
                                    .addOnFailureListener(e -> result.error("OCR_ERROR",
                                            e.getMessage() == null ? "latin recognize failed" : e.getMessage(), null));
                        } else {
                            result.success("");
                        }
                    })
                    .addOnFailureListener(e -> result.error("OCR_ERROR",
                            e.getMessage() == null ? "chinese recognize failed" : e.getMessage(), null));
        } catch (IOException e) {
            result.error("OCR_ERROR", "无法读取图片: " + e.getMessage(), null);
        } catch (Exception e) {
            result.error("OCR_ERROR", e.getMessage() == null ? "unknown" : e.getMessage(), null);
        }
    }

    @Override
    public void onAttachedToActivity(@NonNull ActivityPluginBinding binding) {
        this.activity = binding.getActivity();
    }

    @Override
    public void onDetachedFromActivity() {
        this.activity = null;
    }

    @Override
    public void onReattachedToActivityForConfigChanges(@NonNull ActivityPluginBinding binding) {
        this.activity = binding.getActivity();
    }

    @Override
    public void onDetachedFromActivityForConfigChanges() {
        this.activity = null;
    }

    @Override
    public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
        if (channel != null) {
            channel.setMethodCallHandler(null);
        }
        if (chineseRecognizer != null) {
            chineseRecognizer.close();
            chineseRecognizer = null;
        }
        if (latinRecognizer != null) {
            latinRecognizer.close();
            latinRecognizer = null;
        }
        executor.shutdown();
    }
}
