@echo off
title FNF-WebPort Asset Converter
cd /d "%~dp0"

echo ==================================================
echo   FNF-WebPort One-Click Audio ^& Video Converter
echo ==================================================
echo.

:: Check if FFmpeg is installed
where ffmpeg >nul 2>&1
if errorlevel 1 (
    echo [ERROR] FFmpeg was not found on your PC!
    echo.
    echo To install it automatically on Windows 10/11, open Command Prompt and run:
    echo   winget install Gyan.FFmpeg
    echo.
    echo Then restart your PC and run this script again.
    pause
    exit /b
)

echo [1/2] Converting all .ogg audio files to .mp3...
echo --------------------------------------------------
for /r %%f in (*.ogg) do (
    if not exist "%%~dpnf.mp3" (
        echo Converting: "%%~nxf"
        ffmpeg -loglevel error -y -i "%%f" -codec:a libmp3lame -qscale:a 2 "%%~dpnf.mp3"
    ) else (
        echo Skipping ^(already exists^): "%%~nxf"
    )
)

echo.
echo [2/2] Re-encoding .mp4 videos to H.264 ^(for Weekend 1 cutscenes^)...
echo --------------------------------------------------
for /r %%v in (*.mp4) do (
    echo Re-encoding: "%%~nxv"
    ffmpeg -loglevel error -y -i "%%v" -c:v libx264 -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart "%%~dpnv_temp.mp4"
    if not errorlevel 1 (
        move /y "%%~dpnv_temp.mp4" "%%v" >nul
    ) else (
        if exist "%%~dpnv_temp.mp4" del "%%~dpnv_temp.mp4"
        echo [!] Failed to convert: "%%~nxv"
    )
)

echo.
echo ==================================================
echo   Done! All audio and video files are ready.
echo ==================================================
pause
