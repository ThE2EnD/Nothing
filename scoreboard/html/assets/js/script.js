(() => {
    'use strict';
    const board = document.getElementById('scoreboard');
    const sessionStart = Date.now();
    const defaults = {shop: 2, jewelry: 4, life: 8, cbank: 8, bank: 6, car: 2};
    const count = value => Math.max(0, Math.floor(Number(value) || 0));

    function updateJobs(jobs, requirements) {
        jobs = jobs || {};
        requirements = Object.assign({}, defaults, requirements || {});
        document.querySelectorAll('[data-job]').forEach(row => {
            const online = count(jobs[row.dataset.job]);
            row.classList.toggle('active', online > 0);
            row.querySelector('.service-count').textContent = online;
            row.querySelector('.status').textContent = online > 0 ? 'Online' : 'Offline';
        });
        const police = count(jobs.police);
        document.querySelectorAll('[data-activity]').forEach(row => {
            const required = count(requirements[row.dataset.activity]);
            const met = police >= required;
            row.classList.toggle('active', met);
            row.querySelector('small').textContent = `${required} police required`;
            row.querySelector('.status').textContent = met ? 'Met' : 'Waiting';
        });
    }

    function updateTime() {
        const minutes = Math.max(0, Math.floor((Date.now() - sessionStart) / 60000));
        document.getElementById('playtime').textContent = String(Math.floor(minutes / 60)).padStart(2, '0') + ':' + String(minutes % 60).padStart(2, '0');
    }

    window.addEventListener('message', event => {
        const data = event.data || {};
        if (data.type === 'toggle') {
            board.classList.toggle('open', !!data.action);
            board.setAttribute('aria-hidden', data.action ? 'false' : 'true');
        } else if (data.type === 'updateInfo' && data.data) {
            document.getElementById('players').textContent = count(data.data.players);
            document.getElementById('admins').textContent = count(data.data.admins);
        } else if (data.type === 'updatePlayerJobs') {
            updateJobs(data.jobs, data.requirements);
        }
    });
    updateJobs({}, defaults);
    updateTime();
    setInterval(updateTime, 60000);
})();
