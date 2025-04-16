package com.example.weclimbrevive

import android.os.Bundle
import android.util.Log
import io.flutter.embedding.android.FlutterActivity

class MainActivity: FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // 시스템 로그 억제를 위한 필터 설정
        System.setProperty("log.tag.ViewRootImpl", "SILENT")
        System.setProperty("log.tag.InsetsController", "SILENT")
        System.setProperty("log.tag.BufferPoolAccessor", "SILENT")
        System.setProperty("log.tag.SyncRtSurfaceTransactionApplier", "SILENT")
        
        // 항상 로그 억제를 적용합니다
        Log.i("MainActivity", "Suppressing system logs")
        
        super.onCreate(savedInstanceState)
    }
} 