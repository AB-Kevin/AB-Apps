; Added to electron-builder's NSIS installer (package.json build.nsis.include).
;
; Installs the Poppins font family (build/fonts, SIL Open Font License) for the
; current Windows account, so Word and other programs can use it. Per-user fonts
; need no administrator, which keeps the installer prompt-free. The uninstaller
; leaves the fonts in place: documents made with them should keep working.

!include "WinMessages.nsh" ; HWND_BROADCAST, WM_FONTCHANGE

!define AB_FONTS_KEY "Software\Microsoft\Windows NT\CurrentVersion\Fonts"

; Installs one font. FILE is its name in build/fonts; NAME is its full name,
; which Windows registers it under.
!macro AB_InstallFont FILE NAME
  ClearErrors
  ReadRegStr $0 HKLM "${AB_FONTS_KEY}" "${NAME} (TrueType)"
  ; Already installed for all users: nothing to do.
  ${If} ${Errors}
    SetOutPath "$LOCALAPPDATA\Microsoft\Windows\Fonts"
    ; A copy that's already there may be in use, and overwriting it would
    ; stop the installer with an error, so it's kept.
    ${IfNot} ${FileExists} "$LOCALAPPDATA\Microsoft\Windows\Fonts\${FILE}"
      File "${BUILD_RESOURCES_DIR}\fonts\${FILE}"
      ; Makes it usable straight away, without signing out and back in.
      System::Call 'gdi32::AddFontResource(t "$LOCALAPPDATA\Microsoft\Windows\Fonts\${FILE}") i .r0'
    ${EndIf}
    WriteRegStr HKCU "${AB_FONTS_KEY}" "${NAME} (TrueType)" "$LOCALAPPDATA\Microsoft\Windows\Fonts\${FILE}"
  ${EndIf}
!macroend

!macro customInstall
  ; $0 belongs to electron-builder's own script too.
  Push $0
  !insertmacro AB_InstallFont "Poppins-Thin.ttf" "Poppins Thin"
  !insertmacro AB_InstallFont "Poppins-ThinItalic.ttf" "Poppins Thin Italic"
  !insertmacro AB_InstallFont "Poppins-ExtraLight.ttf" "Poppins ExtraLight"
  !insertmacro AB_InstallFont "Poppins-ExtraLightItalic.ttf" "Poppins ExtraLight Italic"
  !insertmacro AB_InstallFont "Poppins-Light.ttf" "Poppins Light"
  !insertmacro AB_InstallFont "Poppins-LightItalic.ttf" "Poppins Light Italic"
  !insertmacro AB_InstallFont "Poppins-Regular.ttf" "Poppins Regular"
  !insertmacro AB_InstallFont "Poppins-Italic.ttf" "Poppins Italic"
  !insertmacro AB_InstallFont "Poppins-Medium.ttf" "Poppins Medium"
  !insertmacro AB_InstallFont "Poppins-MediumItalic.ttf" "Poppins Medium Italic"
  !insertmacro AB_InstallFont "Poppins-SemiBold.ttf" "Poppins SemiBold"
  !insertmacro AB_InstallFont "Poppins-SemiBoldItalic.ttf" "Poppins SemiBold Italic"
  !insertmacro AB_InstallFont "Poppins-Bold.ttf" "Poppins Bold"
  !insertmacro AB_InstallFont "Poppins-BoldItalic.ttf" "Poppins Bold Italic"
  !insertmacro AB_InstallFont "Poppins-ExtraBold.ttf" "Poppins ExtraBold"
  !insertmacro AB_InstallFont "Poppins-ExtraBoldItalic.ttf" "Poppins ExtraBold Italic"
  !insertmacro AB_InstallFont "Poppins-Black.ttf" "Poppins Black"
  !insertmacro AB_InstallFont "Poppins-BlackItalic.ttf" "Poppins Black Italic"
  ; Tells open programs the font list changed. The timeout keeps a program
  ; that isn't responding from holding up the install.
  System::Call 'user32::SendMessageTimeout(p ${HWND_BROADCAST}, i ${WM_FONTCHANGE}, p 0, p 0, i 0x2, i 5000, *p .r0)'
  ; Puts the install folder back for anything electron-builder does next.
  SetOutPath "$INSTDIR"
  Pop $0
!macroend
