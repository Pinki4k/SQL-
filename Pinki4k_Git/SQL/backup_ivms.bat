@echo off
REM backup_ivms.bat
REM Ejecuta sql\04_backup.sql con la cuenta de Windows (-E): no guarda contraseñas.
REM Programar en el Programador de tareas de Windows (ver README).

sqlcmd -S localhost\SQLEXPRESS -E -i "C:\BackupsSQL_IVMS\backup_ivms.sql"

REM Opcional: borrar backups con más de 30 días
REM forfiles /p "C:\BackupsSQL_IVMS" /m *.bak /d -30 /c "cmd /c del @path"
