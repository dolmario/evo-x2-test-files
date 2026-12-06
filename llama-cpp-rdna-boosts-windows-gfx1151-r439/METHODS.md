# Methods and scope

Measurements recorded on 6 December 2026 on a GMKtec EVO-X2, AMD Ryzen AI Max+ 395 / Strix Halo / Radeon 8060S (gfx1151), 64 GB unified memory, fixed BIOS GPU reservation, Windows 11.

Model: Qwen4-35B-A3B UD-Q4_K_XL (two GGUF shards). The short benchmark is llama-bench pp512/tg128 with three repetitions and flash attention enabled (`-ngl 999 -fa 1`; for r439 also `-lzm on`, which this model needs on Windows). The Vulkan rows are the llama.cpp b12994 values from the Qwen4/MiniCPM5 companion folder (three repetitions). The r439 rows are the mean of three repetitions; standard deviation 11.81 (pp512) and 0.66 (tg128).

The long-prompt row is one request with 73,444 prompt tokens (14 copies of the upstream `prompts/prose-rdna-boosts.txt`), greedy sampling, seed 42, context 77,824, 64 generated tokens. It checks that the answer is coherent (upstream issue #431 described repeated single characters after about 71K tokens, fixed in r426); it is one run, not a controlled benchmark. It was run with Q4_K_XL, not the Q8_0 of that issue.

r439 was built from the unmodified release: rdna-boosts `v18-81a22ceb7-r439`, llama.cpp base 81a22ceb7, applied tree 5ac23338dd11fdef48c7867999fb1c7ae661235a (equal to `release.json`). Without `-lzm on` this model is refused on Windows; the refusal message names `--lazy-mode on` and `--override-tensor per_layer_token_embd.weight=ROCm0`. Results apply to this build, this model file and this device. No private prompts, model weights, pictures, voices, local user paths or credentials are published.

SHA256SUMS.txt describes the extracted binary payload, REPOSITORY-SHA256SUMS.txt the files in this folder, the release-side .zip.sha256 the downloadable archive.
