# PixelLab

PixelLab ran the briefed concepts through `POST /generate-image-v2` at
512×256 with `no_background=false`, using the shared prompt followed by each
variant description. Completed PNGs are preserved byte-for-byte under
`<ID>/image.png`; request, response, job, status, and usage receipts are next to
each image. Provider JSON omits base64 payloads while the original PNG bytes
remain available as image files.

Nineteen variants completed and consumed 25 generations each, for 475
generations total. H05 was attempted once and returned HTTP 402
(`Insufficient resources. Remaining: 0`); no image was returned and the POST
was not repeated. The source brief remains authoritative for the requested
content of each concept.

Validation found 19/20 images, all 512×256 and fully opaque, with 19 distinct
SHA-256 hashes. The visual contact sheet was checked against the shield,
undead, freeze, and heal assignments; H05 is absent due to the provider error.
These concept images are not runtime assets and do not imply art selection.
