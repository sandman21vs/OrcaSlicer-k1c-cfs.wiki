@echo off
rem Runs inside the Windows VM. job.cmd sync BRANCH | deps | app | pack
rem Each step is a label, because %errorlevel% inside a parenthesised block keeps its parse-time value.
rem The deps stay inside the checkout: their patch steps use paths relative to the repository root.
cd /d C:\build\OrcaSlicer || exit /b 1
goto :%1

:sync
git fetch --depth 1 origin +refs/heads/%2:refs/remotes/origin/%2 || exit /b 1
rem -f brings back the preset JSONs the pack step of the last build pruned from this checkout
git checkout -q -f --detach origin/%2 || exit /b 1
git clean -fdq resources\profiles || exit /b 1
git rev-parse --short HEAD
exit /b 0

:deps
call build_win.bat -d -l -x --arch x64 -j 8 --deps-dir C:/build/OrcaSlicer/deps/build
exit /b %errorlevel%

:app
call build_win.bat --installer --tests -i -l -x --arch x64 -j 8 --build-dir build --deps-dir C:/build/OrcaSlicer/deps/build
exit /b %errorlevel%

:pack
call scripts\build_preset_cache.bat --prune-source build resources\profiles build\OrcaSlicer\resources\profiles
if errorlevel 1 exit /b 1
if not exist C:\build\out mkdir C:\build\out
del /q C:\build\out\*
cd build || exit /b 1
tar -a -cf C:\build\out\OrcaSlicer_Windows_x64_portable.zip OrcaSlicer
if errorlevel 1 exit /b 1
for %%f in (OrcaSlicer*.exe) do copy /y "%%f" C:\build\out\
exit /b 0
