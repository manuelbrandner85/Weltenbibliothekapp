package com.myapp.mobile

import android.app.Activity
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.ServiceConnection
import android.graphics.Bitmap
import android.graphics.Color
import android.net.Uri
import android.os.Bundle
import android.os.Handler
import android.os.HandlerThread
import android.os.IBinder
import android.os.Looper
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.webkit.CookieManager
import android.webkit.WebResourceError
import android.webkit.WebResourceRequest
import android.webkit.WebResourceResponse
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.Button
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.ProgressBar
import android.widget.TextView
import android.widget.Toast
import androidx.webkit.ProxyConfig
import androidx.webkit.ProxyController
import androidx.webkit.WebViewFeature
import org.torproject.jni.TorService
import java.io.ByteArrayInputStream

/**
 * Shows one checked onion page over the embedded Tor.
 *
 * Runs in its own process (":door"): the WebView proxy counts for a whole
 * process, so nothing else in the app ever goes through Tor. Scripts,
 * downloads, files and location stay off. Tor stops when the window closes.
 */
class DoorActivity : Activity() {
    private val main = Handler(Looper.getMainLooper())
    private val workThread = HandlerThread("door").apply { start() }
    private val work = Handler(workThread.looper)

    private lateinit var hosts: List<String>
    private lateinit var start: Uri
    private lateinit var status: TextView
    private lateinit var bar: ProgressBar
    private lateinit var cover: LinearLayout
    private lateinit var retry: Button
    private lateinit var content: FrameLayout
    private var web: WebView? = null
    private var tor: TorService? = null
    private var bound = false
    private var proxied = false
    private var startedAt = 0L

    private val connection = object : ServiceConnection {
        override fun onServiceConnected(name: ComponentName, binder: IBinder) {
            tor = (binder as TorService.LocalBinder).service
            startedAt = System.currentTimeMillis()
            work.post(::poll)
        }

        override fun onServiceDisconnected(name: ComponentName) {
            tor = null
            main.post { fail("Die Verbindung zum Tor-Netz ist abgebrochen.") }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        hosts = DoorRules.cleanHosts(intent.getStringArrayListExtra(EXTRA_HOSTS) ?: arrayListOf())
        start = Uri.parse(intent.getStringExtra(EXTRA_URL) ?: "")
        if (!DoorRules.mayOpen(start, hosts)) {
            finish()
            return
        }
        buildViews(intent.getStringExtra(EXTRA_TITLE) ?: "Darknet")
        if (!WebViewFeature.isFeatureSupported(WebViewFeature.PROXY_OVERRIDE)) {
            fail("Dein Handy braucht dafür eine neuere Version von „Android System WebView“ aus dem Play Store.")
            retry.visibility = View.GONE
            return
        }
        connect()
    }

    private fun connect() {
        retry.visibility = View.GONE
        bar.visibility = View.VISIBLE
        status.text = "Tor-Netz wird gestartet …"
        bound = bindService(Intent(this, TorService::class.java), connection, Context.BIND_AUTO_CREATE)
        if (!bound) fail("Tor konnte nicht gestartet werden.")
    }

    /** Asks Tor for its progress until the first way through is built. */
    private fun poll() {
        val service = tor ?: return
        val phase = runCatching { service.getInfo("status/bootstrap-phase") }.getOrNull()
        val percent = phase?.let { Regex("PROGRESS=(\\d+)").find(it)?.groupValues?.get(1)?.toIntOrNull() } ?: 0
        val port = service.socksPort
        if (percent >= 100 && port > 0) {
            main.post { if (!isFinishing) useProxy(port) }
            return
        }
        if (System.currentTimeMillis() - startedAt > CONNECT_LIMIT_MS) {
            main.post { fail("Das Tor-Netz ist gerade nicht erreichbar. Prüfe dein Internet und versuche es noch einmal.") }
            return
        }
        main.post {
            bar.progress = percent
            status.text = if (percent > 0) "Weg durchs Tor-Netz wird gebaut: $percent %" else "Tor-Netz wird gestartet …"
        }
        work.postDelayed(::poll, 700)
    }

    private fun useProxy(port: Int) {
        // "socks" is SOCKS5 in Chromium: names are resolved inside Tor. There is
        // no direct rule, so nothing can slip past the proxy.
        val config = ProxyConfig.Builder().addProxyRule("socks://127.0.0.1:$port").build()
        ProxyController.getInstance().setProxyOverride(config, { main.post(it) }) {
            proxied = true
            if (!isFinishing) openPage()
        }
    }

    private fun openPage() {
        if (!proxied) return
        bar.progress = 100
        status.text = "Verbunden. Die Seite wird geladen, das dauert im Darknet etwas länger."
        val view = web ?: createWeb().also {
            web = it
            content.addView(it, 0, FrameLayout.LayoutParams(MATCH, MATCH))
        }
        view.loadUrl(start.toString())
    }

    private fun createWeb(): WebView {
        if (!suffixSet) {
            runCatching { WebView.setDataDirectorySuffix("door") }
            suffixSet = true
        }
        val view = WebView(this)
        with(view.settings) {
            javaScriptEnabled = false
            domStorageEnabled = false
            allowFileAccess = false
            allowContentAccess = false
            setGeolocationEnabled(false)
            saveFormData = false
            builtInZoomControls = true
            displayZoomControls = false
            useWideViewPort = true
            loadWithOverviewMode = true
            userAgentString = USER_AGENT
        }
        CookieManager.getInstance().setAcceptThirdPartyCookies(view, false)
        view.setDownloadListener { _, _, _, _, _ -> toast("Dateien werden hier nicht geladen.") }
        view.webViewClient = object : WebViewClient() {
            private var broken = false

            override fun shouldOverrideUrlLoading(v: WebView, request: WebResourceRequest): Boolean {
                if (DoorRules.mayOpen(request.url, hosts)) return false
                if (request.isForMainFrame) toast("Dieser Link führt aus der geprüften Seite heraus und bleibt zu.")
                return true
            }

            override fun shouldInterceptRequest(v: WebView, request: WebResourceRequest): WebResourceResponse? {
                val ok = if (request.isForMainFrame) DoorRules.mayOpen(request.url, hosts)
                else DoorRules.mayLoad(request.url, hosts)
                return if (ok) null
                else WebResourceResponse("text/plain", "utf-8", ByteArrayInputStream(ByteArray(0)))
            }

            override fun onPageStarted(v: WebView, url: String, icon: Bitmap?) {
                broken = false
            }

            override fun onPageCommitVisible(v: WebView, url: String) {
                if (!broken) cover.visibility = View.GONE
            }

            override fun onReceivedError(v: WebView, request: WebResourceRequest, error: WebResourceError) {
                if (!request.isForMainFrame) return
                broken = true
                fail("Diese Seite antwortet gerade nicht. Im Darknet kommt das öfter vor.")
            }
        }
        return view
    }

    private fun fail(text: String) {
        if (isFinishing) return
        cover.visibility = View.VISIBLE
        bar.visibility = View.GONE
        retry.visibility = View.VISIBLE
        status.text = text
    }

    private fun again() {
        if (proxied) {
            retry.visibility = View.GONE
            bar.visibility = View.VISIBLE
            openPage()
        } else {
            release()
            connect()
        }
    }

    private fun release() {
        work.removeCallbacksAndMessages(null)
        if (bound) unbindService(connection)
        bound = false
        tor = null
    }

    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
        val view = web
        if (view != null && cover.visibility != View.VISIBLE && view.canGoBack()) view.goBack()
        else finish()
    }

    override fun onDestroy() {
        web?.let {
            it.stopLoading()
            it.clearCache(true)
            it.clearHistory()
            content.removeView(it)
            it.destroy()
        }
        web = null
        if (proxied) CookieManager.getInstance().removeAllCookies(null)
        release()
        workThread.quitSafely()
        super.onDestroy()
    }

    // ── Views ─────────────────────────────────────────────────────────────

    private fun dp(value: Int) = TypedValue.applyDimension(
        TypedValue.COMPLEX_UNIT_DIP, value.toFloat(), resources.displayMetrics,
    ).toInt()

    private fun headerButton(label: String, action: () -> Unit) = Button(this).apply {
        text = label
        isAllCaps = false
        setTextColor(GOLD)
        setBackgroundColor(Color.TRANSPARENT)
        minHeight = dp(48)
        setOnClickListener { action() }
    }

    private fun buildViews(title: String) {
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(NIGHT)
            setOnApplyWindowInsetsListener { v, insets ->
                @Suppress("DEPRECATION")
                v.setPadding(0, insets.systemWindowInsetTop, 0, insets.systemWindowInsetBottom)
                insets
            }
        }
        val header = LinearLayout(this).apply {
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(16), dp(4), dp(4), dp(4))
        }
        val names = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
        names.addView(TextView(this).apply {
            text = title
            setTextColor(Color.WHITE)
            textSize = 17f
            maxLines = 1
        })
        names.addView(TextView(this).apply {
            text = "Darknet, über Tor"
            setTextColor(SOFT)
            textSize = 12f
        })
        header.addView(names, LinearLayout.LayoutParams(0, WRAP, 1f))
        header.addView(headerButton("Neu laden") { if (proxied) openPage() })
        header.addView(headerButton("Schließen") { finish() })
        root.addView(header, LinearLayout.LayoutParams(MATCH, WRAP))

        content = FrameLayout(this)
        cover = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(NIGHT)
            setPadding(dp(32), 0, dp(32), dp(48))
        }
        status = TextView(this).apply {
            setTextColor(Color.WHITE)
            textSize = 16f
            gravity = Gravity.CENTER
            accessibilityLiveRegion = View.ACCESSIBILITY_LIVE_REGION_POLITE
        }
        bar = ProgressBar(this, null, android.R.attr.progressBarStyleHorizontal).apply {
            max = 100
            progressTintList = android.content.res.ColorStateList.valueOf(GOLD)
        }
        retry = headerButton("Noch einmal versuchen", ::again).apply { visibility = View.GONE }
        cover.addView(status, LinearLayout.LayoutParams(MATCH, WRAP))
        cover.addView(bar, LinearLayout.LayoutParams(MATCH, WRAP).apply { topMargin = dp(20) })
        cover.addView(retry, LinearLayout.LayoutParams(WRAP, WRAP).apply { topMargin = dp(12) })
        content.addView(cover, FrameLayout.LayoutParams(MATCH, MATCH))
        root.addView(content, LinearLayout.LayoutParams(MATCH, 0, 1f))
        setContentView(root)
    }

    private fun toast(text: String) = Toast.makeText(this, text, Toast.LENGTH_SHORT).show()

    companion object {
        private const val EXTRA_URL = "url"
        private const val EXTRA_TITLE = "title"
        private const val EXTRA_HOSTS = "hosts"
        private const val CONNECT_LIMIT_MS = 120_000L
        private const val MATCH = ViewGroup.LayoutParams.MATCH_PARENT
        private const val WRAP = ViewGroup.LayoutParams.WRAP_CONTENT
        private const val NIGHT = 0xFF0D0D14.toInt()
        private const val GOLD = 0xFFD9B35B.toInt()
        private const val SOFT = 0xFFA9A9B8.toInt()

        // Same for everyone: the phone model stays private.
        private const val USER_AGENT =
            "Mozilla/5.0 (Android 10; Mobile; rv:140.0) Gecko/140.0 Firefox/140.0"
        private var suffixSet = false

        /** False when [url] is not on a checked host. */
        fun open(context: Context, url: String, title: String, hosts: List<String>): Boolean {
            if (!DoorRules.mayOpen(Uri.parse(url), DoorRules.cleanHosts(hosts))) return false
            context.startActivity(
                Intent(context, DoorActivity::class.java)
                    .putExtra(EXTRA_URL, url)
                    .putExtra(EXTRA_TITLE, title)
                    .putStringArrayListExtra(EXTRA_HOSTS, ArrayList(hosts)),
            )
            return true
        }
    }
}
