-- 02_configurar_sa.sql
-- Ejecutar conectado con Autenticación de Windows.
-- Requisito previo: modo de autenticación mixto activado
-- (Propiedades del servidor -> Seguridad) y servicio reiniciado.

-- Comprobar que la autenticación mixta quedó activa (debe devolver 0):
SELECT SERVERPROPERTY('IsIntegratedSecurityOnly') AS SoloWindows;

-- Habilitar sa y fijar una contraseña.
-- CAMBIAR <CONTRASENA_SEGURA> por una contraseña real y fuerte.
ALTER LOGIN sa ENABLE;
ALTER LOGIN sa WITH PASSWORD = '<CONTRASENA_SEGURA>';
