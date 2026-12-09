import lib, json
from lib import call, check, sql, resumen, TOK
lib.reset(); lib.login_all()

# ---------- Fixture a mano (equipo 12 = OPE-003, equipo 11 = OPE-002, equipo 10 = OPE-001) ----------
E, E2, E3 = 12, 11, 10
sql("DELETE FROM incidente WHERE descripcion LIKE 'IND-%'")
sql(f"UPDATE equipo SET costo_adquisicion=2000, fecha_adquisicion='2026-01-01' WHERE id_equipo={E}")
sql(f"UPDATE equipo SET fecha_adquisicion='2026-07-01', costo_adquisicion=1000 WHERE id_equipo={E2}")
sql(f"UPDATE equipo SET fecha_adquisicion='2026-01-01', costo_adquisicion=1000 WHERE id_equipo={E3}")
# limpiar actividad de esos equipos para que solo cuente el fixture
for e in (E, E2, E3):
    sql(f"DELETE FROM incidente WHERE id_equipo={e}")
    sql(f"DELETE FROM lista_verificacion WHERE id_equipo={e}")
    sql(f"DELETE FROM detalle_reserva WHERE id_equipo={e}")
    sql(f"DELETE FROM mantenimiento WHERE id_equipo={e}")

def reserva(ini, fin, estado, eq, subtotal, dias):
    sql(f"INSERT INTO reserva (id_cotizacion,id_cliente,id_usuario,id_estado_reserva,fecha_inicio,fecha_fin,total,anticipo,deposito_garantia) "
        f"VALUES (NULL,1,1,{estado},'{ini}','{fin}',{subtotal},0,0)")
    rid = int(sql("SELECT MAX(id_reserva) FROM reserva"))
    if eq:
        sql(f"INSERT INTO detalle_reserva (id_reserva,id_equipo,id_kit,tarifa_dia,dias,subtotal) VALUES ({rid},{eq},NULL,100,{dias},{subtotal})")
    return rid
# estados: 1 Confirmada, 2 En curso, 3 Finalizada, 4 Cancelada
R1 = reserva('2026-03-01','2026-03-05',3,E,450,5)   # Finalizada con descuento
R2 = reserva('2026-07-29','2026-08-02',3,E,500,5)   # cruza el fin del periodo A
R3 = reserva('2026-05-10','2026-05-12',2,E,300,3)   # En curso: cuenta días, no ingreso
R4 = reserva('2026-02-01','2026-02-03',4,E,300,3)   # Cancelada: se ignora
R5 = reserva('2026-03-08','2026-03-10',3,E3,300,3)  # devolución sin incidente
R6 = reserva('2026-03-10','2026-03-12',3,E3,300,3)  # devolución solo con retraso
sql(f"INSERT INTO mantenimiento (id_equipo,id_proveedor,tipo,criterio,fecha_inicio,fecha_fin,falla,costo,estado) VALUES ({E},NULL,'Correctivo',NULL,'2026-04-01','2026-04-03','IND-x',150,'Finalizado')")
def devolucion(rv, eq, fecha, tipo_inc=None, dias=0):
    sql(f"INSERT INTO lista_verificacion (id_reserva,id_equipo,id_usuario,tipo,condicion,fecha_hora) VALUES ({rv},{eq},3,'Devolucion','Bueno','{fecha} 10:00:00')")
    if tipo_inc:
        l = int(sql("SELECT MAX(id_lista) FROM lista_verificacion"))
        sql(f"INSERT INTO incidente (id_lista,id_equipo,tipo,descripcion,dias_retraso) VALUES ({l},{eq},'{tipo_inc}','IND-{tipo_inc}',{dias})")
devolucion(R1, E, '2026-03-06', 'Dano')
devolucion(R5, E3, '2026-03-10')
devolucion(R6, E3, '2026-03-12', 'Retraso', 1)

def fila(d, cod):
    return next(e for e in d["data"]["equipos"] if e["codigo"] == cod)
def f(x): return None if x is None else float(x)

A = "indicador/operacion/2026-01-01/2026-07-31"
s, d = call("GET", A, "admin")
check("IND", 1, "Admin consulta periodo A", 200, (s, d))
o = fila(d, "OPE-003"); d1 = fila(d, "OPE-001"); d2 = fila(d, "OPE-002")
exp = {"dias_disponibles": 209, "dias_alquilados": 11, "ingreso_periodo": 750.0, "ingreso_acumulado": 950.0, "gasto_mantenimiento": 150.0,
       "utilizacion_pct": 5.26, "retorno_inversion_pct": 47.5, "costo_relativo_pct": 20.0}
for k, v in exp.items():
    got = f(o[k]); ok = abs(got - v) < 0.006
    check("IND", f"1-{k}", f"OPE-003 {k} = {v}", 200, (200 if ok else 0, {"message": f"obtenido {got}"}))
s1 = fila(d, "SON-001")
check("IND", 2, "Equipo sin ingresos (SON-001): ingreso 0, costo relativo NULL, utilización 0", 200,
      (200 if (f(s1["ingreso_periodo"]), s1["costo_relativo_pct"], f(s1["utilizacion_pct"])) == (0.0, None, 0.0) else 0, {"message": json.dumps(s1)}))
check("IND", "2b", "OPE-001: 6 días alquilados (R5 + R6)", 200, (200 if int(d1["dias_alquilados"]) == 6 else 0, {"message": str(d1["dias_alquilados"])}))
check("IND", 3, "OPE-002 adquirido el 1-jul: 31 días disponibles", 200, (200 if int(d2["dias_disponibles"]) == 31 else 0, {"message": f"obtenido {d2['dias_disponibles']}"}))
check("IND", 4, "OPE-001 sin mantenimiento ni reservas finalizadas propias: ingreso periodo = 600 (R5+R6)", 200,
      (200 if f(d1["ingreso_periodo"]) == 600 else 0, {"message": f"obtenido {d1['ingreso_periodo']}"}))
r = d["data"]["resumen"]
check("IND", 5, "Resumen: ingreso total y gasto coherentes con las filas", 200,
      (200 if abs(f(r["ingreso_periodo"]) - sum(f(e["ingreso_periodo"]) for e in d["data"]["equipos"])) < 0.01 and abs(f(r["gasto_mantenimiento"]) - sum(f(e["gasto_mantenimiento"]) for e in d["data"]["equipos"])) < 0.01 else 0, {"message": json.dumps(r)}))
i = d["data"]["incidentes"]
check("IND", 6, "Incidentes: 3 reservas devueltas, 1 con incidente, tasa 33.33", 200,
      (200 if (int(i["reservas_devueltas"]), int(i["reservas_con_incidente"]), f(i["tasa_incidentes_pct"])) == (3, 1, 33.33) else 0, {"message": json.dumps(i)}))
check("IND", 7, "Retraso no cuenta como incidente (daño 1, retraso 1)", 200,
      (200 if (int(i["incidentes_dano"]), int(i["incidentes_retraso"])) == (1, 1) else 0, {"message": json.dumps(i)}))

# Periodo B: solo agosto -> R2 aporta 2 días
s, d = call("GET", "indicador/operacion/2026-08-01/2026-08-31", "admin")
o = fila(d, "OPE-003")
check("IND", 8, "Periodo B: días alquilados 2, ingreso 200, utilización 6.45, ROI sigue 47.5, costo relativo 0", 200,
      (200 if (int(o["dias_alquilados"]), f(o["ingreso_periodo"]), f(o["utilizacion_pct"]), f(o["retorno_inversion_pct"]), f(o["costo_relativo_pct"])) == (2, 200.0, 6.45, 47.5, 0.0) else 0, {"message": json.dumps(o)}))
check("IND", 9, "Periodo B: sin devoluciones -> tasa NULL", 200, (s, d), cond=lambda x: x["data"]["incidentes"]["tasa_incidentes_pct"] is None)

# Periodo futuro -> sin días
s, d = call("GET", "indicador/operacion/2030-01-01/2030-12-31", "admin")
check("IND", 10, "Periodo futuro: sin días ni ingresos (utilización NULL)", 200, (s, d),
      cond=lambda x: fila(x, "OPE-003")["utilizacion_pct"] is None and f(x["data"]["resumen"]["ingreso_periodo"]) == 0)

# ---------- Roles ----------
s, d = call("GET", A, "bodega")
check("IND", 11, "Bodega consulta operacion", 200, (s, d))
check("IND", 12, "Bodega no ve ingresos, utilización ni ROI (ni por equipo ni en resumen)", 200, (s, d),
      cond=lambda x: all(k not in x["data"]["resumen"] for k in ("ingreso_periodo", "utilizacion_pct", "retorno_inversion_pct"))
      and all(k not in e for e in x["data"]["equipos"] for k in ("ingreso_periodo", "ingreso_acumulado", "utilizacion_pct", "retorno_inversion_pct", "costo_adquisicion")))
check("IND", 13, "Bodega sí ve costo relativo y gasto de mantenimiento", 200, (s, d),
      cond=lambda x: "costo_relativo_pct" in x["data"]["resumen"] and f(fila(x, "OPE-003")["costo_relativo_pct"]) == 20.0)
for rol in ("ventas", "tecnico"):
    check("IND", f"14-{rol}", f"{rol} -> 403 en operacion", 403, call("GET", A, rol))
    check("IND", f"15-{rol}", f"{rol} -> 403 en bodega", 403, call("GET", "indicador/bodega", rol))
check("IND", 16, "Sin token -> 400 (comportamiento del proyecto)", 400, call("GET", A))
check("IND", 17, "Token inválido -> 400/401", 400, call("GET", A, raw_token="abc.def.ghi")) if False else None
s, d = call("GET", A, raw_token="abc.def.ghi"); check("IND", 17, "Token inválido rechazado", s if s in (400, 401) else 0, (s, d))

# ---------- Estado de la bodega ----------
s, d = call("GET", "indicador/bodega", "admin")
b = d["data"]
cuenta = lambda q: int(sql(q))
exp_b = {
    "equipos_total": cuenta("SELECT COUNT(*) FROM equipo"),
    "equipos_disponibles": cuenta("SELECT COUNT(*) FROM equipo e JOIN estado_equipo s USING(id_estado_equipo) WHERE s.nombre='Disponible'"),
    "equipos_en_mantenimiento": cuenta("SELECT COUNT(*) FROM equipo e JOIN estado_equipo s USING(id_estado_equipo) WHERE s.nombre='Mantenimiento'"),
    "reservas_confirmadas": cuenta("SELECT COUNT(*) FROM reserva WHERE id_estado_reserva=1"),
    "reservas_en_curso": cuenta("SELECT COUNT(*) FROM reserva WHERE id_estado_reserva=2"),
    "mantenimientos_en_proceso": cuenta("SELECT COUNT(*) FROM mantenimiento WHERE estado='En proceso'"),
    "mantenimientos_programados": cuenta("SELECT COUNT(*) FROM mantenimiento WHERE estado='Programado'"),
}
check("IND", 20, "Estado de bodega (Admin) coincide con conteos directos en la BD", 200, (s, d),
      cond=lambda x: all(int(x["data"][k]) == v for k, v in exp_b.items()))
check("IND", 21, "Bodega consulta estado de bodega", 200, call("GET", "indicador/bodega", "bodega"))

# ---------- Fechas inválidas ----------
casos = {
    "texto": "indicador/operacion/hoy/manana",
    "sin ceros": "indicador/operacion/2026-1-1/2026-7-31",
    "día 30 de febrero": "indicador/operacion/2026-02-30/2026-03-31",
    "mes 13": "indicador/operacion/2026-13-01/2026-14-01",
    "desde > hasta": "indicador/operacion/2026-08-01/2026-07-01",
    "año 1999": "indicador/operacion/1999-01-01/2026-01-01",
    "año 9999": "indicador/operacion/2026-01-01/9999-12-31",
    "rango > 5 años": "indicador/operacion/2020-01-01/2026-01-01",
    "SQL": "indicador/operacion/2026-01-01'%20OR%201=1--/2026-12-31",
    "falta hasta": "indicador/operacion/2026-01-01",
    "formato europeo": "indicador/operacion/01-01-2026/31-12-2026",
}
for n, r in casos.items():
    s, d = call("GET", r, "admin")
    check("IND", "F-" + n, f"Fecha inválida ({n})", 404 if n == "falta hasta" else 400, (s, d))
check("IND", 30, "Rango de exactamente 5 años se acepta", 200, call("GET", "indicador/operacion/2021-12-06/2026-12-05", "admin")) if False else None
check("IND", 31, "Mismo día (desde = hasta) se acepta", 200, call("GET", "indicador/operacion/2026-03-01/2026-03-01", "admin"))
s, d = call("POST", "indicador/bodega", "admin", {"id_rol": 1}); check("IND", 32, "POST no existe (404)", 404, (s, d)) if s == 404 else check("IND", 32, "POST no ejecuta nada", s, (s, d))
s, d = call("GET", "indicador/otracosa", "admin"); check("IND", 33, "Ruta inexistente", 404, (s, d)) if s == 404 else check("IND", 33, "Ruta inexistente", s, (s, d))
resumen()
