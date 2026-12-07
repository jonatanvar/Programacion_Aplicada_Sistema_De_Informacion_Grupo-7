// js/modulos/dashboard.js — CU-21 (Integrado con Backend Real)
import { api } from '../api.js';
import { crear, formatearMoneda, toast } from '../ui.js';

export async function montar(contenedor, sesion) {
    // 1. Cargar Chart.js dinámicamente
    if (!window.Chart) {
        await new Promise((resolve, reject) => {
            const script = document.createElement('script');
            script.src = './lib/chart.js';
            script.onload = resolve;
            script.onerror = () => reject(new Error('No se pudo cargar Chart.js'));
            document.head.appendChild(script);
        });
    }

    // Variables globales para los gráficos (para destruirlos al actualizar)
    let chartCategorias = null;
    let chartTemporada = null;

    // 2. Estructura base de la pantalla
    const hoy = new Date();
    const primerDiaMes = new Date(hoy.getFullYear(), hoy.getMonth(), 1).toISOString().split('T')[0];
    const ultimoDiaMes = new Date(hoy.getFullYear(), hoy.getMonth() + 1, 0).toISOString().split('T')[0];

    contenedor.replaceChildren(
        crear('div', { class: 'd-flex justify-content-between align-items-center mb-4' }, [
            crear('div', {}, [
                crear('h1', { class: 'h3 fw-semibold mb-1' }, 'Dashboard'),
                crear('p', { class: 'text-secondary mb-0' }, 'Tu operación en perspectiva. Todo listo para el próximo evento.')
            ]),
            crear('div', { class: 'd-flex gap-2 align-items-center' }, [
                crear('label', { class: 'fw-medium small mb-0' }, 'Periodo:'),
                crear('input', { type: 'date', id: 'dash-desde', class: 'form-control', value: primerDiaMes, style: 'width: 150px;' }),
                crear('span', {}, 'al'),
                crear('input', { type: 'date', id: 'dash-hasta', class: 'form-control', value: ultimoDiaMes, style: 'width: 150px;' }),
                crear('button', { class: 'btn btn-primary', id: 'btn-actualizar' }, 'Actualizar')
            ])
        ]),
        crear('div', { id: 'dashboard-grid' })
    );

    const grid = document.getElementById('dashboard-grid');

    // 3. Función para cargar y renderizar los datos
    async function cargarDashboard() {
        const desde = document.getElementById('dash-desde').value;
        const hasta = document.getElementById('dash-hasta').value;
        
        if (!desde || !hasta) { toast('Complete ambas fechas', 'warning'); return; }

        grid.innerHTML = '<div class="text-center py-5 text-muted"><div class="spinner-border spinner-border-sm me-2"></div> Cargando indicadores...</div>';

        try {
            // Hacemos las 4 peticiones al backend en paralelo
            const [rInd, rIng, rCal, rBod] = await Promise.all([
                api.get(`dashboard/indicadores/${desde}/${hasta}`),
                api.get(`dashboard/ingresos/${desde}/${hasta}`),
                api.get(`dashboard/calendario/${desde}/${hasta}`),
                api.get('dashboard/bodega')
            ]);

            if (!rInd.ok || !rIng.ok || !rCal.ok || !rBod.ok) {
                grid.innerHTML = `<div class="alert alert-danger m-4">Error al cargar los datos: ${rInd.mensaje || rIng.mensaje || rCal.mensaje || rBod.mensaje}</div>`;
                return;
            }

            grid.replaceChildren();

            // Extraemos los datos reales
            const gen = rInd.data.generales;
            const equipos = rInd.data.equipos;
            const cat = rIng.data.por_categoria;
            const meses = rIng.data.por_mes;
            const calendario = rCal.data;
            const bodega = rBod.data;

            // --- FILA 1: KPIs ---
            const rowKPIs = crear('div', { class: 'row g-3 mb-4' });
            const kpiCard = (titulo, valor, tendencia, clase) => crear('div', { class: 'col-12 col-md-3' }, [
                crear('div', { class: 'card shadow-sm border-0 h-100' }, [
                    crear('div', { class: 'card-body' }, [
                        crear('div', { class: 'd-flex justify-content-between text-secondary small mb-2' }, [
                            crear('span', {}, titulo), crear('i', { class: 'bi bi-info-circle' })
                        ]),
                        crear('div', { class: 'd-flex justify-content-between align-items-end' }, [
                            crear('h3', { class: 'mb-0 fw-bold' }, valor),
                            crear('span', { class: `text-${clase} small fw-semibold` }, tendencia)
                        ])
                    ])
                ])
            ]);
            
            rowKPIs.append(
                kpiCard('Utilización de equipos', `${gen.utilizacion_global_pct}%`, 'Global', 'success'),
                kpiCard('Ingresos del mes', formatearMoneda(gen.ingreso_total), 'Total', 'success'),
                kpiCard('Conversión de cotizaciones', `${gen.conversion_cotizaciones.porcentaje}%`, `${gen.conversion_cotizaciones.convertidas} de ${gen.conversion_cotizaciones.emitidas}`, 'success'),
                kpiCard('Tasa de incidentes', `${gen.tasa_incidentes.porcentaje}%`, `${gen.tasa_incidentes.alquileres_con_incidente} de ${gen.tasa_incidentes.alquileres_totales}`, gen.tasa_incidentes.porcentaje > 0 ? 'danger' : 'success')
            );
            grid.append(rowKPIs);

            // --- FILA 2: Gráficos ---
            const rowGraficos = crear('div', { class: 'row g-3 mb-4' }, [
                crear('div', { class: 'col-12 col-md-6' }, [
                    crear('div', { class: 'card shadow-sm border-0 h-100' }, [
                        crear('div', { class: 'card-body' }, [
                            crear('h6', { class: 'fw-semibold mb-3' }, 'Ingresos por categoría'),
                            crear('canvas', { id: 'chartCategorias', height: '200' })
                        ])
                    ])
                ]),
                crear('div', { class: 'col-12 col-md-6' }, [
                    crear('div', { class: 'card shadow-sm border-0 h-100' }, [
                        crear('div', { class: 'card-body' }, [
                            crear('div', { class: 'd-flex justify-content-between mb-3' }, [
                                crear('h6', { class: 'fw-semibold mb-0' }, 'Ingresos por mes'),
                                crear('div', { class: 'small text-primary' }, [
                                    crear('i', { class: 'bi bi-circle-fill me-1', style: 'font-size: 8px;' }), 'Alta ',
                                    crear('i', { class: 'bi bi-circle-fill ms-2 me-1', style: 'font-size: 8px; color: #0dcaf0;' }), 'Baja'
                                ])
                            ]),
                            crear('canvas', { id: 'chartTemporada', height: '200' })
                        ])
                    ])
                ])
            ]);
            grid.append(rowGraficos);

            // Dibujar Gráficos
            if (chartCategorias) chartCategorias.destroy();
            if (chartTemporada) chartTemporada.destroy();

            chartCategorias = new Chart(document.getElementById('chartCategorias'), {
                type: 'bar',
                data: {
                    labels: cat.map(c => c.categoria),
                    datasets: [{ data: cat.map(c => c.ingreso), backgroundColor: '#0d6efd', borderRadius: 4 }]
                },
                options: { plugins: { legend: { display: false } }, scales: { y: { beginAtZero: true, display: false }, x: { grid: { display: false } } } }
            });

            // Separar los meses en Alta y Baja
            const labelsMeses = meses.map(m => m.mes);
            const dataAlta = meses.map(m => m.temporada === 'Alta' ? m.ingreso : null);
            const dataBaja = meses.map(m => m.temporada === 'Baja' ? m.ingreso : null);

            chartTemporada = new Chart(document.getElementById('chartTemporada'), {
                type: 'line',
                data: {
                    labels: labelsMeses,
                    datasets: [
                        { label: 'Alta', data: dataAlta, borderColor: '#0d6efd', tension: 0.3, borderWidth: 2, pointRadius: 2, spanGaps: true },
                        { label: 'Baja', data: dataBaja, borderColor: '#0dcaf0', tension: 0.3, borderWidth: 2, pointRadius: 2, spanGaps: true }
                    ]
                },
                options: { plugins: { legend: { display: false } }, scales: { y: { display: false }, x: { grid: { display: false } } } }
            });

            // --- FILA 3: Calendario y Bodega ---
            const rowCalendario = crear('div', { class: 'row g-3 mb-4' }, [
                // Calendario (simplificado a una lista de eventos para que funcione con los datos reales)
                crear('div', { class: 'col-12 col-md-8' }, [
                    crear('div', { class: 'card shadow-sm border-0 h-100' }, [
                        crear('div', { class: 'card-body' }, [
                            crear('div', { class: 'd-flex justify-content-between mb-3' }, [
                                crear('h6', { class: 'fw-semibold mb-0' }, 'Eventos del periodo'),
                                crear('span', { class: 'small text-muted' }, `${calendario.eventos.length} eventos`)
                            ]),
                            crear('div', { class: 'table-responsive', style: 'max-height: 250px;' }, [
                                crear('table', { class: 'table table-sm align-middle mb-0' }, [
                                    crear('thead', { class: 'text-muted small' }, [
                                        crear('tr', {}, [crear('th', {}, 'Evento'), crear('th', {}, 'Inicio'), crear('th', {}, 'Fin')])
                                    ]),
                                    crear('tbody', {}, calendario.eventos.map(ev => crear('tr', {}, [
                                        crear('td', {}, ev.nombre || `Evento #${ev.id_evento}`),
                                        crear('td', {}, ev.fecha_inicio),
                                        crear('td', {}, ev.fecha_fin)
                                    ])))
                                ])
                            ])
                        ])
                    ])
                ]),
                // Estado Bodega
                crear('div', { class: 'col-12 col-md-4' }, [
                    crear('div', { class: 'card shadow-sm border-0 h-100' }, [
                        crear('div', { class: 'card-body' }, [
                            crear('div', { class: 'd-flex justify-content-between mb-3' }, [
                                crear('h6', { class: 'fw-semibold mb-0' }, 'Estado de la bodega'),
                                crear('span', { class: 'small text-muted' }, `${bodega.total_equipos} equipos`)
                            ]),
                            // Barra apilada generada dinámicamente
                            crear('div', { class: 'progress mb-4', style: 'height: 10px;' }, 
                                bodega.estados.map(est => crear('div', { 
                                    class: `progress-bar bg-${est.estado === 'Disponible' ? 'success' : est.estado === 'Alquilado' ? 'primary' : est.estado === 'Mantenimiento' ? 'warning' : 'danger'}`, 
                                    style: `width: ${est.porcentaje}%` 
                                }))
                            ),
                            crear('ul', { class: 'list-unstyled mb-0' }, bodega.estados.map(est => crear('li', { class: 'd-flex justify-content-between mb-2' }, [
                                crear('span', { class: 'text-secondary' }, [
                                    crear('i', { class: `bi bi-circle-fill text-${est.estado === 'Disponible' ? 'success' : est.estado === 'Alquilado' ? 'primary' : est.estado === 'Mantenimiento' ? 'warning' : 'danger'} me-2`, style: 'font-size:10px;' }), 
                                    est.estado
                                ]), 
                                crear('strong', {}, est.cantidad)
                            ])))
                        ])
                    ])
                ])
            ]);
            grid.append(rowCalendario);

            // --- FILA 4: Tablas (Top Equipos) ---
            // Ordenar equipos por utilización de mayor a menor y tomar los primeros 5
            const topEquipos = [...equipos].sort((a, b) => b.utilizacion_pct - a.utilizacion_pct).slice(0, 5);

            const rowTablas = crear('div', { class: 'row g-3' }, [
                crear('div', { class: 'col-12 col-md-8' }, [
                    crear('div', { class: 'card shadow-sm border-0 h-100' }, [
                        crear('div', { class: 'card-body' }, [
                            crear('div', { class: 'd-flex justify-content-between mb-3' }, [
                                crear('h6', { class: 'fw-semibold mb-0' }, 'Top 5 equipos'),
                                crear('span', { class: 'small text-muted' }, 'Por utilización')
                            ]),
                            crear('div', { class: 'table-responsive' }, [
                                crear('table', { class: 'table table-sm align-middle mb-0' }, [
                                    crear('thead', { class: 'text-muted small' }, [
                                        crear('tr', {}, [
                                            crear('th', {}, 'Equipo'),
                                            crear('th', { class: 'text-center' }, 'Utilización'),
                                            crear('th', { class: 'text-end' }, 'Ingreso'),
                                            crear('th', { class: 'text-end' }, 'ROI'),
                                            crear('th', { class: 'text-end' }, 'Mant. relativo')
                                        ])
                                    ]),
                                    crear('tbody', {}, topEquipos.map(eq => crear('tr', {}, [
                                        crear('td', {}, eq.codigo),
                                        crear('td', { class: 'text-center text-primary fw-semibold' }, `${eq.utilizacion_pct}%`),
                                        crear('td', { class: 'text-end' }, formatearMoneda(eq.ingreso_periodo)),
                                        crear('td', { class: 'text-end' }, `${eq.roi_pct}%`),
                                        crear('td', { class: 'text-end text-muted' }, eq.costo_mantenimiento_relativo === 'N/A' ? 'N/A' : `${eq.costo_mantenimiento_relativo * 100}%`)
                                    ])))
                                ])
                            ])
                        ])
                    ])
                ]),
                // Clientes Top (Aunque el backend actual no da una lista de nombres, usamos el KPI global)
                crear('div', { class: 'col-12 col-md-4' }, [
                    crear('div', { class: 'card shadow-sm border-0 h-100' }, [
                        crear('div', { class: 'card-body' }, [
                            crear('div', { class: 'd-flex justify-content-between mb-3' }, [
                                crear('h6', { class: 'fw-semibold mb-0' }, 'Clientes recurrentes')
                            ]),
                            crear('div', { class: 'mb-4' }, [
                                crear('h2', { class: 'fw-bold mb-0' }, `${gen.clientes_recurrentes.porcentaje}%`),
                                crear('span', { class: 'text-secondary small' }, `${gen.clientes_recurrentes.recurrentes} de ${gen.clientes_recurrentes.clientes_periodo} clientes`)
                            ])
                        ])
                    ])
                ])
            ]);
            grid.append(rowTablas);

        } catch (err) {
            console.error(err);
            grid.innerHTML = `<div class="alert alert-danger m-4">Error de conexión: ${err.message}</div>`;
        }
    }

    // 4. Eventos
    document.getElementById('btn-actualizar').addEventListener('click', cargarDashboard);

    // 5. Carga inicial
    cargarDashboard();
}