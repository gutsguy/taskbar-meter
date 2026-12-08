; TaskbarMeter installer (NSIS 3). Build: makensis installer.nsi  (after build.cmd)
; Per-user install: no admin rights, no UAC prompt.
Unicode true
!searchparse /file "src\version.h" '#define VER_STR "' VERSION '"'

Name "TaskbarMeter"
OutFile "TaskbarMeter-Setup.exe"
InstallDir "$LOCALAPPDATA\Programs\TaskbarMeter"
RequestExecutionLevel user
SetCompressor /SOLID lzma
Icon "src\app.ico"
UninstallIcon "src\app.ico"
VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "TaskbarMeter"
VIAddVersionKey "FileDescription" "TaskbarMeter Setup"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" "MIT License"

!include "MUI2.nsh"
!define MUI_ICON "src\app.ico"
!define MUI_UNICON "src\app.ico"
!define MUI_FINISHPAGE_RUN "$INSTDIR\TaskbarMeter.exe"
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "Korean"

!define UNINST_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\TaskbarMeter"
!define RUN_KEY "Software\Microsoft\Windows\CurrentVersion\Run"

; A running copy keeps its exe locked: ask it to close (it handles WM_CLOSE) and wait up to 5 s.
!macro CloseRunning
  StrCpy $1 0
  close_loop:
    FindWindow $0 "TaskbarMeterMain"
    StrCmp $0 0 close_done
    SendMessage $0 ${WM_CLOSE} 0 0
    Sleep 250
    IntOp $1 $1 + 1
    IntCmp $1 20 close_done close_loop close_done
  close_done:
  Sleep 250
!macroend

Section
  !insertmacro CloseRunning
  SetOutPath "$INSTDIR"
  File "TaskbarMeter.exe"
  WriteUninstaller "$INSTDIR\uninstall.exe"
  CreateShortcut "$SMPROGRAMS\TaskbarMeter.lnk" "$INSTDIR\TaskbarMeter.exe"
  ; Start with Windows, in the same form the app writes (quoted path), so its menu shows it as on.
  WriteRegStr HKCU "${RUN_KEY}" "TaskbarMeter" '"$INSTDIR\TaskbarMeter.exe"'

  WriteRegStr HKCU "${UNINST_KEY}" "DisplayName" "TaskbarMeter"
  WriteRegStr HKCU "${UNINST_KEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNINST_KEY}" "Publisher" "gutsguy"
  WriteRegStr HKCU "${UNINST_KEY}" "URLInfoAbout" "https://github.com/gutsguy/taskbar-meter"
  WriteRegStr HKCU "${UNINST_KEY}" "DisplayIcon" "$INSTDIR\TaskbarMeter.exe"
  WriteRegStr HKCU "${UNINST_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINST_KEY}" "UninstallString" '"$INSTDIR\uninstall.exe"'
  WriteRegStr HKCU "${UNINST_KEY}" "QuietUninstallString" '"$INSTDIR\uninstall.exe" /S'
  WriteRegDWORD HKCU "${UNINST_KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINST_KEY}" "NoRepair" 1
  WriteRegDWORD HKCU "${UNINST_KEY}" "EstimatedSize" 200
SectionEnd

Section "Uninstall"
  !insertmacro CloseRunning
  Delete "$INSTDIR\TaskbarMeter.exe"
  Delete "$INSTDIR\uninstall.exe"
  RMDir "$INSTDIR"
  Delete "$SMPROGRAMS\TaskbarMeter.lnk"
  ; Only remove the autostart entry if it starts this installed copy.
  ReadRegStr $0 HKCU "${RUN_KEY}" "TaskbarMeter"
  StrCmp $0 '"$INSTDIR\TaskbarMeter.exe"' 0 +2
    DeleteRegValue HKCU "${RUN_KEY}" "TaskbarMeter"
  DeleteRegKey HKCU "Software\TaskbarMeter"
  DeleteRegKey HKCU "${UNINST_KEY}"
SectionEnd
