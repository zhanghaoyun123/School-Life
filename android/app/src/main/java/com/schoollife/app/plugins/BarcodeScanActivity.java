// 条形码扫描 Activity（原生相机预览 + ML Kit 实时识别）
// 流程：onCreate → 申请相机权限 → CameraX 绑定预览 + ImageAnalysis → ML Kit 识别 → 命中后 invokeMethod 回传 → finish
package com.schoollife.app.plugins;

import android.Manifest;
import android.app.Activity;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.Bundle;
import android.view.Gravity;
import android.widget.FrameLayout;
import android.widget.TextView;
import android.widget.Toast;

import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;
import androidx.camera.core.CameraSelector;
import androidx.camera.core.ImageAnalysis;
import androidx.camera.core.ImageProxy;
import androidx.camera.core.Preview;
import androidx.camera.lifecycle.ProcessCameraProvider;
import androidx.camera.view.PreviewView;
import androidx.core.app.ActivityCompat;
import androidx.core.content.ContextCompat;

import com.google.common.util.concurrent.ListenableFuture;
import com.google.mlkit.vision.barcode.BarcodeScanner;
import com.google.mlkit.vision.barcode.BarcodeScannerOptions;
import com.google.mlkit.vision.barcode.BarcodeScanning;
import com.google.mlkit.vision.barcode.common.Barcode;
import com.google.mlkit.vision.common.InputImage;

import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.atomic.AtomicBoolean;

import io.flutter.plugin.common.MethodChannel;

public class BarcodeScanActivity extends AppCompatActivity {
    private static final int CAMERA_PERMISSION_REQUEST = 1001;
    // 静态 channel 用于扫码命中后回传到 Flutter 端
    private static MethodChannel staticChannel;
    // 当前 Activity 实例（调试用）
    private static BarcodeScanActivity instance;

    private PreviewView previewView;
    private BarcodeScanner scanner;
    private ExecutorService cameraExecutor;
    // 防止多次回调
    private final AtomicBoolean handled = new AtomicBoolean(false);

    /**
     * 启动扫码 Activity。
     * @param activity 当前 Flutter 宿主 Activity
     * @param channel  MethodChannel，用于识别完成后回传结果
     */
    public static void start(Activity activity, MethodChannel channel) {
        staticChannel = channel;
        Intent intent = new Intent(activity, BarcodeScanActivity.class);
        activity.startActivity(intent);
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        instance = this;

        // 根布局：相机预览 + 顶部提示
        FrameLayout root = new FrameLayout(this);
        previewView = new PreviewView(this);
        root.addView(previewView, new FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT));

        // 顶部提示文字
        TextView hint = new TextView(this);
        hint.setText("将条形码/二维码对准取景框");
        hint.setTextColor(0xFFFFFFFF);
        hint.setBackgroundColor(0x80000000);
        hint.setPadding(40, 20, 40, 20);
        FrameLayout.LayoutParams hintParams = new FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.WRAP_CONTENT,
                FrameLayout.LayoutParams.WRAP_CONTENT);
        hintParams.gravity = Gravity.TOP | Gravity.CENTER_HORIZONTAL;
        hintParams.topMargin = 80;
        root.addView(hint, hintParams);

        setContentView(root);

        cameraExecutor = Executors.newSingleThreadExecutor();

        // 配置 ML Kit：支持 QR / Code128 / Code39 / EAN-13 / EAN-8
        BarcodeScannerOptions options = new BarcodeScannerOptions.Builder()
                .setBarcodeFormats(
                        Barcode.FORMAT_QR_CODE,
                        Barcode.FORMAT_CODE_128,
                        Barcode.FORMAT_CODE_39,
                        Barcode.FORMAT_EAN_13,
                        Barcode.FORMAT_EAN_8)
                .build();
        scanner = BarcodeScanning.getClient(options);

        // 检查并申请相机权限
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.CAMERA)
                == PackageManager.PERMISSION_GRANTED) {
            startCamera();
        } else {
            ActivityCompat.requestPermissions(this,
                    new String[]{Manifest.permission.CAMERA},
                    CAMERA_PERMISSION_REQUEST);
        }
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, @NonNull String[] permissions,
                                           @NonNull int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (requestCode == CAMERA_PERMISSION_REQUEST) {
            if (grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                startCamera();
            } else {
                Toast.makeText(this, "需要相机权限", Toast.LENGTH_SHORT).show();
                finish();
            }
        }
    }

    /**
     * 启动 CameraX 绑定 Preview + ImageAnalysis 生命周期。
     * ImageAnalysis 每帧回调后由 ML Kit 异步处理。
     */
    private void startCamera() {
        ListenableFuture<ProcessCameraProvider> cameraProviderFuture =
                ProcessCameraProvider.getInstance(this);

        cameraProviderFuture.addListener(() -> {
            try {
                ProcessCameraProvider cameraProvider = cameraProviderFuture.get();

                // 相机预览
                Preview preview = new Preview.Builder().build();
                preview.setSurfaceProvider(previewView.getSurfaceProvider());

                // 图像分析（KEEP_ONLY_LATEST 避免背压堆积）
                ImageAnalysis analysis = new ImageAnalysis.Builder()
                        .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
                        .build();

                analysis.setAnalyzer(cameraExecutor, imageProxy -> handleImage(imageProxy));

                cameraProvider.bindToLifecycle(this, CameraSelector.DEFAULT_BACK_CAMERA,
                        preview, analysis);
            } catch (Exception e) {
                e.printStackTrace();
                Toast.makeText(this, "相机启动失败: " + e.getMessage(), Toast.LENGTH_SHORT).show();
                finish();
            }
        }, ContextCompat.getMainExecutor(this));
    }

    /**
     * 处理 CameraX 推过来的每一帧图像。
     * 命中第一个条形码后通过 atomic compare-and-set 抢占结果并结束 Activity。
     */
    private void handleImage(ImageProxy imageProxy) {
        if (handled.get()) {
            imageProxy.close();
            return;
        }
        @SuppressWarnings("UnsafeOptInUsageError")
        InputImage image = InputImage.fromMediaImage(
                imageProxy.getImage(), imageProxy.getImageInfo().getRotationDegrees());
        scanner.process(image)
                .addOnSuccessListener(barcodes -> {
                    if (!barcodes.isEmpty() && handled.compareAndSet(false, true)) {
                        String value = barcodes.get(0).getRawValue();
                        runOnUiThread(() -> {
                            if (staticChannel != null) {
                                staticChannel.invokeMethod("onResult", value);
                            }
                            finish();
                        });
                    }
                })
                .addOnCompleteListener(task -> imageProxy.close());
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        if (scanner != null) scanner.close();
        if (cameraExecutor != null) cameraExecutor.shutdown();
        instance = null;
    }
}
