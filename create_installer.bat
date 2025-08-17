@echo off
echo ================================================
echo    CRIANDO INSTALADOR OCR MATRICULAS
echo ================================================

:: Verifica se NSIS está instalado (para criar instalador)
where makensis >nul 2>&1
if errorlevel 1 (
    echo AVISO: NSIS não encontrado. Criando apenas pasta portável.
    goto :portable
)

echo [1/3] Criando script de instalação NSIS...

:: Cria o script .nsi
(
echo !include "MUI2.nsh"
echo.
echo Name "OCR Matrículas v1.0.0"
echo OutFile "OCR_Matriculas_Installer.exe"
echo InstallDir "$PROGRAMFILES\OCR_Matriculas"
echo RequestExecutionLevel admin
echo.
echo !insertmacro MUI_PAGE_WELCOME
echo !insertmacro MUI_PAGE_LICENSE "LICENSE.txt"
echo !insertmacro MUI_PAGE_DIRECTORY
echo !insertmacro MUI_PAGE_INSTFILES
echo !insertmacro MUI_PAGE_FINISH
echo.
echo !insertmacro MUI_UNPAGE_WELCOME
echo !insertmacro MUI_UNPAGE_CONFIRM
echo !insertmacro MUI_UNPAGE_INSTFILES
echo !insertmacro MUI_UNPAGE_FINISH
echo.
echo !insertmacro MUI_LANGUAGE "Portuguese"
echo.
echo Section "Programa Principal" SecMain
echo   SetOutPath "$INSTDIR"
echo   File /r "dist\*"
echo   
echo   CreateDirectory "$SMPROGRAMS\OCR Matrículas"
echo   CreateShortCut "$SMPROGRAMS\OCR Matrículas\OCR Matrículas.lnk" "$INSTDIR\OCR_Matriculas.exe"
echo   CreateShortCut "$DESKTOP\OCR Matrículas.lnk" "$INSTDIR\OCR_Matriculas.exe"
echo   
echo   WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\OCR_Matriculas" "DisplayName" "OCR Matrículas"
echo   WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\OCR_Matriculas" "UninstallString" "$INSTDIR\uninstall.exe"
echo   WriteUninstaller "$INSTDIR\uninstall.exe"
echo SectionEnd
echo.
echo Section "Uninstall"
echo   Delete "$INSTDIR\*"
echo   RMDir /r "$INSTDIR"
echo   Delete "$SMPROGRAMS\OCR Matrículas\*"
echo   RMDir "$SMPROGRAMS\OCR Matrículas"
echo   Delete "$DESKTOP\OCR Matrículas.lnk"
echo   DeleteRegKey HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\OCR_Matriculas"
echo SectionEnd
) > installer.nsi

echo [2/3] Criando arquivo de licença...
if not exist LICENSE.txt (
    echo MIT License > LICENSE.txt
    echo. >> LICENSE.txt
    echo Copyright ^(c^) 2025 OCR Matrículas >> LICENSE.txt
    echo. >> LICENSE.txt
    echo Este software é fornecido "como está", sem garantias. >> LICENSE.txt
)

echo [3/3] Compilando instalador...
makensis installer.nsi

if exist "OCR_Matriculas_Installer.exe" (
    echo ================================================
    echo        INSTALADOR CRIADO COM SUCESSO!
    echo ================================================
    echo Arquivo: OCR_Matriculas_Installer.exe
    goto :end
) else (
    echo ERRO: Falha na criação do instalador!
)

:portable
echo ================================================
echo      CRIANDO VERSÃO PORTÁVEL
echo ================================================

if not exist "dist\OCR_Matriculas.exe" (
    echo ERRO: Execute build.bat primeiro para criar o executável!
    pause
    exit /b 1
)

:: Cria pasta portável
if exist "OCR_Matriculas_Portable" rmdir /s /q "OCR_Matriculas_Portable"
mkdir "OCR_Matriculas_Portable"

echo Copiando arquivos...
xcopy "dist\*" "OCR_Matriculas_Portable\" /s /e /y

:: Cria script de execução
(
echo @echo off
echo cd /d "%%~dp0"
echo start OCR_Matriculas.exe
) > "OCR_Matriculas_Portable\Executar_OCR.bat"

:: Cria README
(
echo OCR MATRICULAS - VERSÃO PORTÁVEL
echo ================================
echo.
echo Para executar o programa:
echo 1. Execute 'Executar_OCR.bat' OU
echo 2. Execute 'OCR_Matriculas.exe' diretamente
echo.
echo Requisitos:
echo - Windows 7/8/10/11 ^(64-bit^)
echo - Pelo menos 2GB de RAM
echo.
echo Suporte: seu.email@exemplo.com
) > "OCR_Matriculas_Portable\LEIA-ME.txt"

echo ================================================
echo      VERSÃO PORTÁVEL CRIADA!
echo ================================================
echo Pasta: OCR_Matriculas_Portable
echo Execute: Executar_OCR.bat

:end
echo.
pause