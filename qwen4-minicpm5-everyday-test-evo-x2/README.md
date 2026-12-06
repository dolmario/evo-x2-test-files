# Qwen4 and MiniCPM5 on AMD Strix Halo

Measurement data for the Dolmario Qwen4 everyday test, with MiniCPM5 and Qwen3.6 as comparison models. The tests ran on a GMKtec EVO-X2 with a Ryzen AI Max+ 395, 64 GB of memory and Windows.

## Measurements

| File | Contents |
|---|---|
| [TEMPO-LLAMA-BENCH.csv](TEMPO-LLAMA-BENCH.csv) | Input and output throughput in tokens per second from `llama-bench`. Each row includes the model, quantization, build, build commit, test and standard deviation. |
| [POSTEINGANG-ANFRAGEN.csv](POSTEINGANG-ANFRAGEN.csv) | Full request times and classification scores for three runs per model on the same set of 40 synthetic emails, including eight fraudulent emails. |
| [SHA256SUMS.txt](SHA256SUMS.txt) | SHA-256 checksums for both CSV files and this README. |

## Method

The throughput comparison used `llama.cpp b12994` with Vulkan and `rdna-boosts r425` with ROCm and a local memory adjustment. Each model used the same GGUF files across both builds. Quantization differs between models. Each run used `-ngl 999 -fa 1 -p 512 -n 128 -r 3`. The `pp512` test measures input processing for 512 tokens. The `tg128` test measures generation of 128 tokens. Each throughput number is a mean of three repetitions. The comparison covers both complete builds on this device.

## Windows download

The public [Dolmario r439 Windows build for Strix Halo (gfx1151)](https://github.com/dolmario/evo-x2-test-files/tree/main/llama-cpp-rdna-boosts-windows-gfx1151-r439) is the unmodified upstream release and needs no local patch: the Windows MoE load fix is upstream since r436 ([issue #439](https://github.com/stew675/llama-cpp-rdna-boosts/issues/439)). Qwen4 needs `-lzm on` on Windows. This video's measurements used our locally built r425 with a RAM patch; we re-checked the same Qwen4 file with r439 afterwards (pp512 1261, tg128 49.9 tokens/s, see the r439 folder). The earlier [r368 build](https://github.com/dolmario/evo-x2-test-files/tree/main/llama-cpp-rdna-boosts-windows-gfx1151) is superseded. The [upstream r425 release](https://github.com/stew675/llama-cpp-rdna-boosts/releases/tag/v18-81a22ceb7-r425) provides the patch set and release metadata used for the video.

## Inbox task

For the inbox task, each model categorized the same German-language test emails three times with thinking disabled. `duration_full_request_seconds` covers the full local router request. Model loading, caching and time to first token were not measured separately. Qwen4 and Qwen3.6 recognized all eight fraudulent emails each time. MiniCPM5 recognized seven in every run and missed the same fake payment demand.

For context, a separate Qwen4 request with 68,129 input tokens took 101.3 seconds on Vulkan and 65.0 seconds on the r425 build. The outputs were 251 and 193 tokens respectively. This is a separate full-request measurement and is not one of the `llama-bench` rows.

## Kurz auf Deutsch

Die erste CSV trennt Einlesen und Textausgabe. Die zweite zeigt Zeit und Treffer derselben Posteingangsaufgabe. Die Messdaten gelten für die getesteten Builds, Quantisierungen und dieses Gerät.

## Sources

- [llama.cpp](https://github.com/ggml-org/llama.cpp)
- [llama-cpp-rdna-boosts](https://github.com/stew675/llama-cpp-rdna-boosts)
