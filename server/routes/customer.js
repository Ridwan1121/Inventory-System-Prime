const express = require('express');
const router = express.Router();
const db = require('../models/database');
const { authenticateToken, requireTenant } = require('../middleware/auth');

router.get('/dashboard', authenticateToken, requireTenant, (req, res) => {
    const stats = {};
    db.get('SELECT COUNT(*) as total FROM products WHERE tenant_id=?', [req.user.id], (err, r1) => {
        stats.totalProducts = r1?.total || 0;
        db.get('SELECT COUNT(*) as total FROM sales WHERE tenant_id=?', [req.user.id], (err, r2) => {
            stats.totalSales = r2?.total || 0;
            res.json(stats);
        });
    });
});

router.get('/whatsapp', authenticateToken, (req, res) => {
    res.json({ whatsapp_url: `https://wa.me/${process.env.WHATSAPP_NUMBER || '252634008040'}`, whatsapp_number: process.env.WHATSAPP_NUMBER });
});

// PRIME-CUSTOMERS-CRUD
router.get('/', authenticateToken, requireTenant, (req, res) => {
    db.all('SELECT * FROM customers WHERE tenant_id = ? ORDER BY created_at DESC', [req.user.id], (err, rows) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json(rows);
    });
});

router.post('/', authenticateToken, requireTenant, (req, res) => {
    const { name, email, phone, address, city, country, tax_id } = req.body;
    if (!name) return res.status(400).json({ error: 'Magaca macmiilka waa loo baahan yahay!' });
    db.run('INSERT INTO customers (tenant_id, name, email, phone, address, city, country, tax_id) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        [req.user.id, name, email || '', phone || '', address || '', city || '', country || '', tax_id || ''],
        function(err) {
            if (err) return res.status(500).json({ error: err.message });
            res.status(201).json({ message: 'Macmiilka waa la daray!', id: this.lastID });
        });
});

router.put('/:id', authenticateToken, requireTenant, (req, res) => {
    const { name, email, phone } = req.body;
    db.run('UPDATE customers SET name=?, email=?, phone=? WHERE id=? AND tenant_id=?',
        [name, email || '', phone || '', req.params.id, req.user.id],
        function(err) {
            if (err) return res.status(500).json({ error: err.message });
            if (this.changes === 0) return res.status(404).json({ error: 'Macmiilka lama helin!' });
            res.json({ message: 'Macmiilka waa la cusboonaysiiyay!' });
        });
});

router.delete('/:id', authenticateToken, requireTenant, (req, res) => {
    db.run('DELETE FROM customers WHERE id=? AND tenant_id=?', [req.params.id, req.user.id], function(err) {
        if (err) return res.status(500).json({ error: err.message });
        if (this.changes === 0) return res.status(404).json({ error: 'Macmiilka lama helin!' });
        res.json({ message: 'Macmiilka waa la tirtiray!' });
    });
});
module.exports = router;
