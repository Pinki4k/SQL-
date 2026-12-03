-- 01_crear_base_y_tabla.sql
-- Crea la base de datos y la tabla que recibirá las marcaciones de iVMS-4200.

CREATE DATABASE iVMS_Asistencia;
GO

USE iVMS_Asistencia;
GO

-- Las fechas se guardan como texto a propósito: iVMS-4200 las envía como
-- cadenas (yyyy-MM-ddThh:mm:ss, yyyy-MM-dd, hh:mm:ss) y así se evitan fallos
-- por formato. Se pueden convertir después en las consultas.
CREATE TABLE dbo.Asistencia (
    RegistroId  INT IDENTITY PRIMARY KEY,
    EmpleadoID  VARCHAR(50),
    FechaHora   VARCHAR(30),
    Fecha       VARCHAR(20),
    Hora        VARCHAR(20),
    Direccion   VARCHAR(20),
    Dispositivo VARCHAR(100),
    NroSerie    VARCHAR(100),
    Persona     NVARCHAR(100),
    Tarjeta     VARCHAR(50)
);
GO
