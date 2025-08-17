@echo off
setlocal enabledelayedexpansion
echo ================================================
echo   CRIANDO INSTALADOR PARA DISTRIBUIÇÃO
echo ================================================

:: Verifica se está executando como admin
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERRO: Execute como Administrador para criar o instalador!
    pause
    exit /b 1
)

echo [1/6] Verificando NSIS...
set "NSIS_PATH=C:\Program Files (x86)\NSIS\Bin\makensis.exe"
if exist "%NSIS_PATH%" (
    echo ✅ NSIS encontrado
) else (
    echo ❌ NSIS não encontrado
    echo Procurando em locais alternativos...
    
    if exist "C:\Program Files\NSIS\Bin\makensis.exe" (
        set "NSIS_PATH=C:\Program Files\NSIS\Bin\makensis.exe"
        echo ✅ NSIS encontrado em Program Files
    ) else (
        echo ❌ NSIS não encontrado. Por favor instale de: https://nsis.sourceforge.io/Download
        pause
        exit /b 1
    )
)

echo [2/6] Preparando ambiente...
if exist "installer_build" rmdir /s /q installer_build
if exist "venv" rmdir /s /q venv
if exist "temp_build" rmdir /s /q temp_build
mkdir installer_build
mkdir installer_build\app


echo [3/6] Criando executável...
python -m venv venv
call venv\Scripts\activate.bat

REM CORREÇÃO: Versões compatíveis + opencv-headless
pip install --no-cache-dir numpy==1.26.4
pip install --no-cache-dir scipy==1.10.1
pip install --no-cache-dir opencv-python==4.8.0.76
pip install --no-cache-dir google-cloud-vision==3.4.0
pip install --no-cache-dir pillow==10.0.0
pip install --no-cache-dir pyinstaller==6.3.0
pip install --no-cache-dir pytesseract
pip install --no-cache-dir pdf2image==1.16.3


REM Build SEM exclusões problemáticas
pyinstaller --onefile --windowed --name "OCR_Matriculas" ^
    --distpath "installer_build\app" ^
    --workpath "temp_build" ^
    --paths "src" ^
    --paths "src\core" ^
    --hidden-import=tkinter ^
    --hidden-import=tkinter.ttk ^
    --hidden-import=tkinter.filedialog ^
    --hidden-import=tkinter.messagebox ^
    --hidden-import=google.cloud.vision ^
    --hidden-import=google.auth ^
    --hidden-import=PIL ^
    --hidden-import=PIL.Image ^
    --hidden-import=numpy ^
    --hidden-import=cv2 ^
    --hidden-import=advanced_handwriting_ocr ^
    --hidden-import=data_cleaner_system ^
    "src\core\main.py"

echo [4/6] Verificando se executável foi criado...
if exist "installer_build\app\OCR_Matriculas.exe" (
    echo ✅ Executável criado com sucesso
) else (
    echo ❌ ERRO: Executável não foi criado!
    echo Verifique se há erros acima.
    pause
    exit /b 1
)

echo [5/6] Criando arquivos do instalador...
echo OCR MATRICULAS v1.0.0 > "installer_build\app\README.txt"
echo Desenvolvido por Castellani Sistemas >> "installer_build\app\README.txt"
echo Suporte: admin@jesusmaranatha.com >> "installer_build\app\README.txt"

:: Cria script NSIS simplificado
echo Name "OCR Matriculas v1.0.0" > installer.nsi
echo OutFile "OCR_Matriculas_Installer.exe" >> installer.nsi
echo InstallDir "$PROGRAMFILES\OCR_Matriculas" >> installer.nsi
echo RequestExecutionLevel admin >> installer.nsi
echo. >> installer.nsi
echo Page directory >> installer.nsi
echo Page instfiles >> installer.nsi
echo. >> installer.nsi
echo Section >> installer.nsi
echo   SetOutPath $INSTDIR >> installer.nsi
echo   File /r "installer_build\app\*" >> installer.nsi
echo   CreateShortCut "$DESKTOP\OCR Matriculas.lnk" "$INSTDIR\OCR_Matriculas.exe" >> installer.nsi
echo   CreateDirectory "$SMPROGRAMS\OCR Matriculas" >> installer.nsi
echo   CreateShortCut "$SMPROGRAMS\OCR Matriculas\OCR Matriculas.lnk" "$INSTDIR\OCR_Matriculas.exe" >> installer.nsi
echo   WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\OCR_Matriculas" "DisplayName" "OCR Matriculas" >> installer.nsi
echo   WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\OCR_Matriculas" "UninstallString" "$INSTDIR\uninstall.exe" >> installer.nsi
echo   WriteUninstaller $INSTDIR\uninstall.exe >> installer.nsi
echo SectionEnd >> installer.nsi
echo. >> installer.nsi
echo Section "Uninstall" >> installer.nsi
echo   Delete $INSTDIR\*.* >> installer.nsi
echo   RMDir /r $INSTDIR >> installer.nsi
echo   Delete "$DESKTOP\OCR Matriculas.lnk" >> installer.nsi
echo   RMDir /r "$SMPROGRAMS\OCR Matriculas" >> installer.nsi
echo   DeleteRegKey HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\OCR_Matriculas" >> installer.nsi
echo SectionEnd >> installer.nsi

echo [6/6] Compilando com NSIS...
"%NSIS_PATH%" installer.nsi

echo ================================================
echo              RESULTADO
echo ================================================

if exist "OCR_Matriculas_Installer.exe" (
    echo ✅ INSTALADOR CRIADO COM SUCESSO!
    echo 📁 Arquivo: OCR_Matriculas_Installer.exe
    
    for %%I in ("OCR_Matriculas_Installer.exe") do (
        echo 📦 Tamanho: %%~zI bytes
    )
    
    echo.
    echo 🚀 PRONTO PARA TESTAR!
    echo.
    echo Para testar em outro PC:
    echo 1. Copie OCR_Matriculas_Installer.exe
    echo 2. Execute como Administrador
    echo 3. Siga a instalação
    echo 4. Use os atalhos criados
    echo.
) else (
    echo ❌ ERRO: Instalador não foi criado!
    echo Verifique as mensagens de erro acima.
)

echo Limpando arquivos temporários...
rmdir /s /q "temp_build" 2>nul
rmdir /s /q "venv" 2>nul

pause