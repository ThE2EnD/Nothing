(() => {
    'use strict';
    const byId = id => document.getElementById(id);
    const container = byId('container');
    const setText = (id, value) => { byId(id).textContent = value == null ? '' : String(value); };
    const position = value => Math.max(0, Math.min(100, Number(value) || 0));

    window.addEventListener('message', event => {
        const data = event.data || {};
        if (data.type === 'configure') {
            container.style.left = position(data.left) + '%';
            container.style.bottom = position(data.bottom) + '%';
        } else if (data.type === 'streetLabel:MSG') {
            container.classList.toggle('hidden', !data.active);
            if (!data.active) return;
            setText('timestamp', data.time);
            const gps = data.gps !== false;
            byId('gps').hidden = !gps;
            byId('ncz').hidden = !gps || !data.ncz;
            if (gps) {
                setText('direction', data.direction);
                setText('zone', data.zone);
                setText('street', data.street);
            }
        } else if (data.type === 'displayaddress') {
            // Compatibility with scripts using the original NUI message.
            byId('gps').hidden = !data.active;
            if (!data.active) byId('ncz').hidden = true;
        }
    });
})();
