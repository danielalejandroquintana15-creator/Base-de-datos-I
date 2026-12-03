// Pinta el odontograma: caras con trabajo, piezas extraídas y tooltips.
window.Odontograma = {
    init(id) {
        const root = document.getElementById(id);
        const perm = root.querySelector('.dent-perm'), temp = root.querySelector('.dent-temp');
        root.querySelector('#perm-' + id).addEventListener('change', () => { perm.style.display = ''; temp.style.display = 'none'; });
        root.querySelector('#temp-' + id).addEventListener('change', () => { perm.style.display = 'none'; temp.style.display = ''; });
        root.querySelector('#mix-' + id).addEventListener('change', () => { perm.style.display = ''; temp.style.display = ''; });
        const d = window.odontogramaDatos[id];
        // si hay trabajos en piezas temporales, mostrar ambas denticiones
        if ([...d.actuales, ...d.previos].some(t => t.pieza >= 51)) root.querySelector('#mix-' + id).click();
        this.pintar(id, d.actuales, d.previos);
    },
    pintar(id, actuales, previos) {
        const root = document.getElementById(id);
        root.querySelectorAll('.diente').forEach(el => {
            el.classList.remove('extraido', 'con-trabajo');
            el.querySelectorAll('[data-cara]').forEach(p => p.classList.remove('actual', 'previo'));
            el.title = el.title.split('\n')[0];
        });
        const aplicar = (lista, clase) => lista.forEach(t => {
            if (!t.pieza) return;
            const el = root.querySelector(`.diente[data-pieza="${t.pieza}"]`); if (!el) return;
            el.classList.add('con-trabajo');
            if ((t.tratamiento || '').toLowerCase().startsWith('exodoncia')) el.classList.add('extraido');
            const caras = (t.cara || '').split('');
            el.querySelectorAll('[data-cara]').forEach(p => {
                const pc = p.dataset.cara;
                if (caras.length === 0 || caras.some(c => pc.includes(c))) {
                    if (clase === 'previo' && p.classList.contains('actual')) return;
                    p.classList.add(clase);
                }
            });
            el.title += `\n• ${t.tratamiento}${t.cara ? ' (' + t.cara + ')' : ''}${t.fecha ? ' - ' + t.fecha : ''}`;
        });
        aplicar(actuales || [], 'actual');
        aplicar(previos || [], 'previo');
    }
};
