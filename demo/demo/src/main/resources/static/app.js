const TOKEN_KEY = "subastas_jwt";
const USER_KEY = "subastas_user";

let todasLasSubastas = [];

function getToken() {
    return localStorage.getItem(TOKEN_KEY);
}

function formatMoney(value) {
    if (value === null || value === undefined) return "0";
    return Number(value).toLocaleString("es-CO", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
}

function formatDateTime(iso) {
    if (!iso) return "";
    return iso.replace("T", " ").slice(0, 16);
}

function notify(msg, isError = false) {
    const container = document.getElementById("toast-container");
    const toast = document.createElement("div");
    toast.className = "toast " + (isError ? "err" : "ok");
    toast.textContent = msg;
    container.appendChild(toast);
    setTimeout(() => toast.remove(), 4500);

    addActivity(msg, isError);
}

function addActivity(msg, isError = false) {
    const log = document.getElementById("activity-log");
    if (log.children.length === 1 && log.children[0].classList.contains("muted")) {
        log.innerHTML = "";
    }
    const li = document.createElement("li");
    if (isError) li.className = "err";
    const time = new Date().toLocaleTimeString();
    li.textContent = `[${time}] ${msg}`;
    log.prepend(li);
}

function limpiarActividad() {
    document.getElementById("activity-log").innerHTML = `<li class="muted">Sin acciones registradas aún.</li>`;
}

function switchMainTab(panelId) {
    document.querySelectorAll(".main-panel").forEach(p => {
        p.classList.toggle("hidden", p.id !== panelId);
    });
    document.querySelectorAll(".nav-btn").forEach(b => {
        b.classList.toggle("active", b.dataset.panel === panelId);
    });
}

function switchAuthTab(tab) {
    const isLogin = tab === "login";
    document.getElementById("tab-login").classList.toggle("active", isLogin);
    document.getElementById("tab-register").classList.toggle("active", !isLogin);
    document.getElementById("form-login").classList.toggle("hidden", !isLogin);
    document.getElementById("form-register").classList.toggle("hidden", isLogin);
}

function toggleAuthPanel() {
    document.getElementById("auth-section").classList.toggle("hidden");
}

function updateSessionUI() {
    const pill = document.getElementById("session-pill");
    const btnLogout = document.getElementById("btn-logout");
    const btnToggle = document.getElementById("btn-toggle-auth");
    const authSection = document.getElementById("auth-section");
    const userRaw = localStorage.getItem(USER_KEY);

    if (getToken() && userRaw) {
        const user = JSON.parse(userRaw);
        pill.textContent = `${user.correo} · ${user.rol} (ID #${user.idUsuario})`;
        pill.className = "session-pill online";
        btnLogout.classList.remove("hidden");
        btnToggle.classList.remove("hidden");
        authSection.classList.add("hidden");
    } else {
        pill.textContent = "Sin sesión";
        pill.className = "session-pill offline";
        btnLogout.classList.add("hidden");
        btnToggle.classList.add("hidden");
        authSection.classList.remove("hidden");
    }
}

async function apiFetch(url, options = {}) {
    const headers = { "Content-Type": "application/json", ...(options.headers || {}) };
    const token = getToken();
    if (token) {
        headers["Authorization"] = "Bearer " + token;
    }
    const res = await fetch(url, { ...options, headers });
    const data = await res.json().catch(() => ({}));
    if (!res.ok) {
        const msg = data.error || (data.errores ? Object.values(data.errores).join(" · ") : `Error HTTP ${res.status}`);
        throw new Error(msg);
    }
    return data;
}

async function login(e) {
    e.preventDefault();
    try {
        const data = await apiFetch("/api/auth/login", {
            method: "POST",
            body: JSON.stringify({
                correo: document.getElementById("login-correo").value,
                password: document.getElementById("login-password").value
            })
        });
        localStorage.setItem(TOKEN_KEY, data.token);
        localStorage.setItem(USER_KEY, JSON.stringify({
            idUsuario: data.idUsuario,
            correo: data.correo,
            rol: data.rol
        }));
        updateSessionUI();
        notify(`Bienvenido, ${data.correo}.`);
        cargarDatosUsuario();
    } catch (err) {
        notify(err.message, true);
    }
}

async function register(e) {
    e.preventDefault();
    try {
        const data = await apiFetch("/api/auth/register", {
            method: "POST",
            body: JSON.stringify({
                nombres: document.getElementById("reg-nombres").value,
                apellidos: document.getElementById("reg-apellidos").value,
                sexo: document.getElementById("reg-sexo").value,
                correo: document.getElementById("reg-correo").value,
                password: document.getElementById("reg-password").value,
                rol: document.getElementById("reg-rol").value
            })
        });
        localStorage.setItem(TOKEN_KEY, data.token);
        localStorage.setItem(USER_KEY, JSON.stringify({
            idUsuario: data.idUsuario,
            correo: data.correo,
            rol: data.rol
        }));
        updateSessionUI();
        notify("Cuenta creada (wallet COP generada por trigger) y sesión iniciada.");
        document.getElementById("form-register").reset();
        cargarDatosUsuario();
    } catch (err) {
        notify(err.message, true);
    }
}

function logout() {
    localStorage.removeItem(TOKEN_KEY);
    localStorage.removeItem(USER_KEY);
    updateSessionUI();
    document.getElementById("wallet-resumen").textContent = "Inicia sesión para ver tu resumen de saldo.";
    document.getElementById("wallet-saldo-fn").textContent = "";
    document.getElementById("wallet-ingresos").textContent = "";
    document.getElementById("wallet-list").innerHTML = "";
    document.getElementById("mis-pujas-list").innerHTML = `<li class="muted">Inicia sesión para ver tus pujas.</li>`;
    document.getElementById("mis-ventas-list").innerHTML = `<p class="muted">Inicia sesión para ver tus ventas.</p>`;
    notify("Sesión cerrada.");
}

function cargarDatosUsuario() {
    cargarWallets();
    cargarMisPujas();
    cargarMisVentas();
}

async function cargarCategorias() {
    try {
        const categorias = await apiFetch("/api/categorias");
        const selectPub = document.getElementById("pub-categoria");
        const selectFiltro = document.getElementById("filtro-categoria");
        selectPub.innerHTML = "";
        selectFiltro.innerHTML = `<option value="">Todas</option>`;

        categorias.forEach(c => {
            const opt1 = document.createElement("option");
            opt1.value = c.id;
            opt1.textContent = c.nombre;
            selectPub.appendChild(opt1);

            const opt2 = document.createElement("option");
            opt2.value = c.nombre;
            opt2.textContent = c.nombre;
            selectFiltro.appendChild(opt2);
        });
    } catch (err) {
        notify("No se pudieron cargar las categorías: " + err.message, true);
    }
}

async function cargarWallets() {
    if (!getToken()) return;
    try {
        const [wallets, resumen, ingresosData, saldoFnData] = await Promise.all([
            apiFetch("/api/wallets/mis-wallets"),
            apiFetch("/api/wallets/resumen"),
            apiFetch("/api/wallets/ingresos-netos"),
            apiFetch("/api/wallets/saldo-total")
        ]);
        document.getElementById("wallet-resumen").textContent =
            `${resumen.nombres} ${resumen.apellidos} · ${resumen.numeroWallets} wallet(s) · Total vista: ${formatMoney(resumen.dineroTotal)}`;
        document.getElementById("wallet-saldo-fn").textContent =
            `Saldo total (fn_saldo_total_usuario): ${formatMoney(saldoFnData.saldoTotal)}`;
        document.getElementById("wallet-ingresos").textContent =
            `Ingresos netos como vendedor: ${formatMoney(ingresosData.ingresosNetos)}`;

        const container = document.getElementById("wallet-list");
        container.innerHTML = "";
        if (wallets.length === 0) {
            container.innerHTML = `<span class="muted">No tienes wallets todavía.</span>`;
            return;
        }
        wallets.forEach(w => {
            const chip = document.createElement("div");
            chip.className = "wallet-chip";
            chip.innerHTML = `
                <div class="currency">${w.divisa}</div>
                <div class="balance">${formatMoney(w.saldo)}</div>
            `;
            container.appendChild(chip);
        });
    } catch (err) {
        notify(err.message, true);
    }
}

async function verificarSaldo(e) {
    e.preventDefault();
    const monto = parseFloat(document.getElementById("verificar-monto").value);
    try {
        const res = await apiFetch(`/api/wallets/verificar-saldo?monto=${encodeURIComponent(monto)}`);
        if (res.suficiente) {
            notify(`Saldo suficiente para cubrir ${formatMoney(monto)}.`);
        } else {
            notify(`Saldo insuficiente para cubrir ${formatMoney(monto)}.`, true);
        }
    } catch (err) {
        notify(err.message, true);
    }
}

async function recargarWallet(e) {
    e.preventDefault();
    try {
        const res = await apiFetch("/api/wallets/recargar", {
            method: "POST",
            body: JSON.stringify({
                divisa: document.getElementById("recarga-divisa").value,
                monto: parseFloat(document.getElementById("recarga-monto").value)
            })
        });
        notify(res.mensaje);
        document.getElementById("recarga-monto").value = "";
        cargarWallets();
    } catch (err) {
        notify(err.message, true);
    }
}

async function publicarSubasta(e) {
    e.preventDefault();
    try {
        const res = await apiFetch("/api/subastas", {
            method: "POST",
            body: JSON.stringify({
                titulo: document.getElementById("pub-titulo").value,
                descripcion: document.getElementById("pub-descripcion").value,
                idCategoria: parseInt(document.getElementById("pub-categoria").value, 10),
                urlImagen: document.getElementById("pub-imagen").value,
                precioInicial: parseFloat(document.getElementById("pub-precio").value),
                diasDuracion: parseInt(document.getElementById("pub-dias").value, 10)
            })
        });
        notify(res.mensaje);
        document.getElementById("form-publicar").reset();
        await cargarSubastas();
        switchMainTab("panel-subastas");
    } catch (err) {
        notify(err.message, true);
    }
}

let filtroTimer = null;

function programarFiltroSql() {
    clearTimeout(filtroTimer);
    filtroTimer = setTimeout(() => cargarSubastas(), 250);
}

async function cargarSubastas() {
    const params = new URLSearchParams();
    const texto = document.getElementById("filtro-texto").value.trim();
    const categoria = document.getElementById("filtro-categoria").value;
    const estado = document.getElementById("filtro-estado").value;
    const minVal = document.getElementById("filtro-min").value;
    const maxVal = document.getElementById("filtro-max").value;
    const orden = document.getElementById("filtro-orden").value;

    if (texto) params.set("texto", texto);
    if (categoria) params.set("categoria", categoria);
    if (estado) params.set("estado", estado);
    if (minVal !== "") params.set("precioMin", minVal);
    if (maxVal !== "") params.set("precioMax", maxVal);
    if (orden) params.set("orden", orden);

    const qs = params.toString();
    const url = qs ? `/api/subastas?${qs}` : "/api/subastas";

    try {
        const subastas = await apiFetch(url);
        document.getElementById("subastas-count").textContent =
            `${subastas.length} subasta(s) encontradas (consulta SQL)`;
        renderSubastas(subastas);
    } catch (err) {
        notify(err.message, true);
    }
}

function limpiarFiltros() {
    document.getElementById("filtro-texto").value = "";
    document.getElementById("filtro-categoria").value = "";
    document.getElementById("filtro-estado").value = "";
    document.getElementById("filtro-min").value = "";
    document.getElementById("filtro-max").value = "";
    document.getElementById("filtro-orden").value = "recientes";
    cargarSubastas();
}

function renderSubastas(subastas) {
    const container = document.getElementById("subastas-list");
    container.innerHTML = "";
    if (subastas.length === 0) {
        container.innerHTML = `<p class="muted">No hay subastas que coincidan con los filtros.</p>`;
        return;
    }
    subastas.forEach(s => {
        const div = document.createElement("div");
        div.className = "subasta-item";
        const catsHtml = (s.categorias && s.categorias.length > 0)
            ? `<div class="cat-tags">${s.categorias.map(c => `<span class="cat-tag">${c}</span>`).join("")}</div>`
            : "";

        div.innerHTML = `
            <div class="subasta-top">
                <div class="subasta-title">#${s.id} · ${s.tituloObjeto}</div>
                <span class="badge badge-${s.estado}">${s.estado}</span>
            </div>
            ${catsHtml}
            <div class="muted">${s.descripcionObjeto}</div>
            <div class="price-box">
                <div>
                    <small>Precio inicial</small>
                    <strong>${formatMoney(s.precioInicial)}</strong>
                </div>
                <div>
                    <small>Precio actual</small>
                    <strong>${formatMoney(s.precioActual)}</strong>
                </div>
            </div>
            <div class="subasta-meta">Inicio: ${s.fechaInicio} · Cierre: ${formatDateTime(s.fechaFin)}</div>
            <div id="info-live-${s.id}" class="subasta-info-live hidden"></div>
            <div class="subasta-actions">
                <button class="btn btn-small btn-ghost-dark" onclick="verSiguientePuja(${s.id})">Puja mínima</button>
                <button class="btn btn-small btn-ghost-dark" onclick="verLider(${s.id})">Líder actual</button>
                <button class="btn btn-small btn-ghost-dark" onclick="verPujasSubasta(${s.id})">Ver pujas</button>
                <button class="btn btn-small btn-danger" onclick="cerrarSubasta(${s.id})">Cerrar y liquidar</button>
            </div>
            <form class="puja-form" onsubmit="pujar(event, ${s.id})">
                <input type="number" id="puja-monto-${s.id}" step="0.01" min="0.01" required placeholder="Monto">
                <input type="text" id="puja-divisa-${s.id}" value="COP" list="divisas-sugeridas" required placeholder="Divisa">
                <button type="submit" class="btn btn-small">Pujar</button>
            </form>
        `;
        container.appendChild(div);
    });
}

function mostrarInfoEnTarjeta(id, texto) {
    const box = document.getElementById(`info-live-${id}`);
    box.textContent = texto;
    box.classList.remove("hidden");
}

async function verSiguientePuja(id) {
    try {
        const res = await apiFetch(`/api/subastas/${id}/siguiente-puja`);
        const msg = `Siguiente puja mínima: ${formatMoney(res.siguientePujaMinima)}`;
        mostrarInfoEnTarjeta(id, msg);
        const input = document.getElementById(`puja-monto-${id}`);
        if (input) input.value = res.siguientePujaMinima;
        notify(`Subasta #${id} · ${msg}`);
    } catch (err) {
        notify(err.message, true);
    }
}

async function verLider(id) {
    try {
        const res = await apiFetch(`/api/subastas/${id}/lider`);
        const msg = `Líder actual: ${res.lider}`;
        mostrarInfoEnTarjeta(id, msg);
        notify(`Subasta #${id} · ${msg}`);
    } catch (err) {
        notify(err.message, true);
    }
}

async function verPujasSubasta(id) {
    try {
        const pujas = await apiFetch(`/api/subastas/${id}/pujas`);
        if (pujas.length === 0) {
            mostrarInfoEnTarjeta(id, "Aún no hay pujas registradas.");
            return;
        }
        const texto = pujas.map(p => `${p.postor}: ${formatMoney(p.precio)} (${formatDateTime(p.fecha)})`).join(" | ");
        mostrarInfoEnTarjeta(id, `Historial (${pujas.length}): ${texto}`);
    } catch (err) {
        notify(err.message, true);
    }
}

async function pujar(e, id) {
    e.preventDefault();
    try {
        const res = await apiFetch(`/api/subastas/${id}/puja`, {
            method: "POST",
            body: JSON.stringify({
                monto: parseFloat(document.getElementById(`puja-monto-${id}`).value),
                divisa: document.getElementById(`puja-divisa-${id}`).value
            })
        });
        notify(res.mensaje);
        cargarSubastas();
        cargarDatosUsuario();
    } catch (err) {
        notify(err.message, true);
    }
}

async function cerrarSubasta(id) {
    const divisa = document.getElementById(`puja-divisa-${id}`)?.value || "COP";
    if (!confirm(`¿Cerrar y liquidar la subasta #${id} en divisa ${divisa.toUpperCase()}?`)) return;
    try {
        const res = await apiFetch(`/api/subastas/${id}/cerrar?divisa=${encodeURIComponent(divisa)}`, {
            method: "POST"
        });
        notify(res.mensaje);
        cargarSubastas();
        cargarDatosUsuario();
    } catch (err) {
        notify(err.message, true);
    }
}

async function cargarMisPujas() {
    if (!getToken()) return;
    try {
        const pujas = await apiFetch("/api/subastas/mis-pujas");
        const ul = document.getElementById("mis-pujas-list");
        ul.innerHTML = "";
        if (pujas.length === 0) {
            ul.innerHTML = `<li class="muted">No has realizado pujas todavía.</li>`;
            return;
        }
        pujas.forEach(p => {
            const li = document.createElement("li");
            li.textContent = `Subasta #${p.idSubasta} (${p.tituloObjeto}) · ${formatMoney(p.precio)} · ${formatDateTime(p.fecha)}`;
            ul.appendChild(li);
        });
    } catch (err) {
        notify(err.message, true);
    }
}

async function cargarMisVentas() {
    if (!getToken()) return;
    try {
        const ventas = await apiFetch("/api/ventas/mis-ventas");
        const container = document.getElementById("mis-ventas-list");
        container.innerHTML = "";
        if (ventas.length === 0) {
            container.innerHTML = `<p class="muted">No tienes ventas registradas todavía.</p>`;
            return;
        }
        ventas.forEach(v => {
            const div = document.createElement("div");
            div.className = "venta-item";
            const entrega = v.fechaEntrega ? ` · Entrega: ${v.fechaEntrega}` : "";
            const acciones = v.estadoTransaccion !== "COMPLETADA"
                ? `<div class="subasta-actions">
                        <button class="btn btn-small btn-ghost-dark" onclick="actualizarEstadoVenta(${v.id}, 'EN_CAMINO')">Marcar EN_CAMINO</button>
                        <button class="btn btn-small" onclick="actualizarEstadoVenta(${v.id}, 'COMPLETADA')">Marcar COMPLETADA</button>
                   </div>`
                : "";
            div.innerHTML = `
                <div><strong>Venta #${v.id}</strong> (${v.rolEnVenta}) · ${v.tituloObjeto}</div>
                <div>Monto: <strong>${formatMoney(v.precio)}</strong> · Estado: <span class="badge badge-VENDIDO">${v.estadoTransaccion}</span>${entrega}</div>
                ${acciones}
            `;
            container.appendChild(div);
        });
    } catch (err) {
        notify(err.message, true);
    }
}

async function actualizarEstadoVenta(id, nuevoEstado) {
    try {
        const res = await apiFetch(`/api/ventas/${id}/estado`, {
            method: "POST",
            body: JSON.stringify({ nuevoEstado })
        });
        notify(res.mensaje);
        cargarMisVentas();
    } catch (err) {
        notify(err.message, true);
    }
}

async function cargarCatalogoVista() {
    try {
        const items = await apiFetch("/api/subastas/catalogo");
        document.getElementById("subastas-count").textContent =
            `${items.length} registro(s) desde vista_catalogo_subastas`;
        const container = document.getElementById("subastas-list");
        container.innerHTML = "";
        if (items.length === 0) {
            container.innerHTML = `<p class="muted">La vista vista_catalogo_subastas no devolvió registros.</p>`;
            return;
        }
        items.forEach(item => {
            const div = document.createElement("div");
            div.className = "subasta-item";
            div.innerHTML = `
                <div class="subasta-top">
                    <div class="subasta-title">#${item.idSubasta} · ${item.nombreObjeto}</div>
                    <span class="badge badge-${item.estadoSubasta}">${item.estadoSubasta}</span>
                </div>
                ${item.categoria ? `<div class="cat-tags"><span class="cat-tag">${item.categoria}</span></div>` : ""}
                <div class="muted">${item.descripcionObjeto}</div>
                <div class="price-box">
                    <div>
                        <small>Precio actual</small>
                        <strong>${formatMoney(item.precioActual)}</strong>
                    </div>
                </div>
                <div class="subasta-meta">Cierre: ${formatDateTime(item.fechaFin)}</div>
            `;
            container.appendChild(div);
        });
    } catch (err) {
        notify(err.message, true);
    }
}

async function cargarPerfiles() {
    try {
        const perfiles = await apiFetch("/api/usuarios/perfiles");
        const ul = document.getElementById("perfiles-list");
        ul.innerHTML = "";
        if (perfiles.length === 0) {
            ul.innerHTML = `<li class="muted">No hay perfiles registrados.</li>`;
            return;
        }
        perfiles.forEach(p => {
            const li = document.createElement("li");
            li.textContent = `ID #${p.id} · ${p.nombres} ${p.apellidos} · Último login: ${p.fechaUltimoLogin}`;
            ul.appendChild(li);
        });
    } catch (err) {
        notify(err.message, true);
    }
}

document.addEventListener("DOMContentLoaded", () => {
    updateSessionUI();
    cargarCategorias();
    cargarSubastas();
    cargarPerfiles();
    cargarDatosUsuario();
});
