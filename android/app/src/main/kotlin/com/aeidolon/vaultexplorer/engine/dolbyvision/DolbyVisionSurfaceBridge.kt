package com.aeidolon.vaultexplorer.engine.dolbyvision

import android.graphics.SurfaceTexture
import android.opengl.EGL14
import android.opengl.EGLConfig
import android.opengl.EGLContext
import android.opengl.EGLDisplay
import android.opengl.EGLExt
import android.opengl.EGLSurface
import android.opengl.GLES11Ext
import android.opengl.GLES30
import android.os.Handler
import android.os.HandlerThread
import android.view.Surface
import com.aeidolon.vaultexplorer.VeLog
import java.util.concurrent.ConcurrentSkipListMap
import java.util.concurrent.ExecutionException
import java.util.concurrent.FutureTask
import java.util.concurrent.TimeUnit
import java.util.concurrent.TimeoutException
import java.util.concurrent.atomic.AtomicInteger

private const val TAG = "DolbyVision"

/**
 * Sits between the HEVC decoder and the screen for Dolby Vision profile 5.
 *
 * Profile 5 pictures are not YCbCr: they are IPT-PQ-c2 samples reshaped per
 * shot, so showing them as ordinary video gives green and purple colours. The
 * decoder renders into [inputSurface]; each frame is read back as the raw
 * sample values, converted to SDR BT.709 and drawn to the surface given to
 * [setOutput]. All GL work runs on this object's own thread.
 */
internal class DolbyVisionSurfaceBridge {
    private val thread = HandlerThread("vx-dovi-gl").apply { start() }
    private val handler = Handler(thread.looper)

    private lateinit var egl: EglContext
    private lateinit var surfaceTexture: SurfaceTexture
    private var output: EGLSurface = EGL14.EGL_NO_SURFACE
    private var program = 0
    private var texture = 0
    private val uniforms = HashMap<String, Int>()
    private val textureMatrix = FloatArray(16)

    /** Metadata of released frames, keyed by the release time the frame will carry. */
    private val metadata = ConcurrentSkipListMap<Long, DolbyVisionRpu>()
    private val pendingFrames = AtomicInteger()
    @Volatile
    private var config = InputConfig(MODE_DV_P5, limitedRange = false, peakPq = DolbyVisionRpu.DEFAULT.peakPq)
    private var current = DolbyVisionRpu.DEFAULT
    private var frameTimeNs = 0L
    private var hasFrame = false
    @Volatile
    private var released = false

    private data class InputConfig(
        val mode: Int,
        val limitedRange: Boolean,
        val peakPq: Float,
    )

    /** Where the decoder must render to. */
    val inputSurface: Surface

    init {
        try {
            inputSurface = onGlThread { initGl() }
        } catch (e: RuntimeException) {
            thread.quit()
            throw e
        }
    }

    /** Selects the transfer/range conversion for subsequent frames. */
    fun configure(mode: Int, limitedRange: Boolean, peakPq: Float) {
        config = InputConfig(mode, limitedRange, peakPq)
    }

    /** Must be called before the decoder releases the frame to [inputSurface]. */
    fun expectFrame(releaseTimeNs: Long, rpu: DolbyVisionRpu) {
        if (metadata.size > 64) metadata.clear() // frames that never arrived
        metadata[releaseTimeNs] = rpu
    }

    /**
     * Changes where converted frames go. Returns once the previous surface is
     * no longer in use, so its owner may release it.
     */
    fun setOutput(surface: Surface?) {
        onGlThread {
            releaseOutput()
            if (surface == null || !surface.isValid) return@onGlThread
            output = EGL14.eglCreateWindowSurface(
                egl.display, egl.config, surface, intArrayOf(EGL14.EGL_NONE), 0,
            )
            if (output == EGL14.EGL_NO_SURFACE) {
                VeLog.w(TAG) { "eglCreateWindowSurface failed: 0x${Integer.toHexString(EGL14.eglGetError())}" }
                return@onGlThread
            }
            egl.makeCurrent(output)
            // Never wait for the consumer: a Flutter texture that is off screen
            // stops taking frames, and blocking here would stall playback.
            EGL14.eglSwapInterval(egl.display, 0)
            if (hasFrame) draw() // keep the picture when moving while paused
        }
    }

    fun release() {
        released = true
        var cleanedOnGlThread = false
        try {
            onGlThread {
                releaseOutput()
                inputSurface.release()
                surfaceTexture.release()
                egl.release()
                cleanedOnGlThread = true
            }
        } catch (e: RuntimeException) {
            VeLog.w(TAG) { "GL release failed or timed out: ${e.message}" }
        } finally {
            if (!cleanedOnGlThread) {
                // Still detach the producer Surface and SurfaceTexture even if the
                // GL thread was wedged, so callers cannot leave a codec attached to them.
                val _s = runCatching { inputSurface.release() }
                val _t = runCatching { surfaceTexture.release() }
                if (_s.isFailure || _t.isFailure) {
                    VeLog.w(TAG) { "Fallback surface release failed" }
                }
            }
            thread.quitSafely()
        }
    }

    private fun <T> onGlThread(block: () -> T): T {
        val task = FutureTask(block)
        handler.post(task)
        return try {
            task.get(2, TimeUnit.SECONDS)
        } catch (e: ExecutionException) {
            throw IllegalStateException("Dolby Vision renderer failed", e.cause)
        } catch (e: TimeoutException) {
            throw IllegalStateException("Dolby Vision renderer is not responding", e)
        }
    }

    private fun initGl(): Surface {
        egl = EglContext()
        program = buildProgram()
        for (name in UNIFORMS) uniforms[name] = GLES30.glGetUniformLocation(program, name)

        val ids = IntArray(1)
        GLES30.glGenTextures(1, ids, 0)
        texture = ids[0]
        val target = GLES11Ext.GL_TEXTURE_EXTERNAL_OES
        GLES30.glBindTexture(target, texture)
        GLES30.glTexParameteri(target, GLES30.GL_TEXTURE_MIN_FILTER, GLES30.GL_LINEAR)
        GLES30.glTexParameteri(target, GLES30.GL_TEXTURE_MAG_FILTER, GLES30.GL_LINEAR)
        GLES30.glTexParameteri(target, GLES30.GL_TEXTURE_WRAP_S, GLES30.GL_CLAMP_TO_EDGE)
        GLES30.glTexParameteri(target, GLES30.GL_TEXTURE_WRAP_T, GLES30.GL_CLAMP_TO_EDGE)

        surfaceTexture = SurfaceTexture(texture)
        surfaceTexture.setOnFrameAvailableListener({
            pendingFrames.incrementAndGet()
            handler.post(::consumeFrames)
        }, handler)
        return Surface(surfaceTexture)
    }

    /** Takes every queued frame and draws only the newest, so a slow GPU cannot fall behind. */
    private fun consumeFrames() {
        var count = pendingFrames.getAndSet(0)
        if (count == 0 || released) return
        try {
            while (count-- > 0) surfaceTexture.updateTexImage()
            surfaceTexture.getTransformMatrix(textureMatrix)
            frameTimeNs = surfaceTexture.timestamp
            // The tolerance allows for a driver that rounds to microseconds.
            if (config.mode == MODE_DV_P5) {
                val match = metadata.floorEntry(frameTimeNs + 1_000)
                if (match != null) {
                    current = match.value
                    metadata.headMap(match.key, true).clear()
                }
            } else {
                metadata.clear()
            }
            hasFrame = true
            if (output != EGL14.EGL_NO_SURFACE) draw()
        } catch (e: RuntimeException) {
            // Losing a frame is better than taking the app down from this thread.
            VeLog.w(TAG) { "Frame conversion failed: ${e.message}" }
        }
    }

    private fun draw() {
        val size = IntArray(2)
        EGL14.eglQuerySurface(egl.display, output, EGL14.EGL_WIDTH, size, 0)
        EGL14.eglQuerySurface(egl.display, output, EGL14.EGL_HEIGHT, size, 1)
        GLES30.glViewport(0, 0, size[0], size[1])
        GLES30.glUseProgram(program)
        GLES30.glActiveTexture(GLES30.GL_TEXTURE0)
        GLES30.glBindTexture(GLES11Ext.GL_TEXTURE_EXTERNAL_OES, texture)

        val cfg = config
        fun at(name: String) = uniforms.getValue(name)
        GLES30.glUniform1i(at("uTexture"), 0)
        GLES30.glUniformMatrix4fv(at("uTexMatrix"), 1, false, textureMatrix, 0)
        GLES30.glUniform1i(at("uMode"), cfg.mode)
        GLES30.glUniform1f(at("uLimitedRange"), if (cfg.limitedRange) 1f else 0f)
        if (cfg.mode == MODE_DV_P5) {
            val rpu = current
            GLES30.glUniform3fv(at("uLo"), 1, rpu.pivotLo, 0)
            GLES30.glUniform3fv(at("uHi"), 1, rpu.pivotHi, 0)
            GLES30.glUniform4fv(at("uPivots"), 6, rpu.pivots, 0)
            GLES30.glUniform4fv(at("uCoeffs"), 24, rpu.coeffs, 0)
            GLES30.glUniform4fv(at("uMmr"), 144, rpu.mmr, 0)
            // The matrices are stored row-major, hence transpose = true.
            GLES30.glUniformMatrix3fv(at("uYccToRgb"), 1, true, rpu.yccToRgb, 0)
            GLES30.glUniform3fv(at("uYccOffset"), 1, rpu.yccOffset, 0)
            GLES30.glUniformMatrix3fv(at("uLmsToRgb"), 1, true, rpu.lmsToRgb, 0)
            GLES30.glUniform1f(at("uPeakPq"), rpu.peakPq)
        } else {
            GLES30.glUniform1f(at("uPeakPq"), cfg.peakPq)
        }

        GLES30.glDrawArrays(GLES30.GL_TRIANGLE_STRIP, 0, 4)
        EGLExt.eglPresentationTimeANDROID(egl.display, output, frameTimeNs)
        if (!EGL14.eglSwapBuffers(egl.display, output)) {
            VeLog.w(TAG) { "eglSwapBuffers failed: 0x${Integer.toHexString(EGL14.eglGetError())}" }
        }
    }

    private fun releaseOutput() {
        if (output == EGL14.EGL_NO_SURFACE) return
        egl.makeCurrent(egl.pbuffer)
        EGL14.eglDestroySurface(egl.display, output)
        output = EGL14.EGL_NO_SURFACE
    }

    private fun buildProgram(): Int {
        fun compile(type: Int, source: String): Int {
            val shader = GLES30.glCreateShader(type)
            GLES30.glShaderSource(shader, source)
            GLES30.glCompileShader(shader)
            val ok = IntArray(1)
            GLES30.glGetShaderiv(shader, GLES30.GL_COMPILE_STATUS, ok, 0)
            check(ok[0] != 0) { "shader: ${GLES30.glGetShaderInfoLog(shader)}" }
            return shader
        }
        val program = GLES30.glCreateProgram()
        GLES30.glAttachShader(program, compile(GLES30.GL_VERTEX_SHADER, VERTEX_SHADER))
        GLES30.glAttachShader(program, compile(GLES30.GL_FRAGMENT_SHADER, FRAGMENT_SHADER))
        GLES30.glLinkProgram(program)
        val ok = IntArray(1)
        GLES30.glGetProgramiv(program, GLES30.GL_LINK_STATUS, ok, 0)
        check(ok[0] != 0) { "program: ${GLES30.glGetProgramInfoLog(program)}" }
        return program
    }

    /** An ES 3 context with a 1x1 pbuffer to stay current while there is no output. */
    private class EglContext {
        val display: EGLDisplay = EGL14.eglGetDisplay(EGL14.EGL_DEFAULT_DISPLAY)
        val config: EGLConfig
        private val context: EGLContext
        val pbuffer: EGLSurface

        init {
            val version = IntArray(2)
            check(EGL14.eglInitialize(display, version, 0, version, 1)) { "eglInitialize" }
            val attributes = intArrayOf(
                EGL14.EGL_RENDERABLE_TYPE, EGLExt.EGL_OPENGL_ES3_BIT_KHR,
                EGL14.EGL_SURFACE_TYPE, EGL14.EGL_WINDOW_BIT or EGL14.EGL_PBUFFER_BIT,
                EGL14.EGL_RED_SIZE, 8, EGL14.EGL_GREEN_SIZE, 8, EGL14.EGL_BLUE_SIZE, 8,
                EGL14.EGL_NONE,
            )
            val configs = arrayOfNulls<EGLConfig>(1)
            val count = IntArray(1)
            check(
                EGL14.eglChooseConfig(display, attributes, 0, configs, 0, 1, count, 0) && count[0] > 0,
            ) { "eglChooseConfig" }
            config = configs[0]!!
            context = EGL14.eglCreateContext(
                display, config, EGL14.EGL_NO_CONTEXT,
                intArrayOf(EGL14.EGL_CONTEXT_CLIENT_VERSION, 3, EGL14.EGL_NONE), 0,
            )
            check(context != EGL14.EGL_NO_CONTEXT) { "eglCreateContext" }
            pbuffer = EGL14.eglCreatePbufferSurface(
                display, config,
                intArrayOf(EGL14.EGL_WIDTH, 1, EGL14.EGL_HEIGHT, 1, EGL14.EGL_NONE), 0,
            )
            makeCurrent(pbuffer)
        }

        fun makeCurrent(surface: EGLSurface) {
            check(EGL14.eglMakeCurrent(display, surface, surface, context)) { "eglMakeCurrent" }
        }

        fun release() {
            EGL14.eglMakeCurrent(
                display, EGL14.EGL_NO_SURFACE, EGL14.EGL_NO_SURFACE, EGL14.EGL_NO_CONTEXT,
            )
            EGL14.eglDestroySurface(display, pbuffer)
            EGL14.eglDestroyContext(display, context)
            EGL14.eglReleaseThread()
            // No eglTerminate: the display is shared with the rest of the process.
        }
    }

    companion object {
        const val MODE_DV_P5 = 0
        const val MODE_PQ = 1
        const val MODE_HLG = 2

        /**
         * Whether the GPU can read a decoded frame's raw YUV values, which the
         * conversion depends on. Checked once, on a throwaway thread so no
         * caller's GL state is touched.
         */
        val isSupported: Boolean by lazy {
            var supported = false
            val probe = Thread {
                try {
                    val egl = EglContext()
                    supported = GLES30.glGetString(GLES30.GL_EXTENSIONS)
                        ?.contains("GL_EXT_YUV_target") == true
                    egl.release()
                } catch (e: RuntimeException) {
                    VeLog.w(TAG) { "GL probe failed: ${e.message}" }
                }
            }
            probe.start()
            probe.join()
            if (!supported) VeLog.w(TAG) { "No GL_EXT_YUV_target; HDR/Dolby Vision cannot be converted" }
            supported
        }

        private val UNIFORMS = arrayOf(
            "uTexture", "uTexMatrix", "uMode", "uLimitedRange",
            "uLo", "uHi", "uPivots", "uCoeffs", "uMmr",
            "uYccToRgb", "uYccOffset", "uLmsToRgb", "uPeakPq",
        )

        private val VERTEX_SHADER = """
            #version 300 es
            uniform mat4 uTexMatrix;
            out vec2 vTexCoord;
            void main() {
                vec2 corner = vec2(gl_VertexID & 1, gl_VertexID >> 1);
                vTexCoord = (uTexMatrix * vec4(corner, 0.0, 1.0)).xy;
                gl_Position = vec4(corner * 2.0 - 1.0, 0.0, 1.0);
            }
        """.trimIndent()

        // DV P5 (IPT-PQ-c2 reshape), HDR10/PQ (incl. DV P8.1), or HLG (incl. DV P8.4)
        // -> linear BT.2020 -> tone map (BT.2390) -> BT.709 SDR.
        private val FRAGMENT_SHADER = """
            #version 300 es
            #extension GL_EXT_YUV_target : require
            precision highp float;
            precision highp int;

            uniform highp __samplerExternal2DY2YEXT uTexture;
            uniform int uMode;
            uniform float uLimitedRange;
            uniform vec3 uLo;
            uniform vec3 uHi;
            uniform vec4 uPivots[6];
            uniform vec4 uCoeffs[24];
            uniform vec4 uMmr[144];
            uniform mat3 uYccToRgb;
            uniform vec3 uYccOffset;
            uniform mat3 uLmsToRgb;
            uniform float uPeakPq;
            in vec2 vTexCoord;
            out vec4 outColor;

            const float M1 = 0.1593017578125;
            const float M2 = 78.84375;
            const float C1 = 0.8359375;
            const float C2 = 18.8515625;
            const float C3 = 18.6875;
            const float SDR_WHITE_PQ = 0.5806; // 203 nits
            const mat3 BT2020_TO_BT709 = mat3(
                 1.660491, -0.124550, -0.018151,
                -0.587641,  1.132900, -0.100579,
                -0.072850, -0.008349,  1.118730);

            vec3 pqToLinear(vec3 e) {
                vec3 p = pow(clamp(e, 0.0, 1.0), vec3(1.0 / M2));
                return pow(max(p - C1, 0.0) / (C2 - C3 * p), vec3(1.0 / M1));
            }

            float linearToPq(float l) {
                float p = pow(max(l, 0.0), M1);
                return pow((C1 + C2 * p) / (1.0 + C3 * p), M2);
            }

            float hlgToSceneChannel(float e) {
                float c = clamp(e, 0.0, 1.0);
                if (c <= 0.5) return (c * c) / 3.0;
                return (exp((c - 0.55991073) / 0.17883277) + 0.28466892) / 12.0;
            }

            vec3 hlgToLinear(vec3 e) {
                vec3 s = vec3(
                    hlgToSceneChannel(e.r),
                    hlgToSceneChannel(e.g),
                    hlgToSceneChannel(e.b));
                float ys = dot(s, vec3(0.2627, 0.6780, 0.0593));
                return max(s * pow(max(ys, 1e-7), 0.2) * (1000.0 / 10000.0), 0.0);
            }

            float reshape(int c, vec3 sig) {
                float s = sig[c];
                int piece = 0;
                for (int k = 0; k < 7; k++) {
                    if (s >= uPivots[c * 2 + k / 4][k % 4]) piece = k + 1;
                }
                vec4 co = uCoeffs[c * 8 + piece];
                if (co.w == 0.0) return clamp((co.z * s + co.y) * s + co.x, 0.0, 1.0);

                vec4 cross = vec4(sig.x * sig.y, sig.x * sig.z, sig.y * sig.z, sig.x * sig.y * sig.z);
                vec3 power = sig;
                vec4 crossPower = cross;
                float sum = co.x;
                int order = int(co.w);
                for (int j = 0; j < order; j++) {
                    int m = (c * 8 + piece) * 6 + j * 2;
                    sum += dot(uMmr[m].xyz, power) + dot(uMmr[m + 1], crossPower);
                    power *= sig;
                    crossPower *= cross;
                }
                return clamp(sum, 0.0, 1.0);
            }

            void main() {
                vec3 raw = texture(uTexture, vTexCoord).rgb;
                vec3 rgb;
                if (uMode == 0) {
                    vec3 sig = clamp(raw, uLo, uHi);
                    vec3 shaped = vec3(reshape(0, sig), reshape(1, sig), reshape(2, sig));
                    vec3 lms = pqToLinear(uYccToRgb * (shaped - uYccOffset));
                    rgb = max(uLmsToRgb * lms, 0.0); // 1.0 = 10000 nits
                } else {
                    float y;
                    float cb;
                    float cr;
                    if (uLimitedRange > 0.5) {
                        y = clamp((raw.r - 16.0 / 255.0) * (255.0 / 219.0), 0.0, 1.0);
                        cb = (raw.g - 128.0 / 255.0) * (255.0 / 224.0);
                        cr = (raw.b - 128.0 / 255.0) * (255.0 / 224.0);
                    } else {
                        y = clamp(raw.r, 0.0, 1.0);
                        cb = raw.g - 0.5;
                        cr = raw.b - 0.5;
                    }
                    // BT.2020 NCL YCbCr -> non-linear R'G'B'.
                    vec3 rgbPrime = clamp(vec3(
                        y + 1.4746 * cr,
                        y - 0.1645531268 * cb - 0.5713531268 * cr,
                        y + 1.8814 * cb), 0.0, 1.0);
                    if (uMode == 1) {
                        rgb = pqToLinear(rgbPrime);
                    } else {
                        rgb = hlgToLinear(rgbPrime);
                    }
                }

                // Compress highlights on the largest channel, which keeps the hue.
                float peak = max(max(rgb.r, rgb.g), rgb.b);
                float maxLum = SDR_WHITE_PQ / uPeakPq;
                float e = min(linearToPq(peak) / uPeakPq, 1.0);
                float knee = 1.5 * maxLum - 0.5;
                if (maxLum < 1.0 && e > knee) {
                    float t = (e - knee) / (1.0 - knee);
                    float t2 = t * t;
                    float t3 = t2 * t;
                    e = (2.0 * t3 - 3.0 * t2 + 1.0) * knee
                        + (t3 - 2.0 * t2 + t) * (1.0 - knee)
                        + (-2.0 * t3 + 3.0 * t2) * maxLum;
                }
                float mapped = pqToLinear(vec3(e * uPeakPq)).x;
                rgb *= mapped / max(peak, 1e-7) * (10000.0 / 203.0);

                // Desaturate what BT.709 cannot show instead of clipping it.
                vec3 sdr = BT2020_TO_BT709 * rgb;
                float luma = dot(sdr, vec3(0.2126, 0.7152, 0.0722));
                float low = min(min(sdr.r, sdr.g), sdr.b);
                if (low < 0.0 && luma > low) sdr = mix(sdr, vec3(luma), -low / (luma - low));
                outColor = vec4(pow(clamp(sdr, 0.0, 1.0), vec3(1.0 / 2.2)), 1.0);
            }
        """.trimIndent()
    }
}
