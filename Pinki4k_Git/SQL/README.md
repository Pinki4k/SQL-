# iVMS-4200 → SQL Server: registro de asistencia

Guía de lo que implementé para que las marcaciones de relojes faciales **Hikvision**, gestionadas desde **iVMS-4200**, se guarden automáticamente en una base de datos **SQL Server Express**, con consultas y backup diario programado.

> Proyecto hecho en un entorno real de soporte TI. Los datos, nombres y credenciales de este repositorio son ejemplos: **no subas backups ni datos reales** (ver [Seguridad](#seguridad)).

---

## 1. Qué hace

- Los relojes faciales registran marcaciones (entrada de personal).
- **iVMS-4200** (módulo *Time & Attendance*) las recibe y, con la función **Third-Party Database**, las escribe en SQL Server.
- En SQL Server quedan consultables por fecha, persona, dispositivo, etc.
- Un **backup diario** se genera con el Programador de tareas de Windows.

## 2. Arquitectura

```mermaid
flowchart LR
    A["Relojes faciales Hikvision<br/>(DS-K1T342 / DS-K1T344)"] --> B["iVMS-4200<br/>Time & Attendance"]
    B -->|"Third-Party Database<br/>TCP 1433"| C[("SQL Server Express<br/>localhost\SQLEXPRESS<br/>iVMS_Asistencia.dbo.Asistencia")]
    C --> D["SSMS<br/>consultas y reportes"]
    C --> E["Backup diario .bak<br/>(Programador de tareas)"]
```

**Idea clave:** iVMS-4200 **no** se conecta a SQL Server para guardar su propia información. Esta integración solo envía los **registros de asistencia** a una base de terceros. Por eso el flujo depende de que iVMS-4200 esté abierto y de que SQL Server esté corriendo en la misma PC.

## 3. Requisitos

| Componente | Detalle |
|---|---|
| iVMS-4200 | Versión con módulo *Time & Attendance* (AC) |
| SQL Server | Express (en mi equipo, SSMS mostró versión 17.0.1000) |
| SSMS | SQL Server Management Studio |
| Relojes | Hikvision, agregados y en línea en iVMS-4200 |
| Sistema | Windows, con permisos de administrador |

## 4. Implementación paso a paso

### 4.1 Preparar SQL Server

1. **Conectar en SSMS** con *Autenticación de Windows*. Si la instancia tiene nombre (Express), el servidor es `localhost\SQLEXPRESS`, no `localhost`.
2. **Activar autenticación mixta:** clic derecho en el servidor → *Propiedades* → *Seguridad* → **Modo de autenticación de SQL Server y Windows**.
3. **Habilitar `sa`** y fijar contraseña ([`sql/02_configurar_sa.sql`](sql/02_configurar_sa.sql)).
4. **Habilitar protocolos** en *SQL Server Configuration Manager* → *Configuración de red* → *Protocolos de SQLEXPRESS*: **TCP/IP** y **Named Pipes**.
5. **Fijar el puerto 1433:** en TCP/IP → pestaña *Direcciones IP* → sección **IPAll**: *TCP Dynamic Ports* **vacío** y *TCP Port* = `1433`. (Ponerlo en una IP individual, p. ej. IP11, no tiene efecto.)
6. **Reiniciar el servicio** *SQL Server (SQLEXPRESS)* (no *SQL Server Browser*).
7. **Verificar** que quedó activa la autenticación mixta:

   ```sql
   SELECT SERVERPROPERTY('IsIntegratedSecurityOnly') AS SoloWindows;  -- debe dar 0
   ```

8. **Probar el login `sa`** desde SSMS (Autenticación de SQL Server, marcando *Certificado de servidor de confianza* si da error de certificado).

### 4.2 Crear base de datos y tabla

Ejecutar [`sql/01_crear_base_y_tabla.sql`](sql/01_crear_base_y_tabla.sql). La tabla debe existir **antes** de configurar iVMS-4200.

### 4.3 Configurar iVMS-4200

Ruta: **Time & Attendance → Attendance Settings → Third-Party Database**.

| Campo | Valor |
|---|---|
| Database Type | SQLServer |
| Server IP Address | `127.0.0.1` (si iVMS-4200 y SQL Server están en la misma PC) |
| Port | `1433` |
| Database Name | `iVMS_Asistencia` |
| User Name | `sa` |
| User Password | `<CONTRASEÑA>` |
| Table Name | `Asistencia` |

**Mapeo de columnas:**

| Campo de iVMS-4200 | Columna en SQL Server |
|---|---|
| ID | `EmpleadoID` |
| Authentication Date and Time | `FechaHora` |
| Authentication Date | `Fecha` |
| Authentication Time | `Hora` |
| Direction (Enter / Exit) | `Direccion` (valores `Entrada` / `Salida`) |
| Device Name | `Dispositivo` |
| Device Serial No. | `NroSerie` |
| Person Name | `Persona` |
| Card No. | `Tarjeta` |

Pulsar **Save** y activar el interruptor **Apply to Database**.

### 4.4 Verificar

Hacer una marcación en un reloj y consultar:

```sql
SELECT TOP 10 * FROM iVMS_Asistencia.dbo.Asistencia ORDER BY FechaHora DESC;
```

Consultas útiles para reportes y detección de huecos en [`sql/03_consultas_utiles.sql`](sql/03_consultas_utiles.sql).

## 5. Backup automático

Archivos: [`sql/04_backup.sql`](sql/04_backup.sql) y [`scripts/backup_ivms.bat`](scripts/backup_ivms.bat).

1. Crear la carpeta `C:\BackupsSQL_IVMS` y guardar allí `backup_ivms.sql` (copia de `04_backup.sql`) y `backup_ivms.bat`.
2. El `.bat` usa `sqlcmd -E` (cuenta de Windows), así **no hay contraseñas en el archivo**.
3. **Programador de tareas** → *Crear tarea*:
   - *Desencadenador:* diario (yo uso 08:30, la hora a la que enciendo el equipo).
   - *Acción:* iniciar `C:\BackupsSQL_IVMS\backup_ivms.bat`, *Iniciar en* `C:\BackupsSQL_IVMS`.
   - *Configuración:* marcar **Ejecutar la tarea lo antes posible si se omitió un inicio programado**.
4. Probar con clic derecho → *Ejecutar* y comprobar que aparece `iVMS_Asistencia_AAAAMMDD.bak`.

**Cómo saber qué contiene un `.bak`:** no se abre como un Excel; se verifica y se restaura en una base de prueba. Ver [`sql/05_verificar_backup.sql`](sql/05_verificar_backup.sql).

## 6. Problemas encontrados y cómo se resolvieron

| Síntoma | Causa | Solución |
|---|---|---|
| Error 40 / error 2 al conectar con `localhost` ("no se puede encontrar el archivo especificado") | La instancia es Express y tiene nombre | Usar `localhost\SQLEXPRESS` |
| Error 18456 *Login failed for user 'sa'* | La autenticación mixta no se había aplicado (`IsIntegratedSecurityOnly = 1`) | Reactivar el modo mixto y **reiniciar el servicio** `SQL Server (SQLEXPRESS)`; verificar que dé `0` |
| `Incorrect syntax near 'S'` en SSMS | Se pegó en SSMS una línea de `sqlcmd` (`-Q "..."`) pensada para un `.bat` | Pegar en SSMS solo la instrucción SQL |
| `WITH COMPRESSION is not supported on Express Edition` | La edición Express no soporta compresión de backup | Quitar `COMPRESSION` del comando |
| `There is already an object named 'Asistencia'` | Se ejecutó `CREATE TABLE` dos veces | Es inofensivo: la tabla ya existía |
| iVMS-4200 conecta pero no hay filas | Faltaba generar marcaciones nuevas / revisar el envío | Hacer marcaciones y consultar con `ORDER BY FechaHora DESC`; reiniciar *Apply to Database* (apagar, Save, encender, Save) |
| Reportes de iVMS-4200 con *No data for generating the report* | No hay personas dadas de alta en la organización de iVMS-4200 (*Number of People: 0*) | No indica falta de marcaciones; consultar directamente la tabla en SQL Server |
| Un día sin datos en la tabla | La PC estaba apagada / iVMS-4200 cerrado | Ver [Limitaciones](#limitaciones) |
| Backup programado no se generaba | Archivo `.sql` con el nombre mal escrito respecto al que usa el `.bat` | Verificar que los nombres coincidan exactamente |

## 7. Limitaciones

- **Solo se guarda lo que iVMS-4200 escribe desde que se activa** *Apply to Database*. No copia el historial anterior; para meses previos hay que exportarlos desde iVMS-4200 e importarlos a la tabla.
- Si la PC está apagada o iVMS-4200 cerrado, **no hay escritura** y pueden quedar huecos. En mis pruebas, algunos días se recuperaron parcialmente y otro no. Detectarlo con el conteo por día de [`03_consultas_utiles.sql`](sql/03_consultas_utiles.sql).
- Para uso continuo conviene que corra en un **equipo que no se apague**.
- Las fechas se guardan como texto; para cálculos conviene convertirlas.
- Las columnas `Persona` y `Tarjeta` quedan vacías si el dispositivo no las envía; para nombres hay que cruzar `EmpleadoID` con otra fuente.

## 8. Seguridad

- No uses `sa` con una contraseña de prueba en producción: crea un **login dedicado** con permisos solo sobre `iVMS_Asistencia` y cambia la contraseña en iVMS-4200.
- No expongas el puerto 1433 fuera de la PC si no es necesario (iVMS-4200 usa `127.0.0.1`).
- El `.gitignore` excluye `*.bak`, `*.mdf` y `*.ldf`: **nunca subas backups ni datos reales de personas** a un repositorio.
- Copia los backups a **otro lugar** (disco externo, otro equipo, nube): un backup en la misma PC no protege contra una falla del disco.

## 9. Estructura del repositorio

```
.
├── README.md
├── .gitignore
├── sql/
│   ├── 01_crear_base_y_tabla.sql
│   ├── 02_configurar_sa.sql
│   ├── 03_consultas_utiles.sql
│   ├── 04_backup.sql
│   └── 05_verificar_backup.sql
└── scripts/
    └── backup_ivms.bat
```

## 10. Qué aprendí

- Diferenciar instancia por defecto e instancia con nombre en SQL Server y cómo fijar el puerto TCP.
- Configurar autenticación mixta y el login `sa`, y cómo diagnosticar un error 18456.
- Integrar iVMS-4200 con una base de datos de terceros y mapear campos a una tabla propia.
- Automatizar backups con `sqlcmd` y el Programador de tareas, y validar un `.bak` restaurándolo.
- Detectar huecos de datos y entender de dónde sale cada registro en el flujo relojes → iVMS-4200 → SQL Server.
