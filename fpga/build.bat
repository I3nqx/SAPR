@echo off
rem Сборка проекта project1 (Quartus II 13.0.1 Web Edition, плата DE1)
rem Запускать из каталога fpga.

set QUARTUS_BIN=C:\altera\13.0sp1\quartus\bin

"%QUARTUS_BIN%\quartus_map.exe" project1
if errorlevel 1 goto error

"%QUARTUS_BIN%\quartus_fit.exe" project1
if errorlevel 1 goto error

"%QUARTUS_BIN%\quartus_asm.exe" project1
if errorlevel 1 goto error

"%QUARTUS_BIN%\quartus_sta.exe" project1
if errorlevel 1 goto error

rem Файл прошивки для конфигурационной микросхемы EPCS4 платы DE1
"%QUARTUS_BIN%\quartus_cpf.exe" -c -d EPCS4 output_files\project1.sof output_files\project1_epcs4.pof
if errorlevel 1 goto error

echo.
echo Сборка завершена: output_files\project1.sof, output_files\project1_epcs4.pof
goto end

:error
echo.
echo ОШИБКА сборки
exit /b 1

:end
