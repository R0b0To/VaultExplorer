package io.github.anilbeesetti.nextlib.media3ext.ffdecoder;

import android.net.Uri;
import androidx.annotation.OptIn;
import androidx.media3.common.util.UnstableApi;
import androidx.media3.datasource.DataSource;
import androidx.media3.datasource.DataSpec;
import androidx.media3.extractor.ExtractorOutput;
import androidx.media3.extractor.PositionHolder;
import java.io.Closeable;
import java.io.IOException;
import java.util.Collections;

/**
 * Typed bridge over NextLib's Kotlin-{@code internal} (JVM-{@code public})
 * {@link FfmpegProgressiveMediaExtractor} and {@link ReopeningDataSource},
 * matching the pattern of {@link FfmpegPcmDecoder} and {@link FfmpegStillDecoder}.
 * Written in Java because Kotlin forbids cross-module access to {@code internal}
 * classes even within the same package.
 */
@OptIn(markerClass = UnstableApi.class)
public final class FfmpegDemuxerBridge implements Closeable {

  private final ReopeningDataSource source;
  private final FfmpegProgressiveMediaExtractor extractor;

  private FfmpegDemuxerBridge(
      ReopeningDataSource source, FfmpegProgressiveMediaExtractor extractor) {
    this.source = source;
    this.extractor = extractor;
  }

  /**
   * Opens [dataSource] at [uri] and probes the container via FFmpeg.
   * Always takes ownership of [dataSource], closing it on failure or in {@link #close()}.
   */
  public static FfmpegDemuxerBridge open(
      DataSource dataSource, Uri uri, ExtractorOutput output) throws IOException {
    ReopeningDataSource reopening = new ReopeningDataSource(dataSource);
    FfmpegProgressiveMediaExtractor extractor =
        new FfmpegProgressiveMediaExtractor(reopening, SubtitleRenderingMode.MEDIA3);
    boolean ok = false;
    try {
      long length = reopening.open(new DataSpec(uri));
      extractor.init(reopening, uri, Collections.emptyMap(), 0L, length, output);
      ok = true;
      return new FfmpegDemuxerBridge(reopening, extractor);
    } finally {
      if (!ok) {
        try {
          extractor.release();
        } catch (Exception ignored) {
          // Best-effort cleanup.
        }
        try {
          reopening.close();
        } catch (Exception ignored) {
          // Best-effort cleanup.
        }
      }
    }
  }

  public int read(PositionHolder positionHolder) throws IOException {
    return extractor.read(positionHolder);
  }

  public void seek(long position, long timeUs) {
    extractor.seek(position, timeUs);
  }

  @Override
  public void close() {
    try {
      extractor.release();
    } catch (Exception ignored) {
      // Best-effort cleanup.
    }
    try {
      source.close();
    } catch (Exception ignored) {
      // Best-effort cleanup.
    }
  }
}
