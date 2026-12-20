(() => {
    'use strict';
    const byId = id => document.getElementById(id);
    const hud = byId('hud');
    const setText = (id, value) => { byId(id).textContent = value == null ? '' : String(value); };
    const percent = value => Math.max(0, Math.min(100, Number(value) || 0));

    function setVital(name, value) {
        const amount = percent(value);
        byId(name).style.width = amount + '%';
        setText(name + '-value', Math.round(amount) + '%');
        byId(name + '-vital').classList.toggle('low', name !== 'armor' && amount <= 10);
    }

    function setPing(value) {
        const ping = Number(value);
        if (!Number.isFinite(ping)) return;
        setText('ping', Math.max(0, Math.round(ping)));
        const indicator = byId('player-ping');
        indicator.classList.toggle('medium', ping >= 70 && ping < 300);
        indicator.classList.toggle('bad', ping >= 300);
    }

    function setJob(payload) {
        const job = payload && payload.job;
        if (!job) return;
        byId('player-job').hidden = job.name === 'nojob';
        setText('job-name', job.ext ? job.ext.replace(/_/g, ' ').toUpperCase() : job.label || job.name);
        setText('job-grade', Number(job.grade) < 0 ? 'Off-Duty' : job.grade_label);
        byId('job-img').src = './img/logo/jobs/' + (job.ext || job.name) + '.png';
    }

    function setGang(payload) {
        const gang = payload && payload.gang;
        if (!gang) return;
        byId('player-gang').hidden = gang.name === 'nogang';
        setText('gang-name', (gang.name || '').replace(/_/g, ' '));
        setText('gang-grade', gang.grade_label);
    }

    byId('job-img').addEventListener('error', function () {
        this.onerror = null;
        this.src = './img/logo/jobs/nojob.png';
    });
    byId('gang-img').addEventListener('error', function () {
        this.onerror = null;
        this.src = './img/logo/gangs/gang.png';
    });

    window.addEventListener('message', event => {
        const data = event.data || {};
        switch (data.action) {
            case 'toggle': hud.classList.toggle('compact'); break;
            case 'setHUDDisplay': hud.style.opacity = data.opacity; break;
            case 'setHUDName': setText('player-fullname', data.name); break;
            case 'setHUDID': hud.dataset.playerId = data.source; break;
            case 'setHUDJob': setJob(data.job); break;
            case 'setHUDGang': setGang(data.gang); break;
            case 'setHUDPing': setPing(data.ping); break;
            case 'ping': setPing(data.value); break;
            case 'setHUDCash': setText('player-cash-text', data.money); break;
            case 'setHUDData':
                if (data.data) { setVital('health', data.data.health); setVital('armor', data.data.armor); }
                break;
            case 'setHUDStatus':
                if (Array.isArray(data.data)) {
                    if (data.data[0]) setVital('hunger', data.data[0].percent);
                    if (data.data[1]) setVital('thirst', data.data[1].percent);
                }
                break;
            case 'setGangIcon':
                byId('gang-img').src = !data.icon || data.icon === 'nil' || data.icon === 'defaultlogo' ? './img/logo/gangs/gang.png' : data.icon;
                break;
        }
    });

    setVital('health', 100);
    setVital('armor', 0);
    setVital('hunger', 100);
    setVital('thirst', 100);
})();
