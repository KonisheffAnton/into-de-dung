# PixelLab movement arrows: PL01–PL10

These are ten static, unintegrated movement-path UI concepts. The selected output for each ID is `PLxx/refined.png`; first-pass images remain as `PLxx/image.png`. Parent review rejected most first-pass drafts because the model treated the prompt as scenery or route maps, so the selected edits use the actual native arrow overlays as shape references.

Each selected edit uses the matching `../native/Nxx-overlay.png`, cropped with pixel coordinates `(295, 375, 670, 520)` (375×145), resized by LANCZOS to 248×96 with no padding, and passed as the Pixen source image. The output is an unchanged provider PNG at 248×96 RGBA. On the board, place at `(295,375)` at 375×145 with nearest-neighbor sampling to compare against the native crop. This is a presentation scale-up only; keep raw PNGs unchanged.

The first PL01 gold edit is retained as `PL01/refined-discarded-gold.png`; it had the correct geometry but the wrong color. A first corrected POST received HTTP 429; after a 60-second cooldown, the identical request was accepted. The 429 did not create a job. The final ivory PL01 is `PL01/refined.png`.

`manifest.json` records prompts, job IDs, usage, hashes, dimensions, alpha counts, source transforms, and discarded trials. Request JSON contains the small transparent source crop encoded as base64 because PixelLab edit requests require it; provider responses with embedded base64 were not retained after extracting the unchanged PNG. The first-pass requests and compact receipts are also preserved per ID.

Usage: 10 first-pass Pixflux generations, 10 selected Pixen edit generations, and one discarded Pixen edit generation; 21 generations total. No animation, runtime integration, or art acceptance is implied.
