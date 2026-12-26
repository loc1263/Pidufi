@echo off
setlocal
rem Compila Pidufi con MinGW (MSYS2 UCRT64) + MuPDF. msys.bat busca MSYS2 (ver ese archivo si esta en otra ruta).
cd /d "%~dp0"
call "%~dp0msys.bat"
if errorlevel 1 exit /b 1
set PATH=%MSYS%\bin;%PATH%

call "%~dp0version.bat"
for /f "tokens=1-3 delims=." %%a in ("%VERSION%") do set VERDEFS=-DPIDUFI_VERSION=%VERSION% -DVER_MAJOR=%%a -DVER_MINOR=%%b -DVER_PATCH=%%c

set CXXFLAGS=-std=c++17 -O2 -Wall -DUNICODE -D_UNICODE -DNOMINMAX -DWIN32_LEAN_AND_MEAN -I%MSYS%\include %VERDEFS%
set LDFLAGS=-municode -mwindows -s -Wl,--gc-sections -static-libgcc -static-libstdc++ -L%MSYS%\lib
set LIBS=-Wl,-Bstatic -lmupdf -lgumbo -ljbig2dec -ljpeg -lfreetype -lharfbuzz -lpng16 -lbz2 -lbrotlienc -lbrotlidec -lbrotlicommon -lgraphite2 -lz -lglib-2.0 -lintl -lpcre2-8 -Wl,-Bdynamic -lopenjp2 -lcomdlg32 -lcomctl32 -lshell32 -lgdi32 -luser32 -lusp10 -lrpcrt4 -ldwrite -lws2_32 -lole32 -lwinmm -lshlwapi -luuid

windres %VERDEFS% res\pidufi.rc -O coff -o res\pidufi.o
if errorlevel 1 (
    echo Error al compilar los recursos.
    exit /b 1
)

g++ %CXXFLAGS% -ffunction-sections -fdata-sections src\*.cpp res\pidufi.o -o pidufi.exe %LDFLAGS% %LIBS%
if errorlevel 1 (
    echo Error al compilar.
    exit /b 1
)

rem DLL que necesita el ejecutable (las empaquetan el instalador y el portable).
for %%F in (libopenjp2-7 libwinpthread-1 libgcc_s_seh-1) do copy /y "%MSYS%\bin\%%F.dll" . >nul
echo Listo: pidufi.exe
