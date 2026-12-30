// SPDX-FileCopyrightText: 2026 Carlos Vera / Grupo Associar
// SPDX-License-Identifier: GPL-3.0-or-later

package app.controleagratto.controle_agratto;

import android.content.Context;
import android.content.SharedPreferences;
import android.hardware.ConsumerIrManager;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;
import java.util.List;

public class MainActivity extends FlutterActivity {
    private ConsumerIrManager irManager() {
        return (ConsumerIrManager) getSystemService(Context.CONSUMER_IR_SERVICE);
    }

    @Override
    public void configureFlutterEngine(FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        new MethodChannel(
                flutterEngine.getDartExecutor().getBinaryMessenger(),
                "app.controleagratto/ir")
            .setMethodCallHandler((call, result) -> {
                SharedPreferences prefs =
                        getSharedPreferences("controle_agratto", MODE_PRIVATE);
                switch (call.method) {
                    case "hasIr": {
                        ConsumerIrManager manager = irManager();
                        result.success(manager != null && manager.hasIrEmitter());
                        break;
                    }
                    case "transmit": {
                        ConsumerIrManager manager = irManager();
                        if (manager == null || !manager.hasIrEmitter()) {
                            result.success(false);
                            break;
                        }
                        Number carrier = call.argument("carrierHz");
                        List<Number> pattern = call.argument("pattern");
                        if (carrier == null || pattern == null || pattern.isEmpty()) {
                            result.error("BAD_ARGS", "Padrão IR em falta", null);
                            break;
                        }
                        int[] pulses = new int[pattern.size()];
                        for (int i = 0; i < pattern.size(); i++) {
                            pulses[i] = pattern.get(i).intValue();
                        }
                        try {
                            manager.transmit(carrier.intValue(), pulses);
                            result.success(true);
                        } catch (Exception e) {
                            result.error("IR_ERROR", e.getMessage(), null);
                        }
                        break;
                    }
                    case "saveFamily":
                        prefs.edit()
                                .putString("family", call.argument("family"))
                                .apply();
                        result.success(null);
                        break;
                    case "loadFamily":
                        result.success(prefs.getString("family", null));
                        break;
                    case "saveString": {
                        String key = call.argument("key");
                        String value = call.argument("value");
                        if (key == null) {
                            result.error("BAD_ARGS", "key em falta", null);
                            break;
                        }
                        prefs.edit().putString(key, value).apply();
                        result.success(null);
                        break;
                    }
                    case "loadString": {
                        String key = call.argument("key");
                        result.success(key == null ? null
                                : prefs.getString(key, null));
                        break;
                    }
                    default:
                        result.notImplemented();
                }
            });
    }
}
