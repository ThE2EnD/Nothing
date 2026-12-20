(() => {
    'use strict';
    const byId = id => document.getElementById(id);
    const clamp = value => Math.max(0, Math.min(100, Number(value) || 0));
    function setStat(id, value) {
        const amount = clamp(value);
        byId(id).style.width = amount + '%';
        byId(id + '-value').textContent = Math.round(amount) + '%';
        byId(id + '-stat').classList.toggle('low', amount <= 20);
    }
    window.addEventListener('message', event => {
        const data = event.data || {};
        if (data.action === 'hide') {
            byId('hud').classList.add('hidden');
        } else if (data.action === 'update') {
            byId('hud').classList.remove('hidden');
            byId('speed').textContent = Math.max(0, Math.round(Number(data.speed) || 0));
            byId('unit').textContent = data.unit === 'mph' ? 'MPH' : 'KM/H';
            byId('gear').textContent = data.gear == null ? 'N' : String(data.gear);
            byId('rpm').style.strokeDashoffset = String(100 - clamp(data.rpm));
            setStat('fuel', data.fuel);
            setStat('engine', data.engine);
            setStat('body', data.body);
            byId('engine-off').hidden = data.engineRunning !== false;
        }
    });
})();
