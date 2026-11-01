@echo off
rem Installs what build_win.bat -l -x needs, as its -u step does, without interactive prompts.
set "WG=winget install -e --source=winget --silent --accept-source-agreements --accept-package-agreements --disable-interactivity"
set "CUSTOM=--add Microsoft.VisualStudio.Component.VC.Tools.x86.x64 Microsoft.VisualStudio.Component.VC.CMake.Project Microsoft.VisualStudio.Component.Windows11SDK.22621 Microsoft.VisualStudio.Component.VC.Llvm.Clang Microsoft.VisualStudio.Component.VC.Llvm.ClangToolset"
%WG% --id=Microsoft.VisualStudio.BuildTools --force --custom "%CUSTOM%"
echo VS_RC=%errorlevel%
%WG% --id=Kitware.CMake
echo CMAKE_RC=%errorlevel%
%WG% --id=StrawberryPerl.StrawberryPerl
echo PERL_RC=%errorlevel%
%WG% --id=NSIS.NSIS
echo NSIS_RC=%errorlevel%
%WG% --id=Ninja-build.Ninja
echo NINJA_RC=%errorlevel%
