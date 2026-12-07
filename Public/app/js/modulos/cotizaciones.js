// js/modulos/cotizaciones.js — CU-06, CU-07, CU-08
import { api } from '../api.js';
import { 
    crear, mostrarAlerta, toast, insignia, formatearMoneda, 
    formatearFechaHora, abrirModal, setCargando, confirmar 
} from '../ui.js';

function obtenerTotalCotizacion(cot) {
    const raw =
        cot?.ultimo_total ??
        cot?.total ??
        cot?.monto_total ??
        cot?.ultima_version?.total ??
        (Array.isArray(cot?.versiones) && cot.versiones.length > 0
            ? cot.versiones[cot.versiones.length - 1]?.total
            : 0) ??
        0;
    const numero = Number(raw);
    return Number.isFinite(numero) ? numero : 0;
}

function obtenerNombreItemDetalle(linea) {
    if (linea?.equipo) return linea.equipo;
    const nombreKit = linea?.kit ?? linea?.nombre_kit ?? linea?.kit_nombre ?? linea?.nombre;
    if (nombreKit) return `Kit: ${nombreKit}`;
    return 'Equipo/Kits no encontrado';
}

export async function montar(contenedor, sesion) {
    const esVentas = [1, 2].includes(sesion.idRol);

    const encabezado = crear('div', { class: 'd-flex justify-content-between align-items-center mb-4' }, [
        crear('div', {}, [
            crear('h1', { class: 'h3 fw-semibold mb-1' }, 'Cotizaciones'),
            crear('p', { class: 'text-secondary mb-0' }, 'Gestione las cotizaciones, sus versiones y conversiones a reserva.')
        ]),
        esVentas ? crear('button', { class: 'btn btn-primary', id: 'btn-nueva-cot' }, [
            crear('i', { class: 'bi bi-plus-lg me-2' }), 'Nueva Cotización'
        ]) : null
    ]);

    const contenedorTabla = crear('div', { class: 'card shadow-sm border-0' }, [
        crear('div', { class: 'card-body text-center py-5 text-muted', id: 'cot-loading' }, 'Cargando cotizaciones...')
    ]);

    contenedor.replaceChildren(encabezado, contenedorTabla);

    async function cargarCotizaciones() {
        contenedorTabla.replaceChildren(crear('div', { class: 'card-body text-center py-5 text-muted' }, 'Cargando...'));
        const r = await api.get('cotizacion');
        
        if (!r.ok) {
            mostrarAlerta(contenedorTabla, 'danger', r.mensaje || 'Error al cargar.');
            return;
        }

        const cots = r.data || [];
        contenedorTabla.replaceChildren();

        if (cots.length === 0) {
            contenedorTabla.append(crear('div', { class: 'card-body text-center py-5 text-muted' }, 'No hay cotizaciones registradas.'));
            return;
        }

        const tabla = crear('table', { class: 'table table-hover align-middle mb-0' });
        const tbody = crear('tbody');

        cots.forEach(cot => {
            const total = formatearMoneda(obtenerTotalCotizacion(cot));
            let tipoInsignia = cot.estado === 'Vigente' ? 'success' : (cot.estado === 'Convertida' ? 'primary' : 'danger');

            // Botón Ver Detalle
            const btnVer = crear('button', { class: 'btn btn-sm btn-outline-primary me-1', title: 'Ver Detalles/Versiones' }, crear('i', { class: 'bi bi-eye' }));
            btnVer.addEventListener('click', () => verDetalle(cot.id_cotizacion));

            // Botón Nueva Versión
            let btnVersion = null;
            if (esVentas && cot.estado === 'Vigente') {
                btnVersion = crear('button', { class: 'btn btn-sm btn-outline-primary me-1', title: 'Crear Nueva Versión' }, crear('i', { class: 'bi bi-file-earmark-plus' }));
                btnVersion.addEventListener('click', () => abrirNuevaVersion(cot.id_cotizacion));
            }

            // Botón Convertir a Reserva
            let btnConvertir = null;
            if (esVentas && cot.estado === 'Vigente') {
                btnConvertir = crear('button', { class: 'btn btn-sm btn-outline-success', title: 'Convertir a Reserva' }, crear('i', { class: 'bi bi-arrow-right-circle' }));
                btnConvertir.addEventListener('click', () => convertirReserva(cot.id_cotizacion));
            }

            // Juntar botones
            const tdAcciones = crear('td', { class: 'text-center' }, [btnVer]);
            if (btnVersion) tdAcciones.append(btnVersion);
            if (btnConvertir) tdAcciones.append(btnConvertir);

            const tr = crear('tr', {}, [
                crear('td', {}, crear('strong', {}, `#${cot.id_cotizacion}`)),
                crear('td', {}, cot.cliente),
                crear('td', {}, insignia(cot.estado, tipoInsignia)),
                crear('td', {}, formatearFechaHora(cot.fecha_creacion).split(',')[0]),
                crear('td', {}, formatearFechaHora(cot.fecha_vigencia).split(',')[0]),
                crear('td', { class: 'text-end fw-semibold' }, total),
                tdAcciones
            ]);
            tbody.append(tr);
        });

        tabla.append(
            crear('thead', { class: 'table-light' }, [
                crear('tr', {}, [
                    crear('th', {}, 'ID'), crear('th', {}, 'Cliente'), crear('th', {}, 'Estado'),
                    crear('th', {}, 'Creación'), crear('th', {}, 'Vence'), crear('th', { class: 'text-end' }, 'Total'),
                    crear('th', { class: 'text-center' }, 'Acciones')
                ])
            ]),
            tbody
        );
        contenedorTabla.append(crear('div', { class: 'table-responsive' }, tabla));
    }

    async function verDetalle(id) {
        const r = await api.get(`cotizacion/${id}`);
        if (!r.ok) { toast(r.mensaje, 'danger'); return; }

        const data = r.data;
        const modal = abrirModal(`Cotización #${data.id_cotizacion} - ${data.cliente}`, { tamano: 'modal-lg' });
        
        const contVersiones = crear('div', { class: 'd-flex flex-column gap-3' });

        data.versiones.forEach(v => {
            const card = crear('div', { class: 'card border shadow-sm' });
            const head = crear('div', { class: 'card-header bg-light d-flex justify-content-between' }, [
                crear('h6', { class: 'mb-0 fw-bold' }, `Versión ${v.numero_version}`),
                crear('span', { class: 'small text-muted' }, `${v.fecha_inicio} al ${v.fecha_fin}`)
            ]);

            const tbodyLineas = crear('tbody');
            v.detalle.forEach(l => {
                const item = obtenerNombreItemDetalle(l);
                tbodyLineas.append(crear('tr', {}, [
                    crear('td', {}, item),
                    crear('td', { class: 'text-center' }, `${l.dias} días`),
                    crear('td', { class: 'text-end' }, formatearMoneda(Number(l.subtotal) || 0))
                ]));
            });

            const table = crear('table', { class: 'table table-sm mb-0' }, [
                crear('thead', {}, [
                    crear('tr', {}, [
                        crear('th', {}, 'Ítem'), 
                        crear('th', { class: 'text-center' }, 'Días'), 
                        crear('th', { class: 'text-end' }, 'Subtotal')
                    ])
                ]),
                tbodyLineas
            ]);

            const foot = crear('div', { class: 'card-footer bg-white d-flex justify-content-between align-items-center' }, [
                crear('div', { class: 'small text-muted' }, 
                    `Transp: ${formatearMoneda(Number(v.costo_transporte) || 0)} | Personal: ${formatearMoneda(Number(v.costo_personal) || 0)} | Desc: ${v.descuento_pct ?? 0}%`
                ),
                crear('span', { class: 'fw-bold text-primary' }, formatearMoneda(Number(v.total) || 0))
            ]);

            card.append(head, crear('div', { class: 'table-responsive' }, table), foot);
            contVersiones.append(card);
        });

        modal.cuerpo.append(contVersiones);
        const btnCerrar = crear('button', { class: 'btn btn-secondary' }, 'Cerrar');
        btnCerrar.addEventListener('click', () => modal.cerrar());
        modal.pie.append(btnCerrar);
    }

    async function convertirReserva(id) {
        const ok = await confirmar('Convertir a Reserva', '¿Está seguro de convertir esta cotización en una reserva? Se verificará la disponibilidad.', { textoOk: 'Convertir' });
        if (!ok) return;

        const r = await api.post(`cotizacion/convertir/${id}`, {}); 
        toast(r.mensaje, r.ok ? 'success' : 'danger');
        if (r.ok) cargarCotizaciones();
    }

    // Formulario para Crear Cotización (Nueva)
    async function abrirCrear() {
        const [rCli, rEq, rKit] = await Promise.all([
            api.get('cliente'), api.get('equipo'), api.get('kit')
        ]);

        if (!rCli.ok || !rEq.ok || !rKit.ok) {
            toast('Faltan datos maestros (clientes o equipos).', 'danger');
            return;
        }

        const clientes = rCli.data;
        const equipos = rEq.data.filter(e => e.estado === 'Disponible');
        const kits = rKit.data.filter(k => k.activo == 1);

        const m = abrirModal('Nueva Cotización', { tamano: 'modal-xl' });
        const form = crear('form', { id: 'form-cot', novalidate: true });
        
        const selCliente = crear('select', { class: 'form-select', required: true }, [
            crear('option', { value: '' }, 'Seleccione un cliente...'),
            ...clientes.map(c => crear('option', { value: c.id_cliente }, c.nombre))
        ]);
        
        const alertaSaldo = crear('div', { class: 'mt-2' });
        selCliente.addEventListener('change', () => {
            alertaSaldo.replaceChildren();
            const c = clientes.find(x => x.id_cliente == selCliente.value);
            if (c && Number(c.saldo) > 0) {
                const caja = crear('div');
                mostrarAlerta(caja, 'warning', `Atención: El cliente tiene un saldo pendiente de L ${c.saldo}.`);
                alertaSaldo.append(caja);
            }
        });

        const inIni = crear('input', { type: 'date', class: 'form-control', required: true, id: 'cot-fecha-ini' });
        const inFin = crear('input', { type: 'date', class: 'form-control', required: true, id: 'cot-fecha-fin' });

        form.append(
            crear('div', { class: 'row g-3 mb-4' }, [
                crear('div', { class: 'col-md-6' }, [crear('label', { class: 'form-label' }, 'Cliente *'), selCliente, alertaSaldo]),
                crear('div', { class: 'col-md-3' }, [crear('label', { class: 'form-label' }, 'Fecha Inicio *'), inIni]),
                crear('div', { class: 'col-md-3' }, [crear('label', { class: 'form-label' }, 'Fecha Fin *'), inFin])
            ])
        );

        const tbodyLineas = crear('tbody');
        const tablaLineas = crear('table', { class: 'table table-sm align-middle' }, [tbodyLineas]);
        
        const lineas = []; 

        function renderLineas() {
            tbodyLineas.replaceChildren();
            lineas.forEach((l, index) => {
                const item = l.tipo === 'equipo' 
                    ? equipos.find(e => e.id_equipo == l.id)?.nombre 
                    : `Kit: ${kits.find(k => k.id_kit == l.id)?.nombre}`;
                
                const btnEliminar = crear('button', { type: 'button', class: 'btn btn-sm btn-outline-danger' }, crear('i', { class: 'bi bi-trash' }));
                btnEliminar.addEventListener('click', () => {
                    lineas.splice(index, 1);
                    renderLineas();
                });

                tbodyLineas.append(crear('tr', {}, [
                    crear('td', {}, item),
                    crear('td', { class: 'text-end' }, [btnEliminar])
                ]));
            });
        }

        const selTipo = crear('select', { class: 'form-select form-select-sm w-auto' }, [
            crear('option', { value: 'equipo' }, 'Equipo'), crear('option', { value: 'kit' }, 'Kit')
        ]);
        const selItem = crear('select', { class: 'form-select form-select-sm' });
        const btnAgregar = crear('button', { type: 'button', class: 'btn btn-sm btn-secondary' }, 'Agregar');

        selTipo.addEventListener('change', () => {
            selItem.replaceChildren();
            const lista = selTipo.value === 'equipo' ? equipos : kits;
            lista.forEach(i => selItem.append(crear('option', { value: i.id_equipo || i.id_kit }, i.nombre)));
        });
        selTipo.dispatchEvent(new Event('change'));

        btnAgregar.addEventListener('click', () => {
            if (!selItem.value) return;
            lineas.push({ tipo: selTipo.value, id: Number(selItem.value) });
            renderLineas();
        });

        form.append(
            crear('h6', { class: 'fw-bold mt-4 mb-2' }, 'Equipos y Kits'),
            crear('div', { class: 'd-flex gap-2 mb-3' }, [selTipo, selItem, btnAgregar]),
            tablaLineas
        );

        const inTrans = crear('input', { type: 'number', step: '0.01', class: 'form-control', value: '0' });
        const inPers = crear('input', { type: 'number', step: '0.01', class: 'form-control', value: '0' });
        
        form.append(
            crear('div', { class: 'row g-3 mt-3' }, [
                crear('div', { class: 'col-md-6' }, [crear('label', { class: 'form-label' }, 'Costo Transporte (L)'), inTrans]),
                crear('div', { class: 'col-md-6' }, [crear('label', { class: 'form-label' }, 'Costo Personal (L)'), inPers])
            ])
        );

        m.cuerpo.append(form);

        const btnGuardar = crear('button', { class: 'btn btn-primary' }, 'Guardar Cotización');
        const btnCancelar = crear('button', { class: 'btn btn-secondary' }, 'Cancelar');
        btnCancelar.addEventListener('click', () => m.cerrar());
        m.pie.append(btnCancelar, btnGuardar);

        btnGuardar.addEventListener('click', async () => {
            if (!selCliente.value || !inIni.value || !inFin.value) { toast('Complete cliente y fechas.', 'warning'); return; }
            if (lineas.length === 0) { toast('Agregue al menos un equipo o kit.', 'warning'); return; }

            setCargando(btnGuardar, true, 'Guardando...');
            const payload = {
                id_cliente: Number(selCliente.value),
                fecha_inicio: inIni.value, fecha_fin: inFin.value,
                lineas: lineas,
                costo_transporte: Number(inTrans.value) || 0,
                costo_personal: Number(inPers.value) || 0
            };

            const r = await api.post('cotizacion', payload);
            setCargando(btnGuardar, false);
            
            if (r.ok) {
                toast(r.mensaje, 'success');
                m.cerrar();
                cargarCotizaciones();
            } else {
                toast(r.mensaje, 'danger');
            }
        });
    }

    // Formulario para Crear NUEVA VERSIÓN de una Cotización
    async function abrirNuevaVersion(idCotizacion) {
        const rDetalle = await api.get(`cotizacion/${idCotizacion}`);
        if (!rDetalle.ok) { toast(rDetalle.mensaje, 'danger'); return; }

        const cot = rDetalle.data;
        const ultimaVersion = cot.versiones[cot.versiones.length - 1];

        const [rEq, rKit] = await Promise.all([api.get('equipo'), api.get('kit')]);
        if (!rEq.ok || !rKit.ok) { toast('Error al cargar equipos/kits', 'danger'); return; }

        const equipos = rEq.data.filter(e => e.estado === 'Disponible');
        const kits = rKit.data.filter(k => k.activo == 1);

        const m = abrirModal(`Nueva Versión - Cotización #${idCotizacion}`, { tamano: 'modal-xl' });
        const form = crear('form', { id: 'form-version', novalidate: true });
        
        const inIni = crear('input', { type: 'date', class: 'form-control', required: true, value: ultimaVersion.fecha_inicio });
        const inFin = crear('input', { type: 'date', class: 'form-control', required: true, value: ultimaVersion.fecha_fin });
        const inTrans = crear('input', { type: 'number', step: '0.01', class: 'form-control', value: ultimaVersion.costo_transporte });
        const inPers = crear('input', { type: 'number', step: '0.01', class: 'form-control', value: ultimaVersion.costo_personal });

        const lineas = ultimaVersion.detalle.map(d => ({
            tipo: d.id_equipo ? 'equipo' : 'kit',
            id: d.id_equipo ? d.id_equipo : d.id_kit
        }));

        const tbodyLineas = crear('tbody');
        const tablaLineas = crear('table', { class: 'table table-sm align-middle' }, [tbodyLineas]);

        function renderLineas() {
            tbodyLineas.replaceChildren();
            lineas.forEach((l, index) => {
                const item = l.tipo === 'equipo' 
                    ? equipos.find(e => e.id_equipo == l.id)?.nombre || 'Equipo no encontrado'
                    : `Kit: ${kits.find(k => k.id_kit == l.id)?.nombre || 'No encontrado'}`;
                
                const btnEliminar = crear('button', { type: 'button', class: 'btn btn-sm btn-outline-danger' }, crear('i', { class: 'bi bi-trash' }));
                btnEliminar.addEventListener('click', () => { lineas.splice(index, 1); renderLineas(); });

                tbodyLineas.append(crear('tr', {}, [
                    crear('td', {}, item),
                    crear('td', { class: 'text-end' }, [btnEliminar])
                ]));
            });
        }

        const selTipo = crear('select', { class: 'form-select form-select-sm w-auto' }, [
            crear('option', { value: 'equipo' }, 'Equipo'), crear('option', { value: 'kit' }, 'Kit')
        ]);
        const selItem = crear('select', { class: 'form-select form-select-sm' });
        const btnAgregar = crear('button', { type: 'button', class: 'btn btn-sm btn-secondary' }, 'Agregar');

        selTipo.addEventListener('change', () => {
            selItem.replaceChildren();
            const lista = selTipo.value === 'equipo' ? equipos : kits;
            lista.forEach(i => selItem.append(crear('option', { value: i.id_equipo || i.id_kit }, i.nombre)));
        });
        selTipo.dispatchEvent(new Event('change'));
        
        btnAgregar.addEventListener('click', () => {
            if (!selItem.value) return;
            lineas.push({ tipo: selTipo.value, id: Number(selItem.value) });
            renderLineas();
        });

        renderLineas();

        form.append(
            crear('div', { class: 'row g-3 mb-4' }, [
                crear('div', { class: 'col-md-6' }, [crear('label', { class: 'form-label' }, 'Fecha Inicio'), inIni]),
                crear('div', { class: 'col-md-6' }, [crear('label', { class: 'form-label' }, 'Fecha Fin'), inFin])
            ]),
            crear('h6', { class: 'fw-bold mt-4 mb-2' }, 'Equipos y Kits'),
            crear('div', { class: 'd-flex gap-2 mb-3' }, [selTipo, selItem, btnAgregar]),
            tablaLineas,
            crear('div', { class: 'row g-3 mt-3' }, [
                crear('div', { class: 'col-md-6' }, [crear('label', { class: 'form-label' }, 'Costo Transporte (L)'), inTrans]),
                crear('div', { class: 'col-md-6' }, [crear('label', { class: 'form-label' }, 'Costo Personal (L)'), inPers])
            ])
        );

        m.cuerpo.append(form);

        const btnGuardar = crear('button', { class: 'btn btn-primary' }, 'Guardar Nueva Versión');
        const btnCancelar = crear('button', { class: 'btn btn-secondary' }, 'Cancelar');
        btnCancelar.addEventListener('click', () => m.cerrar());
        m.pie.append(btnCancelar, btnGuardar);

        btnGuardar.addEventListener('click', async () => {
            if (!inIni.value || !inFin.value) { toast('Complete fechas', 'warning'); return; }
            if (lineas.length === 0) { toast('Agregue al menos un ítem', 'warning'); return; }

            setCargando(btnGuardar, true, 'Guardando...');
            const payload = {
                fecha_inicio: inIni.value, fecha_fin: inFin.value,
                lineas: lineas, costo_transporte: Number(inTrans.value) || 0,
                costo_personal: Number(inPers.value) || 0
            };

            const r = await api.post(`cotizacion/version/${idCotizacion}`, payload);
            setCargando(btnGuardar, false);

            if (r.ok) {
                toast(r.mensaje, 'success');
                m.cerrar();
                cargarCotizaciones();
            } else {
                toast(r.mensaje, 'danger');
            }
        });
    }

    const btnNueva = document.getElementById('btn-nueva-cot');
    if (btnNueva) btnNueva.addEventListener('click', abrirCrear);

    cargarCotizaciones();
}