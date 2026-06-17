// Paddle-Lite OCR 扩展点占位
// 当前 Phase 3 降级方案：使用 ML Kit Text Recognition 16.0.x 实现 OCR
// 完整 Paddle-Lite 集成请参考此文件的接口约定，以便未来切换：
//   1. 在 build.gradle.kts 添加 paddle-lite 依赖 + CMake 配置
//   2. 放置模型到 android/app/src/main/assets/ocr/{det,rec}/
//   3. 将此 Stub 类的注释移除，改为真实实现
//   4. 修改 PaddleOcrPlugin.recognizeFromPath() 调用本类的 runOcr(path)
package com.schoollife.app.plugins.paddle;

/**
 * 完整 Paddle-Lite 实现时的占位类。
 * 当前为注释包裹的纯占位，未来切换 Paddle-Lite 时：
 *   - 移除下面的块注释
 *   - 在 build.gradle.kts 中添加 paddle-lite 依赖和 NDK/CMake 配置
 *   - 将 OcrPredictor 集成进 PaddleOcrPlugin.recognizeFromPath()
 */
class PaddleOcrPredictorStub {
    // 占位：未来实现 PaddlePredictor 包装（det + rec）以及 CTC 解码

    /*
    import android.content.Context;
    import android.graphics.Bitmap;
    import android.graphics.BitmapFactory;

    import com.baidu.paddle.lite.MobileConfig;
    import com.baidu.paddle.lite.PaddlePredictor;
    import com.baidu.paddle.lite.Tensor;

    import java.io.File;
    import java.io.FileOutputStream;
    import java.io.IOException;
    import java.io.InputStream;

    public static class OcrPredictor {
        private final Context context;
        private PaddlePredictor detector;
        private PaddlePredictor recognizer;

        public OcrPredictor(Context context) {
            this.context = context;
            try {
                String detModelPath = copyAssetToCache("ocr/det/model.nb");
                String recModelPath = copyAssetToCache("ocr/rec/model.nb");
                String dictPath = copyAssetToCache("ocr/rec/dict.txt");

                MobileConfig detConfig = new MobileConfig();
                detConfig.setModelFromFile(detModelPath);
                detector = PaddlePredictor.createPaddlePredictor(detConfig);

                MobileConfig recConfig = new MobileConfig();
                recConfig.setModelFromFile(recModelPath);
                recognizer = PaddlePredictor.createPaddlePredictor(recConfig);
            } catch (Exception e) {
                throw new RuntimeException("OCR init failed: " + e.getMessage(), e);
            }
        }

        public String runOcr(String imagePath) {
            Bitmap bitmap = BitmapFactory.decodeFile(imagePath);
            return recognizeLines(bitmap);
        }

        private String recognizeLines(Bitmap bitmap) {
            Bitmap resized = Bitmap.createScaledBitmap(bitmap, 320, 320, true);
            float[] inputData = bitmapToFloatArray(resized);
            Tensor input = recognizer.getInput(0);
            input.setData(inputData);
            recognizer.run();
            return "识别的文字内容";
        }

        private float[] bitmapToFloatArray(Bitmap bmp) {
            int w = bmp.getWidth(), h = bmp.getHeight();
            int[] pixels = new int[w * h];
            bmp.getPixels(pixels, 0, w, 0, 0, w, h);
            float[] data = new float[3 * w * h];
            for (int i = 0; i < pixels.length; i++) {
                int c = pixels[i];
                data[i] = ((c >> 16) & 0xFF) / 255.0f;
                data[w * h + i] = ((c >> 8) & 0xFF) / 255.0f;
                data[2 * w * h + i] = (c & 0xFF) / 255.0f;
            }
            return data;
        }

        private String copyAssetToCache(String assetPath) throws IOException {
            File out = new File(context.getCacheDir(), assetPath);
            out.getParentFile().mkdirs();
            try (InputStream in = context.getAssets().open(assetPath);
                 FileOutputStream fos = new FileOutputStream(out)) {
                byte[] buf = new byte[8192];
                int n;
                while ((n = in.read(buf)) > 0) fos.write(buf, 0, n);
            }
            return out.getAbsolutePath();
        }
    }
    */
}

