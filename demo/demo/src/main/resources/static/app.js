const TOKEN_KEY = "subastas_jwt";
const USER_KEY = "subastas_user";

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
        cargarWallets();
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
                password: document.getElementById("reg-password").value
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
        cargarWallets();
    } catch (err) {
        notify(err.message, true);
    }
}

function logout() {
    localStorage.removeItem(TOKEN_KEY);
    localStorage.removeItem(USER_KEY);
    updateSessionUI();
    document.getElementById("wallet-resumen").textContent = "Inicia sesión para ver tu resumen de saldo.";
    document.getElementById("wallet-list").innerHTML = "";
    notify("Sesión cerrada.");
}

async function cargarCategorias() {
    try {
        const categorias = await apiFetch("/api/categorias");
        const select = document.getElementById("pub-categoria");
        select.innerHTML = "";
        categorias.forEach(c => {
            const opt = document.createElement("option");
            opt.value = c.id;
            opt.textContent = c.nombre;
            select.appendChild(opt);
        });
    } catch (err) {
        notify("No se pudieron cargar las categorías: " + err.message, true);
    }
}

async function cargarWallets() {
    if (!getToken()) return;
    try {
        const [wallets, resumen] = await Promise.all([
            apiFetch("/api/wallets/mis-wallets"),
            apiFetch("/api/wallets/resumen")
        ]);
        document.getElementById("wallet-resumen").textContent =
            `${resumen.nombres} ${resumen.apellidos} · ${resumen.numeroWallets} wallet(s) · Total: ${formatMoney(resumen.dineroTotal)}`;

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
        cargarSubastas();
    } catch (err) {
        notify(err.message, true);
    }
}

async function cargarSubastas() {
    const estado = document.getElementById("filtro-estado").value;
    const url = estado ? `/api/subastas?estado=${encodeURIComponent(estado)}` : "/api/subastas";
    try {
        const subastas = await apiFetch(url);
        const container = document.getElementById("subastas-list");
        container.innerHTML = "";
        if (subastas.length === 0) {
            container.innerHTML = `<p class="muted">No hay subastas para mostrar.</p>`;
            return;
        }
        subastas.forEach(s => {
            const div = document.createElement("div");
            div.className = "subasta-item";
            div.innerHTML = `
                <div class="subasta-top">
                    <div class="subasta-title">#${s.id} · ${s.tituloObjeto}</div>
                    <span class="badge badge-${s.estado}">${s.estado}</span>
                </div>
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
    } catch (err) {
        notify(err.message, true);
    }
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
        cargarWallets();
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
        cargarWallets();
    } catch (err) {
        notify(err.message, true);
    }
}

document.addEventListener("DOMContentLoaded", () => {
    updateSessionUI();
    cargarCategorias();
    cargarSubastas();
    cargarWallets();
});
