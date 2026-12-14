package kg.ordo.ordo

import android.view.WindowManager.LayoutParams.FLAG_SECURE
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Инкогнито-чат закрыт от снимков экрана: lib/core/platform/screen_guard.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kg.ordo/screen")
            .setMethodCallHandler { call, result ->
                if (call.method == "secure") {
                    if (call.arguments == true) window.addFlags(FLAG_SECURE)
                    else window.clearFlags(FLAG_SECURE)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }
}
