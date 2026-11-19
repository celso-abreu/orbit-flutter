# Third-party notices

## Google service marks

The image assets in assets/google_2026/ identify optional Google integrations. They are
shown only to identify the corresponding service; their inclusion does not
imply sponsorship or endorsement.

### Contacts

- File: `assets/google_2026/contacts.png`
- Artwork: Google Contacts gradient redesign announced November 2, 2026.
- Primary reference: [Google's icon refresh announcement](https://blog.google/products-and-platforms/products/messages/updated-icons-messages-phone-contacts/).
- Source image mirror: [9to5Google coverage and announcement artwork](https://9to5google.com/2026/11/02/google-messages-phone-icon-gradient-redesign/).
- Author: Google LLC.
- Processing: the Contacts artwork was cropped from the published image, its white matte removed, then proportionally resized and transparently padded. The logo was not generated or redrawn. Source URLs are also embedded in the PNG metadata.
- Google's copyright and trademark rights apply. This asset is shown only to identify the optional Google Contacts integration; no public-domain or standalone open-source license is asserted.

### YouTube

- File: `youtube.svg`
- Wikimedia Commons source: [YouTube full-color icon (2024).svg](https://commons.wikimedia.org/wiki/File:YouTube_full-color_icon_(2024).svg)
- Authors listed on Commons: Google, Inc.; vector by Logopedia
- License information on Commons: Public domain (`PD-logo`); trademarked.

Trademark rights may still apply even where the vector artwork is in the public
domain. See each linked Wikimedia Commons file page for the current licensing
and trademark notices.

## Icon font subsets supplied by the project maintainer

The project maintainer supplied the following fonts and confirmed authorization
on 2026-11-16 to use and redistribute them with Orbit and in this repository:

| Original font | Version | Bundled subset |
|---|---|---|
| Luminous Symbols (luminous-symbols.woff2) | 1.068 | assets/fonts/orbit_luminous_symbols.ttf |
| Google Symbols (google-symbols.woff2) | 2.878 | assets/fonts/orbit_google_symbols.ttf |

Original copyright notices (also retained inside the subset fonts):

- Luminous Symbols: Copyright 2026 Google LLC. All Rights Reserved.
- Google Symbols: Copyright 2025 Google LLC. All Rights Reserved.

The bundled files are renamed TrueType subsets containing only the selected
Unicode glyphs. The complete original webfonts are not included. Provenance
hashes and glyph selections are recorded in `tools/orbit_icons.json` at the
repository root; `tools/build_icon_fonts.py` reproduces the subsets.

No standalone open-source license accompanied the supplied files. This project
does not represent them as Apache-licensed Material Symbols, grant rights to
Google trademarks, or confer a separate license for third-party reuse. Preserve
the applicable authorization and copyright notices when distributing these assets.
The Orbit symbol and the existing Google connector marks remain unchanged.


## Local Falcon3 inference on Android

- [llama.cpp](https://github.com/ggml-org/llama.cpp/tree/2d8a32502909ca065c41c4cf5f2fb1c427c047fc)
  (The ggml authors, MIT License) is linked into the Android library. Its [license](packages/orbit_local_models/android/src/main/resources/META-INF/LICENSE-llama.cpp.txt)
  is included as an APK resource.
- The I2_S layout is documented by [Microsoft BitNet](https://github.com/microsoft/BitNet/blob/933e8950bda04566893fe19194a35e46c5f29bd3/src/ggml-bitnet-mad.cpp).
  Orbit repacks the ternary values into the upstream TQ1_0 format, with FP16 scales.
- TII Falcon3 Instruct 1.58bit weights are not included in this repository or the APK.
  The user can download them from TII's Hugging Face repositories under the
  [TII Falcon License 2.0](https://falconllm.tii.ae/falcon-terms-and-conditions.html).
