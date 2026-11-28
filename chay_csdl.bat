@echo off
rem =====================================================================
rem  chay_csdl.bat - Nap toan bo CSDL cellphones_btl2 (bang, ham, 27 trigger,
rem  thu tuc, du lieu mau) vao MySQL tren may, roi (tuy chon) chay cac file test.
rem
rem  chay_csdl.bat        : chi nap CSDL
rem  chay_csdl.bat test   : nap CSDL roi chay tat ca file trong sql\test
rem
rem  LUU Y: file SQL xoa roi tao lai database cellphones_btl2 (khong dung toi
rem  database khac nhu BKBOOKS).
rem =====================================================================
setlocal
cd /d "%~dp0"
set "MYSQL=C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
if not exist "%MYSQL%" set "MYSQL=mysql"

set /p MYSQL_PWD=Nhap mat khau MySQL root:
echo.
echo [1] Nap BTL2_L10_Nhom07.sql ...
"%MYSQL%" -u root --default-character-set=utf8mb4 < BTL2_L10_Nhom07.sql
if errorlevel 1 (
  echo LOI: nap that bai. Kiem tra lai mat khau MySQL.
  goto :ket_thuc
)
"%MYSQL%" -u root --default-character-set=utf8mb4 -t cellphones_btl2 -e "SELECT (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='cellphones_btl2') AS SoBang, (SELECT COUNT(*) FROM information_schema.triggers WHERE trigger_schema='cellphones_btl2') AS SoTrigger, (SELECT COUNT(*) FROM information_schema.routines WHERE routine_schema='cellphones_btl2' AND routine_type='PROCEDURE') AS SoThuTuc, (SELECT COUNT(*) FROM information_schema.routines WHERE routine_schema='cellphones_btl2' AND routine_type='FUNCTION') AS SoHam"

if /i not "%~1"=="test" goto :xong
echo.
echo [2] Chay cac file test (dong ERROR 1644 la ca SAI co chu dich) ...
if not exist ket_qua_test mkdir ket_qua_test
for %%f in (sql\test\*.sql) do (
  echo     %%~nf
  "%MYSQL%" -u root --default-character-set=utf8mb4 --force -t cellphones_btl2 < "%%f" > "ket_qua_test\%%~nf.txt" 2>&1
)
echo     Ket qua luu trong thu muc ket_qua_test\
echo     Luu y: chay test xong nen chay lai chay_csdl.bat de co du lieu mau sach.

:xong
echo.
echo XONG.
:ket_thuc
set "MYSQL_PWD="
pause
