# Methods and scope

Measurements recorded on 27 November 2026 on a GMKtec EVO-X2, AMD Ryzen AI Max+ 395 / Strix Halo / Radeon 8060S (gfx1151), 64 GB unified memory, 32 GB BIOS GPU reservation, Windows 11.

The short benchmark is llama-bench pp512/tg128 with three repetitions and flash attention enabled. The 16k test is the longer-context measurement reported in the accompanying build README. Values in MEASUREMENTS.csv are rounded means from the recorded benchmark report. Units are tokens per second.

330 to 456 is a 38.18% increase in prompt-processing throughput relative to Vulkan b11580. A second Vulkan build b12755 measured 335, so the corresponding increase is 36.12%. 237 to 360 at 16k context is a 51.90% increase in prompt-processing throughput relative to the measured Vulkan baseline. These are build/system comparisons, not an isolated attribution of every gain to one patch. Generating answers is approximately unchanged; the shown MoE generation result is slightly slower.

The rdna-boosts version is v18-919794500-r368 (commit d829586b6d404d2549e980eadeedf004f476f079), applied to llama.cpp base 919794500. The resulting upstream patch tree is bc7898a2cfa2f5268160579a2933ed42f6168d76. The local Windows MoE bypass is commit a2995649cec81526981480107196d465cf810485. It is a local addition, not an upstream change. MoE measurements use RDNA_KEIN_RAM_LIMIT=1 and MOE_EXPERT_GTT=0. Other settings and runtime details: VERSION.txt and the build guide.

Perplexity was compared over 16 blocks of 512 tokens and fell within the reported error bars. This is limited evidence, not proof of equal quality for all tasks. MTP was not tested. Inkling 2 Mini is not supported by this frozen build.

The video also shows one real CAD-agent request with 148,239 newly processed tokens, zero cache reuse, 172 prompt tokens/s, about 14 min 20 s of prompt processing and 8.0 generated tokens/s. That observation is not a controlled benchmark and is not part of the Vulkan comparison. A separate server run lasted about 4 h 22 min. Neither observation is a promise for other machines.

Sources: the frozen binary-package README, VERSION and checksum manifest shipped with this release; upstream https://github.com/stew675/llama-cpp-rdna-boosts and https://github.com/ggml-org/llama.cpp. The local source ZIP SHA-256 is recorded in README.md. No private prompts, model weights, pictures, voices, local user paths or credentials are published.

The SHA256SUMS.txt copied from the build package describes its extracted binary payload. REPOSITORY-SHA256SUMS.txt describes the companion files in this folder. The release-side .zip.sha256 describes the downloadable archive itself.
