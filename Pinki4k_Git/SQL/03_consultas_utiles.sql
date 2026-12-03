-- 03_consultas_utiles.sql

-- Últimas marcaciones registradas
SELECT TOP 50 * FROM iVMS_Asistencia.dbo.Asistencia
ORDER BY FechaHora DESC;

-- Un día en particular
SELECT * FROM iVMS_Asistencia.dbo.Asistencia
WHERE Fecha = '2026-12-02'
ORDER BY Hora;

-- Un rango de fechas (el límite final es el día SIGUIENTE al último deseado)
SELECT * FROM iVMS_Asistencia.dbo.Asistencia
WHERE Fecha >= '2026-11-30' AND Fecha < '2026-12-04'
ORDER BY Fecha, Hora;

-- Marcaciones de un empleado
SELECT * FROM iVMS_Asistencia.dbo.Asistencia
WHERE EmpleadoID = '0000000'
ORDER BY Fecha, Hora;

-- Cuántas marcaciones hay por día (sirve para detectar huecos)
SELECT Fecha, COUNT(*) AS Total, MIN(Hora) AS Primera, MAX(Hora) AS Ultima
FROM iVMS_Asistencia.dbo.Asistencia
GROUP BY Fecha
ORDER BY Fecha;

-- Primera y última marcación de cada persona por día
SELECT Fecha, EmpleadoID,
       MIN(Hora) AS PrimeraMarcacion,
       MAX(Hora) AS UltimaMarcacion,
       COUNT(*)  AS Marcaciones
FROM iVMS_Asistencia.dbo.Asistencia
GROUP BY Fecha, EmpleadoID
ORDER BY Fecha, EmpleadoID;

-- Último registro recibido y total
SELECT MAX(FechaHora) AS UltimoRegistro, COUNT(*) AS Total
FROM iVMS_Asistencia.dbo.Asistencia;

-- Ver si iVMS-4200 mantiene una conexión abierta (program_name vacío, login sa)
SELECT session_id, login_name, host_name, program_name, status,
       last_request_start_time
FROM sys.dm_exec_sessions
WHERE is_user_process = 1;
