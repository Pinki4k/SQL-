-- 04_backup.sql
-- Backup con la fecha en el nombre del archivo.
-- Nota: la opción COMPRESSION NO está soportada en SQL Server Express.

DECLARE @ruta NVARCHAR(260) =
    'C:\BackupsSQL_IVMS\iVMS_Asistencia_' + FORMAT(GETDATE(), 'yyyyMMdd') + '.bak';

BACKUP DATABASE iVMS_Asistencia
TO DISK = @ruta
WITH INIT, CHECKSUM, STATS = 10;
