(() => {
    'use strict';
    const byId = id => document.getElementById(id);
    const shop = byId('shop');
    let shopNumber = 0;
    let inventory = [];
    const endpoint = name => `https://${GetParentResourceName()}/${name}`;
    const post = (name, body) => fetch(endpoint(name), {method: 'POST', headers: {'Content-Type': 'application/json'}, body: JSON.stringify(body)});
    const element = (tag, className, value) => {
        const node = document.createElement(tag);
        node.className = className;
        if (value !== undefined) node.textContent = value;
        return node;
    };

    function render() {
        const list = byId('items');
        const query = byId('search').value.trim().toLocaleLowerCase();
        const filtered = inventory.filter(item => String(item.label || item.name || '').toLocaleLowerCase().includes(query));
        list.replaceChildren();
        byId('item-count').textContent = `${filtered.length} ${filtered.length === 1 ? 'item' : 'items'}`;
        filtered.forEach(item => {
            const row = element('div', 'item');
            const icon = element('div', 'item-icon');
            const image = document.createElement('img');
            image.alt = '';
            image.src = `nui://esx_inventoryhud/html/img/items/${encodeURIComponent(String(item.name))}.png`;
            image.addEventListener('error', () => { icon.textContent = String(item.label || item.name || '?').charAt(0).toUpperCase(); });
            icon.append(image);
            const info = element('div', 'item-info');
            info.append(element('div', 'item-name', item.label || item.name), element('div', 'item-price', '$' + (Number(item.price) || 0).toLocaleString()));
            const button = element('button', 'buy', 'Buy 1');
            button.type = 'button';
            button.setAttribute('aria-label', `Buy one ${item.label || item.name}`);
            button.addEventListener('click', () => {
                button.disabled = true;
                post('purchase', {name: item.name, count: 1, shop: shopNumber})
                    .catch(() => {})
                    .finally(() => { button.disabled = false; });
            });
            row.append(icon, info, button);
            list.append(row);
        });
        if (!filtered.length) list.append(element('div', 'empty', query ? 'No items found.' : 'No items available.'));
    }
    function close() {
        if (shop.classList.contains('hidden')) return;
        shop.classList.add('hidden');
        shop.setAttribute('aria-hidden', 'true');
        post('close', {}).catch(() => {});
    }
    byId('close').addEventListener('click', close);
    byId('exit').addEventListener('click', close);
    byId('search').addEventListener('input', render);
    document.addEventListener('keydown', event => {
        if (event.key === 'Escape' && !shop.classList.contains('hidden')) { event.preventDefault(); close(); }
    });
    window.addEventListener('message', event => {
        const message = event.data || {};
        if (message.type !== 'open' || !message.data) return;
        shopNumber = Number(message.data.shop) || 0;
        inventory = Array.isArray(message.data.inventory) ? message.data.inventory.slice() : [];
        inventory.sort((a, b) => String(a.label || a.name).localeCompare(String(b.label || b.name)));
        byId('shop-title').textContent = shopNumber === 0 ? 'Shop supplies' : `Shop #${shopNumber}`;
        byId('search').value = '';
        render();
        shop.classList.remove('hidden');
        shop.setAttribute('aria-hidden', 'false');
    });
})();
