@echo off
echo ================================================
echo     BUILD LIGHT - OCR MATRICULAS (ECONOMIA)
echo ================================================

echo [1/4] Verificando espaço em disco...
for /f "tokens=3" %%a in ('dir /-c "%~d0" ^| find "bytes free"') do set FreeSpace=%%a
echo Espaço livre: %FreeSpace% bytes

echo [2/4] Criando venv light...
if exist "venv" rmdir /s /q venv
python -m venv venv --without-pip
call venv\Scripts\activate.bat

echo [3/4] Instalando apenas dependências essenciais...
python -m ensurepip --upgrade
pip install --no-cache-dir google-cloud-vision==3.4.0
pip install --no-cache-dir opencv-python-headless==4.8.0.76
pip install --no-cache-dir pillow==10.0.0
pip install --no-cache-dir numpy==1.24.4
pip install --no-cache-dir pyinstaller==6.3.0

echo [4/4] Build com configuração mínima...
pyinstaller --onefile --noconsole --name OCR_Matriculas_Light src/core/main.py

echo ================================================
echo          BUILD LIGHT CONCLUÍDO!
echo ================================================
if exist "dist\OCR_Matriculas_Light.exe" (
    echo ✅ Executável criado: dist\OCR_Matriculas_Light.exe
) else (
    echo ❌ Falha no build light
)
pause