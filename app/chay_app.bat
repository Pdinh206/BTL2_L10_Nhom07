@echo off
rem Chay ung dung BTL2 (3 man hinh: Danh sach, Them san pham, Thong ke).
rem Can da nap CSDL cellphones_btl2 (chay_csdl.bat trong thu muc BTL2_L10_Nhom07_Overleaf).
setlocal
cd /d "%~dp0"
set "MYSQL_BIN=C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
set "DB_HOST=127.0.0.1"
set "DB_PORT=3306"
set "DB_USER=root"
set "DB_NAME=cellphones_btl2"
set "PYTHONUTF8=1"
set /p DB_PASSWORD=Nhap mat khau MySQL root:
echo.
echo Dang chay app tai http://127.0.0.1:5000/danh-sach  (dong cua so nay de tat app)
start "" http://127.0.0.1:5000/danh-sach
python app.py
pause
