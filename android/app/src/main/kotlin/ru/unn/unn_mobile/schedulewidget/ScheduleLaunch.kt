// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

package ru.bitcodersnn.unnstudenthub.schedulewidget

/** A widget tap stays restorable until Dart consumes it or acknowledges openSchedule. */
internal class ScheduleLaunch(initial: Boolean) {
    private enum class State { IDLE, QUEUED, SENDING }

    private var state = if (initial) State.QUEUED else State.IDLE
    private var dartReady = false

    val isPending: Boolean get() = state != State.IDLE

    fun consume(): Boolean {
        dartReady = true
        if (state != State.QUEUED) return false
        state = State.IDLE
        return true
    }

    /** Returns true if the caller should send the event through the live channel. */
    fun requestOpen(): Boolean {
        if (state == State.SENDING) return false
        state = if (dartReady) State.SENDING else State.QUEUED
        return dartReady
    }

    fun complete(delivered: Boolean) {
        if (state != State.SENDING) return
        state = if (delivered) State.IDLE else State.QUEUED
    }
}
