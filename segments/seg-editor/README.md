# seg-editor
Input: `EditJob` (job.schema.json) + `Captions` (captions.schema.json).
Output rows: `reel_mp4`, `cover_jpg`, `captions_srt` (and later `square_mp4`).
Preview watermark "Tailored for [Business]" is drawn only by the web preview, never burned into exports.
Pipeline order: probe -> reject over 90 s -> trim dead air -> loudness (-14 LUFS) -> burn captions -> render 1080x1920 H.264 -> cover frame.
