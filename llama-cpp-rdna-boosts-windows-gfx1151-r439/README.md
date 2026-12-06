# Windows download · Strix Halo / gfx1151 · r439 (no local patch)

[Download ZIP (223,769,032 bytes)](https://github.com/dolmario/evo-x2-test-files/releases/download/r439-gfx1151-20261206/llama-rdna-boosts-r439-win-gfx1151.zip) · [Release and checksum](https://github.com/dolmario/evo-x2-test-files/releases/tag/r439-gfx1151-20261206)

ZIP SHA-256: `9b96e23a13c2b0a385ec0b86c5b2e782aba0c8ed5ca791cfee11816400231874`

This is the unmodified upstream release `v18-81a22ceb7-r439`. The local Windows MoE patch of the earlier r368 build is no longer needed: the fix is upstream since r436 ([issue #439](https://github.com/stew675/llama-cpp-rdna-boosts/issues/439)). The binaries and packaged runtime files match the build we tested. A GPU smoke test launched specifically from the extracted redistribution folder has not been performed. No model weights are included.

Die Binärdateien und Runtime-Dateien sind bytegleich mit dem getesteten Build. Ein eigener GPU-Start direkt aus dem entpackten Weitergabepaket wurde noch nicht durchgeführt. Der lokale Patch des früheren r368-Builds ist nicht mehr nötig, die Korrektur steckt seit r436 im Original. Modellgewichte sind nicht enthalten.

See [MEASUREMENTS.csv](MEASUREMENTS.csv), [METHODS.md](METHODS.md), [VERSION.txt](VERSION.txt), [build instructions](bauen/BAUANLEITUNG.md) and [licenses](LIZENZEN/). Older build with the local patch: [r368](../llama-cpp-rdna-boosts-windows-gfx1151).

---

# llama.cpp + rdna-boosts r439 – Windows-Build für Strix Halo (gfx1151)

**Deutsch** · [English below](#english)

Inoffizieller Windows-Build von [llama.cpp](https://github.com/ggml-org/llama.cpp) mit dem Patchsatz
[llama-cpp-rdna-boosts](https://github.com/stew675/llama-cpp-rdna-boosts) (Release `v18-81a22ceb7-r439`)
über HIP/ROCm 10.1. Upstream gibt es nur Patches und Linux-Container, keine Windows-Binärdateien.

**Neu gegenüber r368: kein lokaler Patch mehr.** Der Fehler, dass MoE-Modelle unter Windows mit fester
BIOS-VRAM-Reserve abgewiesen wurden („do not fit in RAM“), ist upstream seit r436 behoben
([Issue #439](https://github.com/stew675/llama-cpp-rdna-boosts/issues/439)). Dieser Build ist der
unveränderte Release-Stand; `RDNA_KEIN_RAM_LIMIT` und `MOE_EXPERT_GTT=0` werden nicht mehr gebraucht
und sollten **nicht** gesetzt sein.

> **Nur für AMD Ryzen AI Max (Strix Halo, Radeon 8060S/8050S, gfx1151).** Andere GPUs werden nicht
> erkannt. Der CPU-Teil ist für Zen 5 optimiert (`-march=native`). Keine Garantie, kein Support.

## Was drin ist
- `llama-server`, `llama-cli`, `llama-completion`, `llama-mtmd-cli` (Bild+Text), `llama-bench`, `llama-perplexity`, `llama-quantize`, `llama-gguf-split`, `llama`
- HIP-Runtime aus ROCm/TheRock 10.1 (`amdhip64_7`, `amd_comgr`, `hiprtc`, `rocm_kpack`, rocBLAS, hipBLAS, hipBLASLt, rocSOLVER, origami) samt gfx1151-Kernels in `rocblas\` und `hipblaslt\`
- `bauen\` – Bauskript und Anleitung zum Selbstbauen
- `LIZENZEN\` – alle Lizenztexte (MIT, Apache-2.0 mit LLVM-Ausnahme, BSD-2)

## Voraussetzungen
1. Windows 11 x64, aktueller AMD-Adrenalin-Treiber.
2. **Microsoft Visual C++ Redistributable 2015–2022+ (x64)**, aktuelle Fassung: <https://aka.ms/vs/17/release/vc_redist.x64.exe> (enthält `msvcp140`, `vcruntime140`, `libomp140`).
3. BIOS: GPU-Speicher (UMA/VRAM-Reserve) so groß wie nötig für das Modell.

## Start
Alles im entpackten Ordner lassen – **die DLLs müssen neben der exe liegen.**

```powershell
.\llama-server.exe -m D:\modelle\Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf -ngl 999 -fa on -lzm on -c 32768 --port 8080
```

Prüfen in der Startausgabe: Gerät `ROCm0 ... gfx1151` und die Zeile
`moe_cache_init: HIP runtime ... from <dieser Ordner>`. Steht dort `System32`, wird die HIP-Runtime
des Grafiktreibers geladen – dann bricht das Einlesen stark ein.

HTTPS ist nicht eingebaut (`-hf` lädt nichts herunter). Modelle als GGUF lokal ablegen.

## Qwen4-35B-A3B und andere Modelle mit großer Per-Layer-Tabelle
Qwen4 hält eine etwa 11 GiB große Per-Layer-Embedding-Tabelle („PLE/Engram“) absichtlich im Hauptspeicher.
Ohne weitere Option wird das Modell unter Windows deshalb abgewiesen, wenn zu wenig freier Windows-RAM da
ist. Mit **`-lzm on`** (`--lazy-mode on`) lädt es; die Meldung beim Abweisen nennt auch
`--override-tensor per_layer_token_embd.weight=ROCm0` als Alternative. `-lme` hat auf Windows mit fester
VRAM-Reserve keine Wirkung (die Startausgabe sagt das).

## Eigene Messwerte (EVO-X2, 64 GB, Windows 11)
Qwen4-35B-A3B UD-Q4_K_XL, `llama-bench` pp512/tg128, 3 Wiederholungen, `-fa 1 -lzm on`:
Einlesen **1261 t/s**, Schreiben **49,9 t/s**. Zum Vergleich Vulkan (llama.cpp b12994): 1281 / 50,4.
Ein Prompt mit 73 444 Token wurde ohne Fehler eingelesen (1177 t/s) und beantwortet. Getestet wurde nur
dieses eine Modell; das Schreibtempo ändert sich gegenüber Vulkan nicht.

## Bekannte Grenzen
- Nur gfx1151. Inkling 2 Mini (`inkling2_loop`) ist von uns nicht getestet.
- MTP-Spekulation ist von uns nicht getestet.
- Unsignierte exe – Windows SmartScreen kann warnen.
- Der Patchsatz erscheint mehrmals täglich neu; dieser Build veraltet schnell. Mit `bauen\` selbst neu bauen.

## Version
Siehe `VERSION.txt` und `SHA256SUMS.txt`.

---

<a id="english"></a>
# English

Unofficial Windows build of llama.cpp with the
[llama-cpp-rdna-boosts](https://github.com/stew675/llama-cpp-rdna-boosts) patch set (release
`v18-81a22ceb7-r439`) on HIP/ROCm 10.1. Upstream ships patches and Linux containers only.

**New compared with r368: no local patch any more.** MoE models being refused on Windows with a fixed
BIOS VRAM carve-out ("do not fit in RAM") is fixed upstream since r436
([issue #439](https://github.com/stew675/llama-cpp-rdna-boosts/issues/439)). This build is the unmodified
release; `RDNA_KEIN_RAM_LIMIT` and `MOE_EXPERT_GTT=0` are no longer needed and should **not** be set.

> **AMD Ryzen AI Max (Strix Halo, Radeon 8060S/8050S, gfx1151) only.** CPU part optimised for Zen 5
> (`-march=native`). No warranty, no support.

**Requirements:** Windows 11 x64, current AMD Adrenalin driver, current Microsoft Visual C++
Redistributable x64 (<https://aka.ms/vs/17/release/vc_redist.x64.exe>).

**Run:** keep all files together – the DLLs must sit next to the exe.
`.\llama-server.exe -m model.gguf -ngl 999 -fa on -lzm on -c 32768`. Check that the startup log shows
`ROCm0 ... gfx1151` and `moe_cache_init: HIP runtime ... from <this folder>`; if it says System32, the
driver's HIP runtime was picked up and prefill drops sharply. No HTTPS (`-hf` does not download).

**Qwen4-35B-A3B:** it keeps an ~11 GiB per-layer embedding table (PLE/Engram) in host memory by design,
so without extra options it is refused on Windows when free Windows RAM is small. Use **`-lzm on`**
(`--lazy-mode on`); the refusal message also names `--override-tensor per_layer_token_embd.weight=ROCm0`.
`-lme` has no effect on Windows with a fixed VRAM carve-out (the startup log says so).

**Our numbers (EVO-X2, 64 GB):** Qwen4-35B-A3B UD-Q4_K_XL, `llama-bench` pp512 **1261 t/s**, tg128
**49.9 t/s** (Vulkan b12994: 1281 / 50.4). A 73,444-token prompt was read without error (1177 t/s) and
answered. Only this one model was tested; decode speed does not change compared with Vulkan.

**Limits:** gfx1151 only; Inkling 2 Mini and MTP not tested by us; unsigned binaries; the patch set moves
fast – rebuild with `bauen\` (build script + guide).

Licenses in `LIZENZEN\`: llama.cpp (MIT), rdna-boosts (MIT + NOTICE), HIP/CLR, TheRock, rocBLAS,
hipBLAS, hipBLASLt, origami, rocm-core (MIT), rocSOLVER (BSD-2), amd_comgr (Apache-2.0 with LLVM exception).
