@echo off
setlocal
cd /d "%~dp0"
if not defined VULKAN_SDK (
    echo Set VULKAN_SDK to your installed Vulkan SDK directory.
    exit /b 1
)
where cl >nul 2>nul
if errorlevel 1 (
    echo Run this script from an x64 Native Tools Command Prompt for Visual Studio.
    exit /b 1
)
if not exist bin mkdir bin
cl /nologo /c /std:c++17 /EHsc /MT /O2 /I"%VULKAN_SDK%\Include" vma.cpp /Fobin\vma.obj
if errorlevel 1 exit /b 1
lib /nologo /OUT:bin\vma.lib bin\vma.obj
exit /b %errorlevel%