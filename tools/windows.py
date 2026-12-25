#!/usr/bin/env python3
"""Packs build/windows as one complete ZIP and as numbered parts with a BAT that joins them again.
Run after the Windows export:  python3 tools/windows.py <version> <short sha> [part size in MB]
Writes build/packages/windows-<version>-<sha>/ and tests that the parts make the same ZIP."""
import hashlib, os, shutil, sys, zipfile
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
def sha(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        for b in iter(lambda: f.read(1 << 22), b''): h.update(b)
    return h.hexdigest()

BAT = r'''@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Combine HEXODUS
rem Joins the numbered parts beside this file into the complete ZIP. The parts are never changed.
set "OUT=@ZIP@"
set "TMPZIP=@ZIP@.joining"
set "WANT=@SHA@"
set "SIZE=@SIZE@"
set "BAD="
pushd "%~dp0"
if not exist "%~nx0" goto :nofolder
echo.
echo   HEXODUS @VERSION@ (@COMMIT@)
echo   Checking @COUNT@ parts. This can take a few minutes.
echo.
@CHECKS@
if defined BAD goto :badparts
if not exist "%OUT%" goto :join
echo.
echo   "%OUT%" is already here.
set "ANSWER="
set /p "ANSWER=  Replace it? Type Y for yes, anything else for no: "
if /i not "%ANSWER%"=="Y" goto :kept

:join
if exist "%TMPZIP%" del /q "%TMPZIP%"
echo.
echo   Joining the parts...
copy /b @JOIN@ "%TMPZIP%" >nul
if errorlevel 1 goto :nocopy
echo   Checking the finished ZIP...
call :sum "%TMPZIP%"
if /i not "%GOT%"=="%WANT%" goto :badzip
move /y "%TMPZIP%" "%OUT%" >nul
if errorlevel 1 goto :nomove
echo.
echo   Done. The ZIP is complete and correct:
echo   "%OUT%"
echo.
echo   Next: right-click it, choose Extract All, then open HEXODUS.exe.
set "CODE=0"
goto :end

:part
if not exist "%~1" (
  echo   MISSING   %~1
  set "BAD=1"
  exit /b 0
)
if not "%~z1"=="%~2" (
  echo   DAMAGED   %~1  ^(wrong size: download it again^)
  set "BAD=1"
  exit /b 0
)
call :sum "%~1"
if /i not "%GOT%"=="%~3" (
  echo   DAMAGED   %~1  ^(wrong contents: download it again^)
  set "BAD=1"
  exit /b 0
)
echo   good      %~1
exit /b 0

:sum
set "GOT="
for /f "skip=1 delims=" %%H in ('certutil -hashfile "%~1" SHA256') do if not defined GOT set "GOT=%%H"
if defined GOT set "GOT=%GOT: =%"
exit /b 0

:badparts
echo.
echo   Nothing was joined. Put every part in this folder, then run this file again.
goto :fail
:nofolder
echo   This folder could not be opened. Extract or copy the files to a normal folder first.
set "CODE=1"
goto :pause
:kept
echo   The ZIP that was here has been kept. Nothing was changed.
goto :fail
:nocopy
if exist "%TMPZIP%" del /q "%TMPZIP%"
echo   The parts could not be joined. Check that the disk has room for another @ROOM@ GB.
goto :fail
:badzip
del /q "%TMPZIP%"
echo   The finished ZIP did not match, so it was removed. Run this file again.
goto :fail
:nomove
echo   The ZIP could not be renamed. Close any program that is using "%OUT%".
echo   The correct copy is here: "%TMPZIP%"
goto :fail
:fail
set "CODE=1"
:end
popd
:pause
echo.
if not defined HEXODUS_NO_PAUSE pause
exit /b %CODE%
'''
README = '''HEXODUS @VERSION@ (commit @COMMIT@) for Windows, 64-bit

Two ways to get the game. Both give the same files.

1. COMPLETE ZIP
   Download @ZIP@ (@MB@ MB).
   Right-click it, choose Extract All, then open HEXODUS.exe.
   Keep HEXODUS.exe and HEXODUS.pck in the same folder.

2. SPLIT DOWNLOAD
   Download all @COUNT@ parts and Combine-HEXODUS.bat into one folder:
@LIST@
   Double-click Combine-HEXODUS.bat. It checks each part, joins them and checks
   the result. You then have @ZIP@: extract it as above.
   The parts are kept. You need about @ROOM@ GB of free space for the ZIP.

The game is not signed. If Windows shows "Windows protected your PC", choose
More info, then Run anyway. Do the same for the BAT file.

SHA-256 of the complete ZIP:
@SHA@
'''
def main():
    version, commit = sys.argv[1:3]; part = int(float(sys.argv[3]) * 1e6) if len(sys.argv) > 3 else 190_000_000
    src = os.path.join(ROOT, 'build/windows'); name = f'HEXODUS-{version}-{commit}-windows-x86_64'
    out = os.path.join(ROOT, 'build/packages', f'windows-{version}-{commit}'); os.makedirs(out, exist_ok=True)
    for a, b in (('docs/PLAY.md', 'HOW-TO-PLAY.txt'), ('art/Cinzel-OFL.txt', ''), ('art/Lato-OFL.txt', ''), ('docs/NOTICES.txt', ''), ('docs/Godot-COPYRIGHT.txt', '')): shutil.copy(os.path.join(ROOT, a), os.path.join(src, b or os.path.basename(a)))
    zp = os.path.join(out, name + '.zip')
    with zipfile.ZipFile(zp, 'w', zipfile.ZIP_DEFLATED, compresslevel=6) as z:
        for f in sorted(os.listdir(src)):
            if f.endswith('.tmp') or f.startswith('.'): continue
            z.write(os.path.join(src, f), f'{name}/{f}')
    with zipfile.ZipFile(zp) as z: assert z.testzip() is None; print('\n'.join(f'{i.file_size:>12} {i.filename}' for i in z.infolist()))
    whole = sha(zp); size = os.path.getsize(zp); parts = []
    with open(zp, 'rb') as f:
        while True:
            left = part; first = f.read(min(left, 1 << 22))
            if not first: break
            p = f'{zp}.{len(parts) + 1:03d}'
            with open(p, 'wb') as g:
                while first: g.write(first); left -= len(first); first = f.read(min(left, 1 << 22)) if left else b''
            parts.append(p)
    h = hashlib.sha256()
    for p in parts: h.update(open(p, 'rb').read())
    assert h.hexdigest() == whole
    names = [os.path.basename(p) for p in parts]; sums = [sha(p) for p in parts]
    fill = {'ZIP': name + '.zip', 'SHA': whole, 'SIZE': str(size), 'VERSION': version, 'COMMIT': commit, 'COUNT': str(len(parts)), 'MB': f'{size / 1e6:,.0f}', 'ROOM': f'{size / 1e9 + .05:.1f}',
        'CHECKS': '\n'.join(f'call :part "{n}" {os.path.getsize(p)} {s}' for n, p, s in zip(names, parts, sums)), 'JOIN': ' + '.join(f'"{n}"' for n in names), 'LIST': '\n'.join(f'     {n}  ({os.path.getsize(p) / 1e6:,.0f} MB)' for n, p in zip(names, parts))}
    for f, text in (('Combine-HEXODUS.bat', BAT), ('README-Windows.txt', README)):
        for k, v in fill.items(): text = text.replace('@' + k + '@', v)
        open(os.path.join(out, f), 'w', newline='').write(text.replace('\n', '\r\n'))
    with open(os.path.join(out, 'SHA256SUMS.txt'), 'w') as f:
        for p in [zp] + parts + [os.path.join(out, x) for x in ('Combine-HEXODUS.bat', 'README-Windows.txt')]: f.write(f'{sha(p)}  {os.path.basename(p)}\n')
    print(whole, size, len(parts), 'parts in', out)
main()
