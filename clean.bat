@echo off
echo ================================================
echo         LIMPEZA DO PROJETO OCR MATRICULAS
echo ================================================

echo Limpando arquivos de build...

:: Remove pastas de build
if exist "build" (
    echo Removendo pasta build...
    rmdir /s /q "build"
)

if exist "dist" (
    echo Removendo pasta dist...
    rmdir /s /q "dist"
)

:: Remove arquivos do PyInstaller
if exist "*.spec" (
    echo Mantendo arquivos .spec ^(configuração^)
) 

:: Remove cache Python
echo Removendo cache Python...
for /d /r . %%d in (__pycache__) do @if exist "%%d" rd /s /q "%%d"
for /r . %%f in (*.pyc) do @if exist "%%f" del /q "%%f"
for /r . %%f in (*.pyo) do @if exist "%%f" del /q "%%f"

:: Remove arquivos temporários
echo Removendo arquivos temporários...
if exist "*.tmp" del /q "*.tmp"
if exist "*.temp" del /q "*.temp"
if exist "*.log" del /q "*.log"

:: Remove ambiente virtual se solicitado
set /p clean_venv="Remover ambiente virtual? (s/N): "
if /i "%clean_venv%"=="s" (
    if exist "venv" (
        echo Removendo ambiente virtual...
        rmdir /s /q "venv"
    )
    if exist ".venv" (
        echo Removendo ambiente virtual...
        rmdir /s /q ".venv"
    )
)

:: Remove arquivos do setuptools
echo Removendo arquivos do setuptools...
for /d /r . %%d in (*.egg-info) do @if exist "%%d" rd /s /q "%%d"

:: Remove arquivos do pytest
if exist ".pytest_cache" (
    echo Removendo cache do pytest...
    rmdir /s /q ".pytest_cache"
)

:: Remove arquivos de cobertura
if exist ".coverage" del /q ".coverage"
if exist "htmlcov" rmdir /s /q "htmlcov"

:: Remove arquivos do VS Code (opcional)
set /p clean_vscode="Remover configurações do VS Code? (s/N): "
if /i "%clean_vscode%"=="s" (
    if exist ".vscode" (
        echo Removendo configurações do VS Code...
        rmdir /s /q ".vscode"
    )
)

:: Remove arquivos do instalador
if exist "installer.nsi" del /q "installer.nsi"
if exist "OCR_Matriculas_Installer.exe" (
    set /p clean_installer="Remover instalador? (s/N): "
    if /i "%clean_installer%"=="s" (
        del /q "OCR_Matriculas_Installer.exe"
        echo Instalador removido.
    )
)

:: Remove versão portável
if exist "OCR_Matriculas_Portable" (
    set /p clean_portable="Remover versão portável? (s/N): "
    if /i "%clean_portable%"=="s" (
        rmdir /s /q "OCR_Matriculas_Portable"
        echo Versão portável removida.
    )
)

echo.
echo ================================================
echo              LIMPEZA CONCLUÍDA!
echo ================================================
echo.
echo Arquivos mantidos:
echo - Código fonte ^(src/^)
echo - Configurações ^(*.spec, requirements.txt^)
echo - Scripts de build ^(*.bat^)
echo - Documentação ^(*.md^)
echo.
echo Para rebuild completo, execute: build.bat
echo.
pause