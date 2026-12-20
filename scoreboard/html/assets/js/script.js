(() => {
    'use strict';
    const board = document.getElementById('scoreboard');
    const sessionStart = Date.now();
    const count = value => Math.max(0, Math.floor(Number(value) || 0));
    const text = (tag, className, value) => {
        const element = document.createElement(tag);
        if (className) element.className = className;
        element.textContent = value;
        return element;
    };
    const title = name => String(name).replace(/[_-]+/g, ' ').replace(/\b\w/g, letter => letter.toUpperCase());

    function updateLists(factions, police, requirements, labels) {
        const factionList = document.getElementById('faction-list');
        factionList.replaceChildren();
        (Array.isArray(factions) ? factions : []).forEach(faction => {
            const online = count(faction.count);
            const row = text('div', 'service' + (online ? ' active' : ''), '');
            row.append(text('span', 'service-icon', faction.kind === 'gang' ? '◆' : '✦'));
            const details = text('div', 'service-details', '');
            details.append(text('span', 'service-name', faction.label || title(faction.name || 'Unknown')),
                text('small', 'service-type', faction.kind === 'gang' ? 'GANG' : 'SERVICE / JOB'));
            row.append(details, text('span', 'service-count', String(online)), text('span', 'status', online ? 'Online' : 'Offline'));
            factionList.append(row);
        });
        if (!factionList.children.length) factionList.append(text('p', 'empty', 'No factions configured.'));

        const activityList = document.getElementById('activity-list');
        activityList.replaceChildren();
        requirements = requirements || {};
        labels = labels || {};
        Object.keys(requirements).forEach(id => {
            const required = count(requirements[id]);
            const met = count(police) >= required;
            const row = text('div', 'activity' + (met ? ' active' : ''), '');
            const details = text('div', '', '');
            details.append(text('strong', '', labels[id] || title(id)), text('small', '', `${required} police required`));
            row.append(text('span', 'activity-icon', '◇'), details, text('span', 'status', met ? 'Met' : 'Waiting'));
            activityList.append(row);
        });
        if (!activityList.children.length) activityList.append(text('p', 'empty', 'No robberies configured.'));
    }

    function updateTime() {
        const minutes = Math.max(0, Math.floor((Date.now() - sessionStart) / 60000));
        document.getElementById('playtime').textContent = String(Math.floor(minutes / 60)).padStart(2, '0') + ':' + String(minutes % 60).padStart(2, '0');
    }
    function close() {
        if (!board.classList.contains('open')) return;
        fetch(`https://${GetParentResourceName()}/close`, {method: 'POST', headers: {'Content-Type': 'application/json'}, body: '{}'}).catch(() => {});
    }
    document.getElementById('close').addEventListener('click', close);
    document.addEventListener('keydown', event => {
        if (event.key === 'Escape' || event.key === 'F10') {
            event.preventDefault();
            close();
        }
    });
    window.addEventListener('message', event => {
        const data = event.data || {};
        if (data.type === 'toggle') {
            board.classList.toggle('open', !!data.action);
            board.setAttribute('aria-hidden', data.action ? 'false' : 'true');
        } else if (data.type === 'updateInfo' && data.data) {
            document.getElementById('players').textContent = count(data.data.players);
            document.getElementById('admins').textContent = count(data.data.admins);
        } else if (data.type === 'updatePlayerJobs') {
            updateLists(data.factions, data.police, data.requirements, data.robberyLabels);
        }
    });
    updateTime();
    setInterval(updateTime, 60000);
})();
