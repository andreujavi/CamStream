package com.camstream.pro;

import android.Manifest;
import android.content.pm.PackageManager;
import android.os.Build;
import android.os.Bundle;
import android.webkit.PermissionRequest;
import android.webkit.WebChromeClient;
import androidx.core.app.ActivityCompat;
import androidx.core.content.ContextCompat;
import com.getcapacitor.BridgeActivity;
import java.util.ArrayList;
import java.util.List;

/**
 * MainActivity para CamStream Pro (Capacitor + Android)
 * Solicita permisos de Cámara y Micrófono en tiempo de ejecución
 * y los concede automáticamente al WebView para WebRTC / getUserMedia.
 */
public class MainActivity extends BridgeActivity {

    private static final int PERMISSION_REQUEST_CODE = 1001;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        // 1. Pedir permisos nativos de Android al abrir la app
        requestRequiredPermissions();

        // 2. Conceder permisos de Cámara y Micrófono al WebView (WebRTC)
        if (this.bridge != null && this.bridge.getWebView() != null) {
            this.bridge.getWebView().getSettings().setMediaPlaybackRequiresUserGesture(false);

            this.bridge.getWebView().setWebChromeClient(new WebChromeClient() {
                @Override
                public void onPermissionRequest(final PermissionRequest request) {
                    runOnUiThread(() -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                            request.grant(request.getResources());
                        }
                    });
                }
            });
        }
    }

    /**
     * Comprueba y solicita los permisos necesarios en tiempo de ejecución
     * para evitar que Android bloquee la cámara o el audio.
     */
    private void requestRequiredPermissions() {
        String[] permissions = new String[] {
            Manifest.permission.CAMERA,
            Manifest.permission.RECORD_AUDIO,
            Manifest.permission.MODIFY_AUDIO_SETTINGS
        };

        List<String> pending = new ArrayList<>();
        for (String perm : permissions) {
            if (ContextCompat.checkSelfPermission(this, perm) != PackageManager.PERMISSION_GRANTED) {
                pending.add(perm);
            }
        }

        if (!pending.isEmpty()) {
            ActivityCompat.requestPermissions(
                this,
                pending.toArray(new String[0]),
                PERMISSION_REQUEST_CODE
            );
        }
    }
}