package com.schoollife.app;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import com.schoollife.app.plugins.BarcodePlugin;
import com.schoollife.app.plugins.paddle.PaddleOcrPlugin;

public class MainActivity extends FlutterActivity {
    @Override
    public void configureFlutterEngine(FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        // 注册 Phase 3 原生插件
        flutterEngine.getPlugins().add(new BarcodePlugin());
        flutterEngine.getPlugins().add(new PaddleOcrPlugin());
    }
}
