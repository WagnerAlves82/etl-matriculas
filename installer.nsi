Name "OCR Matriculas v1.0.0" 
OutFile "OCR_Matriculas_Installer.exe" 
InstallDir "$PROGRAMFILES\OCR_Matriculas" 
RequestExecutionLevel admin 
 
Page directory 
Page instfiles 
 
Section 
  SetOutPath $INSTDIR 
  File /r "installer_build\app\*" 
  CreateShortCut "$DESKTOP\OCR Matriculas.lnk" "$INSTDIR\OCR_Matriculas.exe" 
  CreateDirectory "$SMPROGRAMS\OCR Matriculas" 
  CreateShortCut "$SMPROGRAMS\OCR Matriculas\OCR Matriculas.lnk" "$INSTDIR\OCR_Matriculas.exe" 
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\OCR_Matriculas" "DisplayName" "OCR Matriculas" 
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\OCR_Matriculas" "UninstallString" "$INSTDIR\uninstall.exe" 
  WriteUninstaller $INSTDIR\uninstall.exe 
SectionEnd 
 
Section "Uninstall" 
  Delete $INSTDIR\*.* 
  RMDir /r $INSTDIR 
  Delete "$DESKTOP\OCR Matriculas.lnk" 
  RMDir /r "$SMPROGRAMS\OCR Matriculas" 
  DeleteRegKey HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\OCR_Matriculas" 
SectionEnd 
