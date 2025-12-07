## Prompt mejorado para el agente — Migración DB inicial

Objetivo
- Convertir un ERD en un esquema de base de datos PostgreSQL, actualizar `schema.prisma` y generar una migración SQL reproducible en `backend/prisma/migrations/`.

Requisitos
- Usa la información del ERD provisto y el esquema Prisma existente.
- Añade índices y restricciones razonables (FK, unique, índices de búsqueda).
- Normaliza donde tenga sentido (entidades separadas para Company, Employee, Position, Flow, Step, Type, Candidate, Application, Interview).
- Genera un archivo SQL que pueda aplicarse directamente a una base de datos PostgreSQL para crear la nueva estructura.
- Añade un fichero `prompts-iniciales.md` explicando los prompts y pasos realizados.

Instrucciones para el agente (pasos concretos)
1. Leer `backend/prisma/schema.prisma` actual para detectar tablas existentes.
2. Convertir el ERD en modelos Prisma (seguir convenciones de nombres, tipos y relaciones).
3. Añadir enums para estados y tipos cuando aplique (p.ej. `PositionStatus`, `ApplicationStatus`, `InterviewResult`).
4. Añadir índices y restricciones `@@index`, `@@unique` en `schema.prisma` cuando aporten valor para consultas.
5. Crear una migración SQL en `backend/prisma/migrations/` con sentencias `CREATE TABLE`, `CREATE INDEX` y `ALTER TABLE` si procede.
6. Verificar que las FK referencian correctamente tablas existentes (p.ej. `candidate`) y documentar supuestos si no existen.
7. Proponer comandos de comprobación (p.ej. conectar con `psql` o PGAdmin, `SELECT` de prueba) y describir cómo validar la migración.

Formato de entrega
- Cambios en `backend/prisma/schema.prisma`.
- Archivo SQL de migración en `backend/prisma/migrations/`.
- `prompts/prompts-iniciales.md` con el prompt usado y notas de ejecución.

Notas y buenas prácticas
- No modificar el resto de la aplicación salvo lo estrictamente necesario para los modelos.
- Preferir tipos `Decimal`/`NUMERIC` para salarios y `Text` para campos largos.
- Usar `createdAt` / `updatedAt` para trazabilidad de registros.
- Añadir índices sobre columnas usadas frecuentemente en filtros (`company_id`, `status`, `email`).

Si necesitas ejecutar migraciones reales, pide las credenciales o instrucciones de conexión; si no están disponibles, genera la SQL y documenta los pasos para aplicarla con `psql` o PGAdmin.

Ejemplo de uso del prompt (en una sola petición):
"Lee el ERD adjunto y el `schema.prisma` del proyecto; actualiza `schema.prisma` con los modelos faltantes, añade índices y enums razonables; crea un archivo SQL de migración en `backend/prisma/migrations/2025xxxx_migration.sql` que cree las tablas y restricciones; y añade un `prompts/prompts-iniciales.md` con el prompt y notas de validación."
