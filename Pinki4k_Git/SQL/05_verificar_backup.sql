-- 05_verificar_backup.sql
-- Un .bak no se puede abrir como un Excel: se verifica y se restaura en una
-- base de prueba para comprobar su contenido. NO toca la base original.

-- 1) Verificar que el archivo no está dañado
RESTORE VERIFYONLY
FROM DISK = 'C:\BackupsSQL_IVMS\iVMS_Asistencia_AAAAMMDD.bak'
WITH CHECKSUM;

-- 2) Ver los nombres lógicos de los archivos internos
RESTORE FILELISTONLY
FROM DISK = 'C:\BackupsSQL_IVMS\iVMS_Asistencia_AAAAMMDD.bak';

-- 3) Restaurar en una base de prueba (ajustar los nombres lógicos si difieren)
RESTORE DATABASE iVMS_Prueba
FROM DISK = 'C:\BackupsSQL_IVMS\iVMS_Asistencia_AAAAMMDD.bak'
WITH MOVE 'iVMS_Asistencia'     TO 'C:\BackupsSQL_IVMS\iVMS_Prueba.mdf',
     MOVE 'iVMS_Asistencia_log' TO 'C:\BackupsSQL_IVMS\iVMS_Prueba_log.ldf',
     STATS = 10;

-- 4) Revisar el contenido de la copia
SELECT COUNT(*) AS Total, MIN(FechaHora) AS Primero, MAX(FechaHora) AS Ultimo
FROM iVMS_Prueba.dbo.Asistencia;

-- 5) Borrar la base de prueba (OJO: el nombre debe ser iVMS_Prueba)
-- DROP DATABASE iVMS_Prueba;
