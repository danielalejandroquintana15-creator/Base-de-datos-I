// Utilidades comunes
window.clinica = {
    token: () => document.querySelector('input[name="__RequestVerificationToken"]')?.value,
    bs: v => 'Bs ' + Number(v || 0).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 }),
    post: async (url, data, json = true) => {
        const opts = { method: 'POST', headers: { 'RequestVerificationToken': clinica.token() } };
        if (json) { opts.headers['Content-Type'] = 'application/json'; opts.body = JSON.stringify(data); }
        else { opts.body = new URLSearchParams(data); }
        const r = await fetch(url, opts);
        if (!r.ok) throw new Error('Error ' + r.status);
        return r.json();
    }
};
