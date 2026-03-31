const express = require('express');
const sqlite3 = require('sqlite3').verbose();
const cors = require('cors');

const app = express();
app.use(express.json());
app.use(cors());

// Initialize SQLite Database
const db = new sqlite3.Database('./kopi.db', (err) => {
    if (err) {
        console.error("Failed to connect to SQLite DB:", err.message);
    } else {
        console.log("Connected to the SQLite database.");
        // Create table if it doesn't exist
        db.run(`CREATE TABLE IF NOT EXISTS orders (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            customer_name TEXT NOT NULL,
            coffee_type TEXT NOT NULL,
            quantity INTEGER NOT NULL,
            notes TEXT,
            status TEXT NOT NULL
        )`);
    }
});

// REST ENDPOINTS

// 0. Root endpoint
app.get('/', (req, res) => {
    res.send('☕ Pesan Kopi API is running! Access endpoints at /api/orders');
});

// 1. GET all orders
app.get('/api/orders', (req, res) => {
    db.all("SELECT * FROM orders ORDER BY id DESC", [], (err, rows) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json(rows);
    });
});

// 2. GET order by id
app.get('/api/orders/:id', (req, res) => {
    db.get("SELECT * FROM orders WHERE id = ?", [req.params.id], (err, row) => {
        if (err) return res.status(500).json({ error: err.message });
        if (!row) return res.status(404).json({ error: "Order not found" });
        res.json(row);
    });
});

// 3. POST new order
app.post('/api/orders', (req, res) => {
    const { customer_name, coffee_type, quantity, notes, status } = req.body;
    const initialStatus = status || 'Pending';
    
    db.run(
        `INSERT INTO orders (customer_name, coffee_type, quantity, notes, status) VALUES (?, ?, ?, ?, ?)`,
        [customer_name, coffee_type, quantity, notes, initialStatus],
        function (err) {
            if (err) return res.status(500).json({ error: err.message });
            res.status(201).json({ 
                id: this.lastID, 
                customer_name, 
                coffee_type, 
                quantity, 
                notes, 
                status: initialStatus 
            });
        }
    );
});

// 4. PUT update order
app.put('/api/orders/:id', (req, res) => {
    const { customer_name, coffee_type, quantity, notes, status } = req.body;
    db.run(
        `UPDATE orders SET customer_name = ?, coffee_type = ?, quantity = ?, notes = ?, status = ? WHERE id = ?`,
        [customer_name, coffee_type, quantity, notes, status, req.params.id],
        function (err) {
            if (err) return res.status(500).json({ error: err.message });
            if (this.changes === 0) return res.status(404).json({ error: "Order not found" });
            res.json({ message: "Order updated successfully" });
        }
    );
});

// 5. DELETE order
app.delete('/api/orders/:id', (req, res) => {
    db.run(
        `DELETE FROM orders WHERE id = ?`,
        [req.params.id],
        function (err) {
            if (err) return res.status(500).json({ error: err.message });
            if (this.changes === 0) return res.status(404).json({ error: "Order not found" });
            res.json({ message: "Order deleted successfully" });
        }
    );
});

// START SERVER
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
    console.log(`Server is running on port ${PORT}`);
});
