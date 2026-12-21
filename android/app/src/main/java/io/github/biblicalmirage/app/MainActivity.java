package io.github.biblicalmirage.app;

import android.annotation.SuppressLint;
import android.app.AlertDialog;
import android.app.DownloadManager;
import android.content.ActivityNotFoundException;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.res.Configuration;
import android.graphics.Color;
import android.net.ConnectivityManager;
import android.net.NetworkCapabilities;
import android.net.Uri;
import android.os.Bundle;
import android.os.Environment;
import android.os.Handler;
import android.os.Looper;
import android.speech.RecognizerIntent;
import android.speech.tts.TextToSpeech;
import android.speech.tts.UtteranceProgressListener;
import android.view.View;
import android.webkit.JavascriptInterface;
import android.webkit.URLUtil;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.widget.Toast;

import androidx.activity.OnBackPressedCallback;
import androidx.activity.result.ActivityResultLauncher;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.appcompat.app.AppCompatActivity;
import androidx.core.splashscreen.SplashScreen;
import androidx.webkit.WebViewAssetLoader;
import androidx.webkit.WebViewClientCompat;
import androidx.webkit.WebViewCompat;
import androidx.webkit.WebViewFeature;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;

/**
 * Biblical Mirage offline app.
 * The whole site (except the big PDFs) is bundled in assets/www and served from
 * https://appassets.androidplatform.net/assets/www/ so every page works without internet.
 * PDFs download from the live site / pdfs branch with the system download manager.
 */
public class MainActivity extends AppCompatActivity {

    static final String HOST = "appassets.androidplatform.net";
    static final String ROOT = "https://" + HOST + "/assets/www/";
    static final String LIVE = "https://biblicalmirage.github.io/BMirage/";
    static final String RELEASES_API = "https://api.github.com/repos/BiblicalMirage/BMirage/releases/latest";
    static final String APK_URL = "https://github.com/BiblicalMirage/BMirage/releases/latest/download/BiblicalMirage.apk";

    private WebView web;
    private WebViewAssetLoader loader;
    private TextToSpeech tts;
    private boolean ttsReady = false;
    private final Handler ui = new Handler(Looper.getMainLooper());
    private ActivityResultLauncher<Intent> speechLauncher;
    private String speechCb = null;
    private boolean splashDone = false;

    @SuppressLint("SetJavaScriptEnabled")
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        SplashScreen splash = SplashScreen.installSplashScreen(this);
        super.onCreate(savedInstanceState);
        splash.setKeepOnScreenCondition(() -> !splashDone);
        ui.postDelayed(() -> splashDone = true, 2500); // never keep the splash longer than this

        loader = new WebViewAssetLoader.Builder()
                .setDomain(HOST)
                .addPathHandler("/assets/", new WebViewAssetLoader.AssetsPathHandler(this))
                .build();

        web = new WebView(this);
        setContentView(web);

        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setDatabaseEnabled(true);
        s.setMediaPlaybackRequiresUserGesture(false);
        s.setAllowFileAccess(false);
        s.setAllowContentAccess(false);
        s.setSupportMultipleWindows(false);
        s.setLoadWithOverviewMode(true);
        s.setUseWideViewPort(true);
        s.setTextZoom(100);
        s.setUserAgentString(s.getUserAgentString() + " BiblicalMirageApp/" + BuildConfig.VERSION_NAME);
        s.setCacheMode(isOnline() ? WebSettings.LOAD_DEFAULT : WebSettings.LOAD_CACHE_ELSE_NETWORK);
        if (WebViewFeature.isFeatureSupported(WebViewFeature.ALGORITHMIC_DARKENING)) {
            androidx.webkit.WebSettingsCompat.setAlgorithmicDarkeningAllowed(s, false); // the site has its own dark theme
        }

        web.addJavascriptInterface(new Bridge(), "BMApp");
        if (WebViewFeature.isFeatureSupported(WebViewFeature.DOCUMENT_START_SCRIPT)) {
            Set<String> origins = new HashSet<>(Collections.singletonList("https://" + HOST));
            WebViewCompat.addDocumentStartJavaScript(web, POLYFILL, origins);
        }

        web.setWebChromeClient(new WebChromeClient() {
            @Override public void onProgressChanged(WebView v, int p) { if (p >= 70) splashDone = true; }
        });
        web.setWebViewClient(new Client());
        web.setDownloadListener((url, ua, cd, mime, len) -> download(url, URLUtil.guessFileName(url, cd, mime)));

        speechLauncher = registerForActivityResult(new ActivityResultContracts.StartActivityForResult(), r -> {
            String cb = speechCb; speechCb = null;
            if (cb == null) return;
            String text = "";
            if (r.getResultCode() == RESULT_OK && r.getData() != null) {
                ArrayList<String> res = r.getData().getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS);
                if (res != null && !res.isEmpty()) text = res.get(0);
            }
            js("window.__bmSpeech&&window.__bmSpeech(" + JSONObject.quote(cb) + "," + JSONObject.quote(text) + ")");
        });

        getOnBackPressedDispatcher().addCallback(this, new OnBackPressedCallback(true) {
            @Override public void handleOnBackPressed() {
                if (web.canGoBack()) web.goBack();
                else { setEnabled(false); getOnBackPressedDispatcher().onBackPressed(); }
            }
        });

        tts = new TextToSpeech(this, st -> ttsReady = (st == TextToSpeech.SUCCESS));
        tts.setOnUtteranceProgressListener(new UtteranceProgressListener() {
            @Override public void onStart(String id) { if (id.endsWith(":0")) fire(id, "start"); }
            @Override public void onDone(String id) { if (id.endsWith(":last")) fire(id, "end"); }
            @Override public void onError(String id) { fire(id, "error"); }
            @Override public void onStop(String id, boolean interrupted) { if (id.endsWith(":last")) fire(id, "end"); }
            private void fire(String id, String ev) {
                String uid = id.substring(0, id.lastIndexOf(':'));
                js("window.__bmTTS&&window.__bmTTS(" + JSONObject.quote(uid) + ",'" + ev + "')");
            }
        });

        if (savedInstanceState != null) web.restoreState(savedInstanceState);
        else web.loadUrl(startUrl(getIntent()));

        checkForUpdate();
    }

    @Override protected void onNewIntent(Intent intent) {
        super.onNewIntent(intent);
        String u = startUrl(intent);
        if (intent.getData() != null) web.loadUrl(u);
    }

    /** Links to the live website open the same page inside the app. */
    private String startUrl(Intent intent) {
        Uri d = intent != null ? intent.getData() : null;
        if (d != null && d.toString().startsWith(LIVE)) {
            String rest = d.toString().substring(LIVE.length());
            if (rest.isEmpty() || rest.endsWith("/")) rest += "index.html";
            if (!rest.toLowerCase(Locale.ROOT).contains(".pdf")) return ROOT + rest;
        }
        return ROOT + "index.html";
    }

    @Override protected void onSaveInstanceState(Bundle out) { super.onSaveInstanceState(out); web.saveState(out); }

    @Override protected void onDestroy() {
        if (tts != null) { tts.stop(); tts.shutdown(); }
        web.destroy();
        super.onDestroy();
    }

    private class Client extends WebViewClientCompat {
        @Override
        public WebResourceResponse shouldInterceptRequest(WebView view, WebResourceRequest req) {
            Uri u = req.getUrl();
            if (HOST.equals(u.getHost())) {
                String p = u.getPath() == null ? "/" : u.getPath();
                if (p.endsWith("/")) u = u.buildUpon().path(p + "index.html").build();
                else if (p.equals("/assets/www")) u = u.buildUpon().path("/assets/www/index.html").build();
            }
            return loader.shouldInterceptRequest(u);
        }

        @Override
        public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest req) {
            Uri u = req.getUrl();
            String url = u.toString();
            String path = u.getPath() == null ? "" : u.getPath().toLowerCase(Locale.ROOT);
            String scheme = u.getScheme() == null ? "" : u.getScheme();
            if (HOST.equals(u.getHost())) {
                if (path.endsWith(".pdf") || path.endsWith(".zip")) {
                    // big files are not inside the app: fetch the same file from the live website
                    String rel = url.substring(ROOT.length());
                    int cut = rel.indexOf('#'); if (cut >= 0) rel = rel.substring(0, cut);
                    download(LIVE + rel, lastSegment(u));
                    return true;
                }
                return false; // normal page inside the app
            }
            if (url.startsWith(LIVE) && !path.endsWith(".pdf")) { // a link to our own website: stay offline
                String rest = url.substring(LIVE.length());
                if (rest.isEmpty() || rest.startsWith("#")) rest = "index.html" + rest;
                view.loadUrl(ROOT + rest);
                return true;
            }
            if (path.endsWith(".pdf") || path.endsWith(".apk")) { download(url, lastSegment(u)); return true; }
            if (scheme.equals("intent")) {
                try { startActivity(Intent.parseUri(url, Intent.URI_INTENT_SCHEME)); } catch (Exception ignored) { }
                return true;
            }
            openExternal(u);
            return true;
        }

        @Override public void onPageFinished(WebView view, String url) {
            splashDone = true;
        }
    }

    private static String lastSegment(Uri u) {
        String s = u.getLastPathSegment();
        return s == null ? "BiblicalMirage.pdf" : s;
    }

    private void openExternal(Uri u) {
        try { startActivity(new Intent(Intent.ACTION_VIEW, u)); }
        catch (ActivityNotFoundException e) { toast("No app can open this link"); }
    }

    private void download(String url, String name) {
        if (!isOnline()) { toast("📶 Connect to the internet to download " + name); return; }
        try {
            DownloadManager.Request r = new DownloadManager.Request(Uri.parse(url));
            r.setTitle(name);
            r.setDescription("Biblical Mirage");
            r.setNotificationVisibility(DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED);
            r.setDestinationInExternalPublicDir(Environment.DIRECTORY_DOWNLOADS, "BiblicalMirage/" + name);
            if (name.endsWith(".pdf")) r.setMimeType("application/pdf");
            if (name.endsWith(".apk")) r.setMimeType("application/vnd.android.package-archive");
            DownloadManager dm = (DownloadManager) getSystemService(Context.DOWNLOAD_SERVICE);
            dm.enqueue(r);
            toast("⬇️ Downloading " + name + " — see your notifications");
        } catch (Exception e) {
            openExternal(Uri.parse(url));
        }
    }

    private boolean isOnline() {
        ConnectivityManager cm = (ConnectivityManager) getSystemService(Context.CONNECTIVITY_SERVICE);
        if (cm == null) return false;
        NetworkCapabilities nc = cm.getNetworkCapabilities(cm.getActiveNetwork());
        return nc != null && nc.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET);
    }

    private void toast(String m) { ui.post(() -> Toast.makeText(this, m, Toast.LENGTH_LONG).show()); }

    private void js(String code) { ui.post(() -> web.evaluateJavascript(code, null)); }

    /** Native helpers the web pages call (voice search, read-aloud, app info). */
    private class Bridge {
        @JavascriptInterface public String version() { return BuildConfig.VERSION_NAME; }

        @JavascriptInterface public void listen(String cb, String lang) {
            ui.post(() -> {
                Intent i = new Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH);
                i.putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM);
                i.putExtra(RecognizerIntent.EXTRA_LANGUAGE, lang);
                i.putExtra(RecognizerIntent.EXTRA_LANGUAGE_PREFERENCE, lang);
                i.putExtra(RecognizerIntent.EXTRA_PROMPT, "🎤");
                speechCb = cb;
                try { speechLauncher.launch(i); }
                catch (ActivityNotFoundException e) {
                    speechCb = null;
                    toast("Voice typing needs the Google app on this phone");
                    js("window.__bmSpeech&&window.__bmSpeech(" + JSONObject.quote(cb) + ",'')");
                }
            });
        }

        @JavascriptInterface public String voices() {
            JSONArray a = new JSONArray();
            if (!ttsReady) return a.toString();
            String[] want = {"te-IN", "kn-IN", "hi-IN", "ta-IN", "en-IN", "en-US", "en-GB"};
            for (String w : want) {
                Locale l = Locale.forLanguageTag(w);
                int r = tts.isLanguageAvailable(l);
                if (r >= TextToSpeech.LANG_AVAILABLE) {
                    try {
                        JSONObject o = new JSONObject();
                        o.put("lang", w); o.put("name", l.getDisplayName() + " (phone)"); o.put("voiceURI", w);
                        o.put("localService", true); o.put("default", false);
                        a.put(o);
                    } catch (Exception ignored) { }
                }
            }
            return a.toString();
        }

        @JavascriptInterface public void speak(String id, String text, String lang, float rate) {
            if (!ttsReady) { js("window.__bmTTS&&window.__bmTTS(" + JSONObject.quote(id) + ",'error')"); return; }
            Locale l = Locale.forLanguageTag(lang == null || lang.isEmpty() ? "en-IN" : lang);
            if (tts.isLanguageAvailable(l) >= TextToSpeech.LANG_AVAILABLE) tts.setLanguage(l);
            tts.setSpeechRate(rate > 0 ? rate : 1f);
            List<String> parts = chunks(text, Math.min(3500, TextToSpeech.getMaxSpeechInputLength() - 10));
            for (int i = 0; i < parts.size(); i++) {
                String uid = id + ":" + (i == parts.size() - 1 ? "last" : String.valueOf(i));
                if (i == 0 && parts.size() == 1) uid = id + ":last";
                tts.speak(parts.get(i), i == 0 ? TextToSpeech.QUEUE_FLUSH : TextToSpeech.QUEUE_ADD, null, uid);
            }
            if (parts.size() == 1) js("window.__bmTTS&&window.__bmTTS(" + JSONObject.quote(id) + ",'start')");
        }

        @JavascriptInterface public void stopSpeaking() { if (tts != null) tts.stop(); }

        @JavascriptInterface public boolean speaking() { return tts != null && tts.isSpeaking(); }

        @JavascriptInterface public void openUrl(String url) { ui.post(() -> openExternal(Uri.parse(url))); }
    }

    static List<String> chunks(String text, int max) {
        List<String> out = new ArrayList<>();
        if (text == null) text = "";
        String rest = text.trim();
        while (rest.length() > max) {
            int cut = -1;
            for (String sep : new String[]{". ", "। ", "? ", "! ", "; ", ", ", " "}) {
                int k = rest.lastIndexOf(sep, max);
                if (k > max / 3) { cut = k + sep.length(); break; }
            }
            if (cut <= 0) cut = max;
            out.add(rest.substring(0, cut));
            rest = rest.substring(cut).trim();
        }
        if (!rest.isEmpty() || out.isEmpty()) out.add(rest);
        return out;
    }

    /** Ask GitHub once a day whether a newer APK was released. */
    private void checkForUpdate() {
        SharedPreferences p = getSharedPreferences("app", MODE_PRIVATE);
        long now = System.currentTimeMillis();
        if (now - p.getLong("lastCheck", 0) < 20L * 3600 * 1000 || !isOnline()) return;
        p.edit().putLong("lastCheck", now).apply();
        new Thread(() -> {
            try {
                HttpURLConnection c = (HttpURLConnection) new URL(RELEASES_API).openConnection();
                c.setConnectTimeout(8000); c.setReadTimeout(8000);
                c.setRequestProperty("Accept", "application/vnd.github+json");
                c.setRequestProperty("User-Agent", "BiblicalMirageApp");
                if (c.getResponseCode() != 200) return;
                StringBuilder sb = new StringBuilder();
                try (InputStream in = c.getInputStream();
                     BufferedReader br = new BufferedReader(new InputStreamReader(in, StandardCharsets.UTF_8))) {
                    String line; while ((line = br.readLine()) != null) sb.append(line);
                }
                String tag = new JSONObject(sb.toString()).optString("tag_name", "");
                int latest = Integer.parseInt(tag.replaceAll("[^0-9]", ""));
                if (latest > BuildConfig.VERSION_CODE) ui.post(() -> new AlertDialog.Builder(this)
                        .setTitle("🏜️ New version 1." + latest)
                        .setMessage("A newer Biblical Mirage app is ready with the latest pages.\nకొత్త వెర్షన్ అందుబాటులో ఉంది.")
                        .setPositiveButton("Update", (d, w) -> openExternal(Uri.parse(APK_URL)))
                        .setNegativeButton("Later", null)
                        .show());
            } catch (Exception ignored) { }
        }).start();
    }

    @Override public void onConfigurationChanged(Configuration c) { super.onConfigurationChanged(c); }

    /**
     * Injected before every page: Android WebView has no Web Speech API, so voice search
     * (SpeechRecognition) and read-aloud (speechSynthesis) are wired to the phone's own
     * speech services through the BMApp bridge. Also marks the page as running in the app.
     */
    static final String POLYFILL =
        "(function(){if(!window.BMApp)return;document.documentElement.classList.add('bmapp');\n" +
        "var cbs={},n=0;window.__bmSpeech=function(id,t){var r=cbs[id];delete cbs[id];if(!r)return;\n" +
        " if(t){var alt={transcript:t,confidence:0.9};var res=[alt];res.isFinal=true;var list=[res];\n" +
        "  try{r.onresult&&r.onresult({results:list,resultIndex:0})}catch(e){}}\n" +
        " else{try{r.onerror&&r.onerror({error:'no-speech'})}catch(e){}}\n" +
        " try{r.onend&&r.onend()}catch(e){}};\n" +
        "function Rec(){this.lang='en-IN';this.interimResults=false;this.maxAlternatives=1;this.continuous=false}\n" +
        "Rec.prototype.start=function(){var id='s'+(++n);cbs[id]=this;this._id=id;try{this.onstart&&this.onstart()}catch(e){}BMApp.listen(id,this.lang||'en-IN')};\n" +
        "Rec.prototype.stop=function(){};Rec.prototype.abort=function(){if(this._id&&cbs[this._id]){delete cbs[this._id];try{this.onend&&this.onend()}catch(e){}}};\n" +
        "Rec.prototype.addEventListener=function(t,f){this['on'+t]=f};\n" +
        "window.SpeechRecognition=Rec;window.webkitSpeechRecognition=Rec;\n" +
        "if(!('speechSynthesis' in window)){var U={},m=0;\n" +
        " window.SpeechSynthesisUtterance=function(t){this.text=t||'';this.lang='';this.rate=1;this.pitch=1;this.volume=1;this.voice=null};\n" +
        " window.SpeechSynthesisUtterance.prototype.addEventListener=function(t,f){this['on'+t]=f};\n" +
        " window.__bmTTS=function(id,ev){var u=U[id];if(!u)return;if(ev!=='start')delete U[id];var f=u['on'+ev];if(f)try{f.call(u,{type:ev,utterance:u})}catch(e){}};\n" +
        " var cache=null;window.speechSynthesis={speaking:false,pending:false,paused:false,\n" +
        "  getVoices:function(){if(!cache||!cache.length){try{cache=JSON.parse(BMApp.voices())}catch(e){cache=[]}}return cache.slice()},\n" +
        "  speak:function(u){var id='u'+(++m);U[id]=u;var l=(u.voice&&u.voice.lang)||u.lang||'en-IN';BMApp.speak(id,String(u.text||''),l,u.rate||1)},\n" +
        "  cancel:function(){var ids=Object.keys(U);BMApp.stopSpeaking();ids.forEach(function(id){window.__bmTTS(id,'end')})},\n" +
        "  pause:function(){},resume:function(){},addEventListener:function(){},onvoiceschanged:null};\n" +
        " Object.defineProperty(window.speechSynthesis,'speaking',{get:function(){try{return BMApp.speaking()}catch(e){return false}}});\n" +
        "}})();";
}
