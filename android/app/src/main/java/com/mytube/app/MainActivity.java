package com.mytube.app;

import android.content.ContentUris;
import android.content.pm.ActivityInfo;
import android.content.pm.PackageManager;
import android.database.Cursor;
import android.graphics.Bitmap;
import android.net.Uri;
import android.os.Build;
import android.provider.MediaStore.Video.Media;
import android.util.Size;
import java.io.ByteArrayOutputStream;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    private final ExecutorService workers = Executors.newFixedThreadPool(2);
    private MethodChannel.Result pending;
    private static final String SELECTED = "android.permission.READ_MEDIA_VISUAL_USER_SELECTED";
    private static final String VIDEO = Build.VERSION.SDK_INT >= 33
            ? "android.permission.READ_MEDIA_VIDEO" : "android.permission.READ_EXTERNAL_STORAGE";

    private Integer orientationBeforeVideo;

    private void setVideoRotation(boolean enabled) {
        if (enabled && orientationBeforeVideo == null) {
            // Only this activity follows the sensor. Leave system preferences alone.
            int previous = getRequestedOrientation();
            setRequestedOrientation(ActivityInfo.SCREEN_ORIENTATION_SENSOR);
            orientationBeforeVideo = previous;
        } else if (!enabled && orientationBeforeVideo != null) {
            setRequestedOrientation(orientationBeforeVideo);
            orientationBeforeVideo = null;
        }
    }

    private String access() {
        if (checkSelfPermission(VIDEO) == PackageManager.PERMISSION_GRANTED) return "all";
        if (Build.VERSION.SDK_INT >= 34 && checkSelfPermission(SELECTED) == PackageManager.PERMISSION_GRANTED)
            return "limited";
        return "denied";
    }

    @Override public void configureFlutterEngine(FlutterEngine engine) {
        super.configureFlutterEngine(engine);
        new MethodChannel(engine.getDartExecutor().getBinaryMessenger(), "mytube/media")
            .setMethodCallHandler((call, result) -> {
                switch (call.method) {
                    case "setVideoRotation":
                        try {
                            setVideoRotation(Boolean.TRUE.equals(call.arguments));
                            result.success(null);
                        } catch (IllegalStateException e) {
                            result.error("rotation", e.getMessage(), null);
                        }
                        break;
                    case "load":
                        result.success(getPreferences(MODE_PRIVATE).getString("library", "{}"));
                        break;
                    case "save":
                        getPreferences(MODE_PRIVATE).edit().putString("library", (String) call.arguments).apply();
                        result.success(null);
                        break;
                    case "access":
                        result.success(access());
                        break;
                    case "request":
                        if (pending != null) {
                            result.error("busy", "Permission dialog already open", null);
                            return;
                        }
                        pending = result;
                        requestPermissions(Build.VERSION.SDK_INT >= 34
                            ? new String[]{VIDEO, SELECTED} : new String[]{VIDEO}, 721);
                        break;
                    case "settings":
                        startActivity(new android.content.Intent(
                            android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                            Uri.parse("package:" + getPackageName())));
                        result.success(null);
                        break;
                    case "videos":
                    case "thumbnail":
                        workers.execute(() -> {
                            try {
                                Object value = call.method.equals("videos")
                                    ? videos() : thumbnail((String) call.arguments);
                                runOnUiThread(() -> result.success(value));
                            } catch (Exception e) {
                                runOnUiThread(() -> result.error("media", e.toString(), null));
                            }
                        });
                        break;
                    default:
                        result.notImplemented();
                }
            });
    }

    @Override public void onRequestPermissionsResult(int code, String[] names, int[] grants) {
        super.onRequestPermissionsResult(code, names, grants);
        if (code == 721 && pending != null) {
            pending.success(access());
            pending = null;
        }
    }

    private ArrayList<HashMap<String, Object>> videos() {
        ArrayList<HashMap<String, Object>> rows = new ArrayList<>();
        String[] fields = {Media._ID, Media.DISPLAY_NAME, Media.DURATION, Media.SIZE,
            Media.WIDTH, Media.HEIGHT, Media.BUCKET_DISPLAY_NAME, Media.BUCKET_ID};
        try (Cursor c = getContentResolver().query(Media.EXTERNAL_CONTENT_URI, fields,
                Media.SIZE + " > 0", null, Media.DATE_ADDED + " DESC, _id DESC")) {
            if (c == null) throw new IllegalStateException("MediaStore unavailable");
            while (c.moveToNext()) {
                HashMap<String, Object> row = new HashMap<>();
                row.put("uri", ContentUris.withAppendedId(Media.EXTERNAL_CONTENT_URI, c.getLong(0)).toString());
                row.put("title", c.getString(1));
                row.put("duration", c.getLong(2));
                row.put("bytes", c.getLong(3));
                row.put("width", c.getInt(4));
                row.put("height", c.getInt(5));
                row.put("folder", c.getString(6));
                row.put("bucket", c.getString(7));
                rows.add(row);
            }
        }
        return rows;
    }

    @SuppressWarnings("deprecation")
    private byte[] thumbnail(String address) throws Exception {
        Uri uri = Uri.parse(address);
        Bitmap bitmap = Build.VERSION.SDK_INT >= 29
            ? getContentResolver().loadThumbnail(uri, new Size(420, 240), null)
            : android.provider.MediaStore.Video.Thumbnails.getThumbnail(
                getContentResolver(), ContentUris.parseId(uri), 1, null);
        if (bitmap == null) return null;
        ByteArrayOutputStream stream = new ByteArrayOutputStream();
        bitmap.compress(Bitmap.CompressFormat.JPEG, 82, stream);
        bitmap.recycle();
        return stream.toByteArray();
    }

    @Override protected void onDestroy() {
        workers.shutdownNow();
        super.onDestroy();
    }
}
