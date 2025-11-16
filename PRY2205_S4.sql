-- =============================================================================== --
					CASOS
-- =============================================================================== --

-- Caso 1: Listado de Trabajadores
SELECT 
    UPPER(t.nombre) || ' ' || UPPER(t.appaterno) || ' ' || UPPER(t.apmaterno) AS "Nombre Completo Trabajador",
    TO_CHAR(t.numrut,'999G999G999') || '-' || t.dvrut AS "RUT Trabajador",
    UPPER(tp.desc_categoria) AS "Tipo Trabajador",
    UPPER(c.nombre_ciudad) AS "Ciudad Trabajador",
    NVL(TO_CHAR(t.sueldo_base, 'L999G999G990'), 'Sin registro') AS "Sueldo Base"
FROM trabajador t
INNER JOIN comuna_ciudad c ON t.id_ciudad = c.id_ciudad
INNER JOIN tipo_trabajador tp ON t.id_categoria_t = tp.id_categoria
WHERE t.sueldo_base BETWEEN 650000 AND 3000000
ORDER BY c.nombre_ciudad DESC, t.sueldo_base ASC;

-- Caso 2: Listado Cajeros
SELECT 
    TO_CHAR(t.numrut,'999G999G999') || '-' || t.dvrut AS "RUT Trabajador",
    INITCAP(t.nombre) || ' ' || UPPER(t.appaterno) AS "Nombre Trabajador",
    COUNT(tc.nro_ticket) AS "Total Tickets",
    TO_CHAR(ROUND(SUM(tc.monto_ticket), 0), 'L999G999G999') AS "Total Vendido",
    TO_CHAR(ROUND(SUM(NVL(cm.valor_comision, 0)), 0),'L999G999G999') AS "Comisión Total",
    UPPER(tp.desc_categoria) AS "Tipo Trabajador",
    UPPER(c.nombre_ciudad) AS "Ciudad Trabajador"
FROM trabajador t
INNER JOIN tipo_trabajador tp ON t.id_categoria_t = tp.id_categoria
INNER JOIN comuna_ciudad c ON t.id_ciudad = c.id_ciudad
INNER JOIN tickets_concierto tc ON t.numrut = tc.numrut_t
INNER JOIN comisiones_ticket cm ON tc.nro_ticket = cm.nro_ticket
WHERE UPPER(tp.desc_categoria) = 'CAJERO'
GROUP BY t.numrut, t.dvrut, t.nombre, t.appaterno, c.nombre_ciudad, tp.desc_categoria
HAVING SUM(tc.monto_ticket) > 50000
ORDER BY "Total Vendido" DESC;


-- Caso 3: Listado de Bonificaciones
SELECT 
    TO_CHAR(t.numrut,'999G999G999') AS "RUT trabajador",
    INITCAP(t.nombre) || ' ' || INITCAP(t.appaterno) AS "Trabajador Nombre",
    TO_CHAR(t.fecing, 'YYYY') AS "Año Ingreso",
    ROUND(MONTHS_BETWEEN(SYSDATE, t.fecing)/12, 0) AS "Años Antigüedad",
    NVL(COUNT(af.numrut_carga), 0) AS "Num. Cargas Familiares",
    INITCAP(i.nombre_isapre) AS "Nombre Isapre",
    TO_CHAR(t.sueldo_base, 'L999G999G999') AS "Sueldo Base",
    TO_CHAR(
        CASE 
            WHEN i.nombre_isapre = 'FONASA' THEN ROUND(t.sueldo_base * 0.01, 0)
            ELSE 0
        END, 
        'L999G999G999'
    ) AS "Bono Fonasa",
    TO_CHAR(
        CASE 
            WHEN ROUND(MONTHS_BETWEEN(SYSDATE, t.fecing)/12, 0) <= 10 THEN ROUND(t.sueldo_base * 0.10, 0)
            ELSE ROUND(t.sueldo_base * 0.15, 0)
        END,
        'L999G999G999'
    ) AS "Bono Antigüedad",
    INITCAP(a.nombre_afp) AS "Nombre AFP",
    UPPER(ecv.desc_estcivil) AS "Estado Civil"
FROM trabajador t
INNER JOIN isapre i ON t.cod_isapre = i.cod_isapre
INNER JOIN afp a ON t.cod_afp = a.cod_afp
LEFT JOIN asignacion_familiar af ON t.numrut = af.numrut_t
INNER JOIN est_civil ec ON t.numrut = ec.numrut_t
INNER JOIN estado_civil ecv ON ec.id_estcivil_est = ecv.id_estcivil
WHERE ec.fecter_estcivil IS NULL OR ec.fecter_estcivil > SYSDATE
GROUP BY 
    t.numrut, t.nombre, t.appaterno, t.fecing, 
    i.nombre_isapre, t.sueldo_base, 
    a.nombre_afp, ecv.desc_estcivil
ORDER BY t.numrut ASC;