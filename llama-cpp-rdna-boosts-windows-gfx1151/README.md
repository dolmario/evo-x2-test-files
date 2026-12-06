> **Newer build without the local patch:** [r439](../llama-cpp-rdna-boosts-windows-gfx1151-r439). The MoE load fix is upstream since r436; this r368 page documents the older build and the measurements shown in the earlier video.
> **Neuerer Build ohne lokalen Patch:** [r439](../llama-cpp-rdna-boosts-windows-gfx1151-r439). Die Korrektur steckt seit r436 im Original; diese Seite beschreibt den älteren r368-Build und die Messwerte aus dem früheren Video.

# Windows download · Strix Halo / gfx1151

[Download ZIP (187,215,825 bytes)](https://github.com/dolmario/evo-x2-test-files/releases/download/r368-gfx1151-20261128/llama-rdna-boosts-r368-win-gfx1151.zip) · [Release and checksum](https://github.com/dolmario/evo-x2-test-files/releases/tag/r368-gfx1151-20261128)

ZIP SHA-256: `1723f679841b88c1184829157e3963116de82fff5abf11f6d1fb569ddc03d107`

The binaries and packaged runtime files match the source build used for the measurements below. ZIP integrity and extraction were checked. A GPU smoke test launched specifically from the extracted redistribution folder has not been performed. No model weights are included. Narration/thumbnail generation is separate from these inference measurements.

Die Binärdateien und Runtime-Dateien sind bytegleich mit dem für die Messungen verwendeten Build. ZIP-Integrität und Entpacken sind geprüft. Ein eigener GPU-Start direkt aus dem entpackten Weitergabepaket wurde noch nicht durchgeführt. Modellgewichte sind nicht enthalten.

See [MEASUREMENTS.csv](MEASUREMENTS.csv), [METHODS.md](METHODS.md), [VERSION.txt](VERSION.txt), [build instructions](bauen/BAUANLEITUNG.md), [local MoE patch](patch/) and [licenses](LIZENZEN/).

---

# llama.cpp + rdna-boosts r368 – Windows-Build für Strix Halo (gfx1151)

**Deutsch** · [English below](#english)

Inoffizieller Windows-Build von [llama.cpp](https://github.com/ggml-org/llama.cpp) mit dem Patchsatz
[llama-cpp-rdna-boosts](https://github.com/stew675/llama-cpp-rdna-boosts) (Release `v18-919794500-r368`)
über HIP/ROCm 10.1. Upstream gibt es nur Patches und Linux-Container, keine Windows-Binärdateien.

> **Nur für AMD Ryzen AI Max (Strix Halo, Radeon 8060S/8050S, gfx1151).** Andere GPUs werden nicht
> erkannt. Der CPU-Teil ist für Zen 5 optimiert (`-march=native`). Keine Garantie, kein Support.

## Was drin ist
- `llama-server`, `llama-cli`, `llama-mtmd-cli` (Bild+Text), `llama-bench`, `llama-perplexity`, `llama-quantize`, `llama-gguf-split`, `llama`
- HIP-Runtime aus ROCm/TheRock 10.1 (`amdhip64_7`, `amd_comgr`, `hiprtc`, `rocm_kpack`, rocBLAS, hipBLAS, hipBLASLt, rocSOLVER, origami) samt gfx1151-Kernels in `rocblas\` und `hipblaslt\`
- `patch\` – der eine lokale Zusatzpatch (siehe unten)
- `bauen\` – Bauskript und Anleitung zum Selbstbauen
- `LIZENZEN\` – alle Lizenztexte (MIT, Apache-2.0 mit LLVM-Ausnahme, BSD-2)

## Voraussetzungen
1. Windows 11 x64, aktueller AMD-Adrenalin-Treiber.
2. **Microsoft Visual C++ Redistributable 2015–2022+ (x64)**, aktuelle Fassung: <https://aka.ms/vs/17/release/vc_redist.x64.exe> (enthält `msvcp140`, `vcruntime140`, `libomp140`).
3. BIOS: GPU-Speicher (UMA/VRAM-Reserve) so groß wie nötig für das Modell.

## Start
Alles im entpackten Ordner lassen – **die DLLs müssen neben der exe liegen.**

```powershell
.\llama-server.exe -m D:\modelle\Qwen3.8-27B-UD-Q4_K_XL.gguf -ngl 99 -fa on -c 32768 --port 8080
```

Prüfen in der Startausgabe: Gerät `ROCm0 ... gfx1151` und die Zeile
`moe_cache_init: HIP runtime ... from <dieser Ordner>`. Steht dort `System32`, wird die HIP-Runtime
des Grafiktreibers geladen – dann bricht das Einlesen stark ein (Bericht: 39,8 statt 370,7 t/s).

HTTPS ist nicht eingebaut (`-hf` lädt nichts herunter). Modelle als GGUF lokal ablegen.

## MoE-Modelle unter Windows (lokaler Patch)
Der rdna-boosts-„GTT expert store“ vergleicht die Modellgröße mit dem freien **Windows**-RAM und
übersieht die feste BIOS-VRAM-Reserve. MoE-Modelle (z. B. Qwen3.6-35B-A3B) werden dann abgewiesen:
`weights … do not fit in RAM … streaming is not available`.

Dieser Build enthält dafür **einen** lokalen Patch (`patch\0001-lokal-RDNA_KEIN_RAM_LIMIT.patch`,
nicht von upstream). Er ist **nur aktiv, wenn die Umgebungsvariable gesetzt ist**; ohne sie verhält
sich der Build wie das Original:

```powershell
$env:RDNA_KEIN_RAM_LIMIT = "1"
$env:MOE_EXPERT_GTT = "0"
.\llama-server.exe -m D:\modelle\Qwen3.6-35B-A3B-UD-Q4_K_XL.gguf -ngl 99 -fa on -c 32768
```

Damit liegen alle Experten wie bei Vulkan im GPU-Speicher; der GTT-Store selbst wird dabei nicht
genutzt. Reicht der GPU-Speicher nicht, scheitert das Laden wie bei jedem anderen Build.

## Eigene Messwerte (EVO-X2, 64 GB, 32 GB GPU-Reserve, Windows 11)
`llama-bench` pp512/tg128, 3 Wiederholungen, `-fa 1`, t/s:

| Modell | | Vulkan b11580 | ROCm b12649 (ohne Patches) | **dieser Build** |
|---|---|---|---|---|
| Qwen3.8-27B UD-Q4_K_XL | Einlesen | 330 | 371 | **456** |
| | Schreiben | 12,4 | 12,0 | 12,5 |
| dto. bei 16k Kontext | Einlesen | 237 | 321 | **360** |
| | Schreiben | 11,7 | 10,9 | 11,7 |
| Qwen3.6-35B-A3B (MoE, mit Patch) | Einlesen | 1621 | 1637 | **2185** |
| | Schreiben | 60,5 | 54,5 | 58,4 |

Perplexity (16×512 Token) bei allen Builds innerhalb der Fehlerbalken. **Das Schreibtempo steigt
nicht** – Gewinne gibt es beim Einlesen langer Prompts (Agenten, RAG, lange Dokumente).
Dauerbetrieb: `llama-server` mit Qwen3.8-27B + Bildprojektor und 262 144 Token Kontext lief bei uns
über 4 Stunden ohne Fehler.

## Bekannte Grenzen
- Nur gfx1151. Inkling 2 Mini (`inkling2_loop`) wird von diesem Stand nicht geladen.
- MTP-Spekulation ist von uns nicht getestet (upstream: Windows-Decode-Lücke, Issue #293).
- Unsignierte exe – Windows SmartScreen kann warnen.
- Der Patchsatz erscheint mehrmals täglich neu; dieser Build veraltet schnell. Mit `bauen\` selbst neu bauen.

## Version
Siehe `VERSION.txt` und `SHA256SUMS.txt`.

---

<a id="english"></a>
# English

Unofficial Windows build of llama.cpp with the
[llama-cpp-rdna-boosts](https://github.com/stew675/llama-cpp-rdna-boosts) patch set (release
`v18-919794500-r368`) on HIP/ROCm 10.1. Upstream ships patches and Linux containers only.

> **AMD Ryzen AI Max (Strix Halo, Radeon 8060S/8050S, gfx1151) only.** CPU part optimised for Zen 5
> (`-march=native`). No warranty, no support.

**Requirements:** Windows 11 x64, current AMD Adrenalin driver, current Microsoft Visual C++
Redistributable x64 (<https://aka.ms/vs/17/release/vc_redist.x64.exe>).

**Run:** keep all files together – the DLLs must sit next to the exe.
`.\llama-server.exe -m model.gguf -ngl 99 -fa on -c 32768`. Check that the startup log shows
`ROCm0 ... gfx1151` and `moe_cache_init: HIP runtime ... from <this folder>`; if it says System32, the
driver's HIP runtime was picked up and prefill drops sharply. No HTTPS (`-hf` does not download).

**MoE on Windows (local patch, not upstream):** the GTT expert store compares model size with free
Windows RAM and ignores the fixed BIOS VRAM carve-out, so MoE models are rejected. Set
`RDNA_KEIN_RAM_LIMIT=1` and `MOE_EXPERT_GTT=0` to skip that check and keep all experts in GPU memory.
Without the variable the build behaves like upstream. Patch: `patch\0001-lokal-RDNA_KEIN_RAM_LIMIT.patch`.

**Our numbers (EVO-X2, 64 GB):** prefill +38 % (Qwen3.8-27B, 330→456 t/s vs Vulkan), +52 % at 16k
context, MoE +35 % with the patch; decode unchanged (~12.5 t/s on 27B dense). Perplexity within error
bars. 4+ h server run with 262k context and vision projector without errors.

**Limits:** gfx1151 only; Inkling 2 Mini not supported; MTP untested; unsigned binaries; the patch set
moves fast – rebuild with `bauen\` (build script + guide).

Licenses in `LIZENZEN\`: llama.cpp (MIT), rdna-boosts (MIT + NOTICE), HIP/CLR, TheRock, rocBLAS,
hipBLAS, hipBLASLt, origami, rocm-core (MIT), rocSOLVER (BSD-2), amd_comgr (Apache-2.0 with LLVM exception).
