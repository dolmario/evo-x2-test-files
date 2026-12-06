@echo off
rem llama.cpp + rdna-boosts fuer gfx1151 (Strix Halo) unter Windows bauen. Nur CPU, keine GPU noetig.
rem Vorher: Schritte 1-4 aus BAUANLEITUNG.md. Pfade unten anpassen.
setlocal

rem --- anpassen ---------------------------------------------------------------
set D=C:\rdna\arbeit
set ROCM=%D%\rocm-venv\Lib\site-packages\_rocm_sdk_devel
set VCVARS=C:\Program Files (x86)\Microsoft Visual Studio\18\BuildTools\VC\Auxiliary\Build\vcvars64.bat
rem cmake und ninja muessen im PATH sein (winget install Kitware.CMake Ninja-build.Ninja)
set JOBS=6
rem ---------------------------------------------------------------------------

call "%VCVARS%" >nul || (echo vcvars64.bat nicht gefunden & exit /b 1)
set HIP_PATH=%ROCM%
set PATH=%ROCM%\lib\llvm\bin;%ROCM%\bin;%PATH%

cd /d "%D%\llama.cpp" || (echo llama.cpp-Ordner fehlt & exit /b 1)
cmake -S . -B build -G Ninja -DGGML_HIP=ON -DGPU_TARGETS=gfx1151 ^
  -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++ -DCMAKE_BUILD_TYPE=Release ^
  -DGGML_HIP_GRAPHS=ON -DLLAMA_CURL=OFF -DLLAMA_BUILD_TESTS=OFF || exit /b 1
cmake --build build --config Release -j %JOBS% || exit /b 1

rem HIP-Runtime und Bibliotheken neben die exe legen (sonst nimmt Windows die Treiber-DLL aus System32)
set B=build\bin
for %%f in (amdhip64_7.dll amd_comgr.dll hiprtc0716.dll hiprtc-builtins0716.dll rocm_kpack.dll ^
            hipblas.dll libhipblaslt.dll rocblas.dll rocsolver.dll origami.dll) do (
  copy /y "%ROCM%\bin\%%f" %B%\ >nul || echo WARNUNG: %%f nicht gefunden
)
rem Kernel-Bibliotheken (bei device-gfx1151 nur gfx1151-Kernels)
xcopy /e /i /y /q "%ROCM%\bin\rocblas" %B%\rocblas >nul
xcopy /e /i /y /q "%ROCM%\bin\hipblaslt" %B%\hipblaslt >nul
echo FERTIG: %D%\llama.cpp\%B%
exit /b 0
