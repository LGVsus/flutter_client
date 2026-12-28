package com.fluxer

object MainEngineState {
    @Volatile
    var visible = false
        private set

    @Volatile
    var activityStarted = false
        private set

    private var started = false

    fun onEngineStarted() {
        started = true
    }

    fun onEngineStopped() {
        started = false
        visible = false
    }

    fun onActivityStarted() {
        activityStarted = true
        visible = started
    }

    fun onActivityStopped() {
        activityStarted = false
        visible = false
    }
}
