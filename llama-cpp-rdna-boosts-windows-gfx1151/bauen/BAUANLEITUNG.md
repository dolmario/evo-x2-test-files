# Selbst bauen (Windows, gfx1151)

So ist dieser Build entstanden (EVO-X2, 27.11.2026). Bauzeit etwa 45 min mit 6 Kernen; kein GPU-Zugriff nötig.

## 1. Werkzeuge
- **Visual Studio Build Tools 2026** mit Workload „Desktopentwicklung mit C++“ (18.12 benutzt).
- **CMake ≥ 4.4** und **Ninja**: `winget install Kitware.CMake Ninja-build.Ninja`
- **Git für Windows** (enthält Git-Bash für das Patch-Skript).
- **Python 3.12** (für die ROCm-pip-Pakete).

## 2. ROCm 10.1 als pip-Paket (eigene venv!)
Nicht in eine bestehende ComfyUI-/PyTorch-venv installieren – dort hängt meist eine ältere ROCm-Version.

```powershell
mkdir C:\rdna\arbeit; cd C:\rdna
py -3.12 -m venv arbeit\rocm-venv
arbeit\rocm-venv\Scripts\pip install --index-url https://stable.repo.amd.com/rocm/whl-next/ "rocm[libraries,devel,device-gfx1151]==10.1.0"
```
Größe etwa 7,6 GB. Auf `repo.amd.com/rocm/whl/gfx1151/` gab es am 27.11.2026 nur bis 7.13.

## 3. Quellen holen und Patches anwenden
In **Git-Bash**:
```bash
cd /c/rdna/arbeit
git clone https://github.com/stew675/llama-cpp-rdna-boosts boosts
git -C boosts checkout v18-919794500-r368
git clone https://github.com/ggml-org/llama.cpp
cd llama.cpp
git config core.autocrlf false        # sonst gilt der Baum als "nicht sauber"
git checkout 919794500                 # Basis aus boosts/release.json -> "base"
git reset --hard
../boosts/scripts/apply-all.sh . ../boosts
```
Wichtig: Das Skript nutzt `git am`. **Nicht** `git apply` auf die Sammeldatei – das verliert laut
upstream stillschweigend Teile. Kontrolle: `git rev-parse HEAD^{tree}` muss `bc7898a2…` ergeben (release.json → `tree`).

## 4. Optional: lokaler Patch für MoE unter Windows
```bash
git am /c/PFAD/ZUM/PAKET/patch/0001-lokal-RDNA_KEIN_RAM_LIMIT.patch
```
Wirkt nur mit `RDNA_KEIN_RAM_LIMIT=1`, siehe README.

## 5. Bauen
Pfade oben in `BAUEN.cmd` anpassen, dann in einer normalen Eingabeaufforderung `BAUEN.cmd` starten.
Konfiguration: `-DGGML_HIP=ON -DGPU_TARGETS=gfx1151 -DGGML_HIP_GRAPHS=ON`, Compiler Clang aus dem ROCm-venv.
Hinweis: Der CPU-Teil wird mit `-march=native` für die eigene CPU gebaut.

## 6. DLLs neben die exe
`BAUEN.cmd` kopiert die HIP-Runtime, die BLAS-DLLs und die Kernel-Ordner `rocblas\` und `hipblaslt\`
aus `_rocm_sdk_devel\bin` nach `build\bin`. Ohne diesen Schritt lädt Windows die `amdhip64_7.dll`
des Grafiktreibers aus System32 – dann bleibt der Host-Pinning-Bereich klein und das Einlesen bricht ein.

## 7. Prüfen
```powershell
.\build\bin\llama-cli.exe --list-devices     # ROCm0: Radeon 8060S (gfx1151)
```
Beim Modellstart muss `moe_cache_init: HIP runtime ... from <build\bin>` erscheinen.
