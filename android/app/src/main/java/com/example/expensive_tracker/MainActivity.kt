package com.example.expensive_tracker

import android.annotation.SuppressLint
import android.os.Bundle
import android.webkit.WebView
import android.webkit.WebViewClient
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.viewinterop.AndroidView

class MainActivity : ComponentActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        setContent {
            WebPage()
        }
    }
}

@SuppressLint("SetJavaScriptEnabled")
@Composable
fun WebPage() {

    AndroidView(
        modifier = Modifier.fillMaxSize(),

        factory = { context ->

            WebView(context).apply {

                webViewClient = WebViewClient()

                settings.javaScriptEnabled = true

                loadUrl("http://192.0.0.2:5002")
            }
        }
    )
}
