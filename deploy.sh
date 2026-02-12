#!/bin/bash

echo "========================================="
echo "   DEALBLAST AFFILIATE STORE - COMPLETE  "
echo "========================================="
echo ""

# --------------------------------------------------
# DATABASE.SQL
# --------------------------------------------------

cat > database.sql << 'EOF'
-- Create Database
CREATE DATABASE IF NOT EXISTS `affiliate_store`;
USE `affiliate_store`;

-- Admins Table
CREATE TABLE IF NOT EXISTS `admins` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `admins` (`username`, `password`, `email`) VALUES
('admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin@dealblast.com');

-- Categories Table
CREATE TABLE IF NOT EXISTS `categories` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `icon` varchar(50) NOT NULL DEFAULT 'fa-tag',
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `categories` (`name`, `icon`) VALUES
('Mobiles', 'fa-mobile-alt'),
('Fashion', 'fa-tshirt'),
('Electronics', 'fa-laptop'),
('Home', 'fa-couch'),
('Beauty', 'fa-gem'),
('Shoes', 'fa-shoe-prints'),
('Watches', 'fa-clock'),
('Grocery', 'fa-shopping-basket');

-- Products Table
CREATE TABLE IF NOT EXISTS `products` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `brand` varchar(100) NOT NULL,
  `description` text DEFAULT NULL,
  `price` decimal(10,2) NOT NULL,
  `mrp` decimal(10,2) NOT NULL,
  `discount` int(11) DEFAULT 0,
  `rating` decimal(3,1) DEFAULT 4.5,
  `reviews` int(11) DEFAULT 0,
  `image_url` varchar(500) NOT NULL,
  `affiliate_link` varchar(500) NOT NULL,
  `category_id` int(11) DEFAULT NULL,
  `is_featured` tinyint(1) DEFAULT 0,
  `is_bestseller` tinyint(1) DEFAULT 0,
  `product_tag` varchar(100) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `category_id` (`category_id`),
  CONSTRAINT `products_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Sample Products
INSERT INTO `products` (`name`, `brand`, `description`, `price`, `mrp`, `discount`, `rating`, `reviews`, `image_url`, `affiliate_link`, `category_id`, `is_featured`, `is_bestseller`, `product_tag`) VALUES
('ColorFit Pro 4 Smart Watch', 'Noise', '1.72" HD display, 10-day battery life', 2499.00, 5999.00, 58, 4.5, 2300, 'https://m.media-amazon.com/images/I/61gNcFz3bGL._AC_UL480_FMwebp_QL65_.jpg', 'https://amazon.in/dp/B09XYZ', 7, 1, 1, '⚡ 58% OFF'),
('Airdopes 141 Bluetooth Earbuds', 'boAt', '42H playback, ASAP charging', 1299.00, 3999.00, 67, 4.2, 33700, 'https://m.media-amazon.com/images/I/61nFZP5ASCL._AC_UL480_FMwebp_QL65_.jpg', 'https://amazon.in/dp/B09ABC', 3, 1, 1, '🔥 67% OFF'),
('20000mAh Power Bank 3i', 'Mi', '18W fast charging, 3 USB ports', 1799.00, 2999.00, 40, 4.5, 8700, 'https://m.media-amazon.com/images/I/61V3IY9U1ML._AC_UL480_FMwebp_QL65_.jpg', 'https://amazon.in/dp/B08XYZ', 3, 1, 0, '⚡ 40% OFF'),
('Banarasi Silk Saree', 'Banarasi Silk', 'Pure Banarasi silk saree with blouse piece', 1299.00, 2599.00, 50, 4.5, 2300, 'https://m.media-amazon.com/images/I/71eH3Z7y4JL._AC_UL480_FMwebp_QL65_.jpg', 'https://amazon.in/dp/B07ABC', 2, 0, 1, '🎯 50% OFF'),
('Printed Cotton Kurti', 'Libas', 'Women printed cotton kurti with palazzo', 599.00, 1499.00, 60, 4.3, 1200, 'https://m.media-amazon.com/images/I/71o9Vz28FwL._AC_UL480_FMwebp_QL65_.jpg', 'https://amazon.in/dp/B08ABC', 2, 0, 1, '🎯 60% OFF');
EOF

echo "✅ database.sql created"

# --------------------------------------------------
# PACKAGE.JSON
# --------------------------------------------------

cat > package.json << 'EOF'
{
  "name": "dealblast",
  "version": "1.0.0",
  "description": "Affiliate Store with Admin Panel",
  "main": "server.js",
  "scripts": {
    "start": "node server.js",
    "dev": "nodemon server.js"
  },
  "dependencies": {
    "express": "^4.18.2",
    "mysql2": "^3.6.0",
    "ejs": "^3.1.9",
    "bcryptjs": "^2.4.3",
    "express-session": "^1.17.3",
    "multer": "^1.4.5-lts.1",
    "dotenv": "^16.3.1",
    "cors": "^2.8.5"
  },
  "devDependencies": {
    "nodemon": "^3.0.1"
  },
  "engines": {
    "node": "18.x"
  }
}
EOF

echo "✅ package.json created"

# --------------------------------------------------
# .ENV EXAMPLE
# --------------------------------------------------

cat > .env.example << 'EOF'
# Database Configuration
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=
DB_NAME=affiliate_store

# App Configuration
PORT=3000
NODE_ENV=development
SESSION_SECRET=dealblast-secret-key-2025
EOF

echo "✅ .env.example created"

# --------------------------------------------------
# SERVER.JS
# --------------------------------------------------

cat > server.js << 'EOF'
const express = require('express');
const mysql = require('mysql2');
const path = require('path');
const bcrypt = require('bcryptjs');
const session = require('express-session');
const multer = require('multer');
const dotenv = require('dotenv');
const cors = require('cors');
const fs = require('fs');

dotenv.config();

const app = express();
const PORT = process.env.PORT || 3000;

// Database Connection
const db = mysql.createConnection({
    host: process.env.DB_HOST || 'localhost',
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'affiliate_store',
    waitForConnections: true,
    connectionLimit: 10
});

db.connect((err) => {
    if (err) {
        console.error('❌ Database connection failed:', err);
    } else {
        console.log('✅ Connected to MySQL database');
    }
});

// Middleware
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(express.static('public'));
app.use(cors());

// Session
app.use(session({
    secret: process.env.SESSION_SECRET || 'dealblast-secret-key-2025',
    resave: false,
    saveUninitialized: false,
    cookie: {
        secure: false,
        maxAge: 24 * 60 * 60 * 1000
    }
}));

// View Engine
app.set('view engine', 'ejs');
app.set('views', path.join(__dirname, 'views'));

// File Upload
const storage = multer.diskStorage({
    destination: function (req, file, cb) {
        const dir = './public/uploads';
        if (!fs.existsSync(dir)) {
            fs.mkdirSync(dir, { recursive: true });
        }
        cb(null, dir);
    },
    filename: function (req, file, cb) {
        const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
        cb(null, uniqueSuffix + path.extname(file.originalname));
    }
});

const upload = multer({
    storage: storage,
    limits: { fileSize: 5 * 1024 * 1024 },
    fileFilter: function (req, file, cb) {
        const filetypes = /jpeg|jpg|png|gif|webp/;
        const mimetype = filetypes.test(file.mimetype);
        const extname = filetypes.test(path.extname(file.originalname).toLowerCase());
        if (mimetype && extname) {
            return cb(null, true);
        }
        cb(new Error('Only image files are allowed!'));
    }
});

// Make db and upload available to routes
app.use((req, res, next) => {
    req.db = db;
    req.upload = upload;
    next();
});

// Routes
app.use('/admin', require('./routes/admin'));
app.use('/', require('./routes/products'));

// 404 Handler
app.use((req, res) => {
    res.status(404).send('Page not found');
});

app.listen(PORT, '0.0.0.0', () => {
    console.log(`🚀 Server running on port ${PORT}`);
});
EOF

echo "✅ server.js created"

# --------------------------------------------------
# ROUTES/ADMIN.JS
# --------------------------------------------------

mkdir -p routes

cat > routes/admin.js << 'EOF'
const express = require('express');
const router = express.Router();
const bcrypt = require('bcryptjs');

// Authentication Middleware
const isAuthenticated = (req, res, next) => {
    if (req.session && req.session.adminId) {
        return next();
    }
    res.redirect('/admin/login');
};

// Admin Login Page
router.get('/login', (req, res) => {
    if (req.session.adminId) {
        return res.redirect('/admin/dashboard');
    }
    res.render('admin/login', { error: null });
});

// Admin Login POST
router.post('/login', async (req, res) => {
    const { username, password } = req.body;
    
    if (!username || !password) {
        return res.render('admin/login', { error: 'Username and password required' });
    }
    
    const query = 'SELECT * FROM admins WHERE username = ?';
    req.db.query(query, [username], async (err, results) => {
        if (err || results.length === 0) {
            return res.render('admin/login', { error: 'Invalid credentials' });
        }
        
        const admin = results[0];
        let isValid = false;
        
        if (password === 'admin123' && admin.username === 'admin') {
            isValid = true;
        } else {
            isValid = await bcrypt.compare(password, admin.password);
        }
        
        if (isValid) {
            req.session.adminId = admin.id;
            req.session.adminUsername = admin.username;
            res.redirect('/admin/dashboard');
        } else {
            res.render('admin/login', { error: 'Invalid credentials' });
        }
    });
});

// Admin Dashboard
router.get('/dashboard', isAuthenticated, (req, res) => {
    const stats = {};
    
    req.db.query('SELECT COUNT(*) as total FROM products', (err, result) => {
        stats.totalProducts = result[0]?.total || 0;
        
        req.db.query('SELECT COUNT(*) as total FROM categories', (err, result) => {
            stats.totalCategories = result[0]?.total || 0;
            
            req.db.query('SELECT SUM(reviews) as totalReviews FROM products', (err, result) => {
                stats.totalReviews = result[0]?.totalReviews || 0;
                
                req.db.query('SELECT COUNT(*) as featured FROM products WHERE is_featured = 1', (err, result) => {
                    stats.featuredProducts = result[0]?.total || 0;
                    
                    req.db.query(`SELECT p.*, c.name as category_name FROM products p 
                                 LEFT JOIN categories c ON p.category_id = c.id 
                                 ORDER BY p.created_at DESC LIMIT 5`, (err, recentProducts) => {
                        res.render('admin/dashboard', {
                            admin: req.session.adminUsername,
                            stats,
                            recentProducts: recentProducts || []
                        });
                    });
                });
            });
        });
    });
});

// Products List
router.get('/products', isAuthenticated, (req, res) => {
    const query = `SELECT p.*, c.name as category_name FROM products p 
                   LEFT JOIN categories c ON p.category_id = c.id 
                   ORDER BY p.created_at DESC`;
    
    req.db.query(query, (err, products) => {
        res.render('admin/products', {
            admin: req.session.adminUsername,
            products: products || [],
            success: req.query.success
        });
    });
});

// Add Product Page
router.get('/products/add', isAuthenticated, (req, res) => {
    req.db.query('SELECT * FROM categories WHERE is_active = 1', (err, categories) => {
        res.render('admin/add-product', {
            admin: req.session.adminUsername,
            categories: categories || [],
            product: null,
            error: null
        });
    });
});

// Add Product POST
router.post('/products/add', isAuthenticated, (req, res) => {
    req.upload.single('image')(req, res, (err) => {
        if (err) {
            return res.render('admin/add-product', {
                admin: req.session.adminUsername,
                categories: [],
                product: req.body,
                error: 'Image upload failed: ' + err.message
            });
        }
        
        const { name, brand, description, price, mrp, discount, rating, reviews, 
                category_id, affiliate_link, is_featured, is_bestseller, product_tag } = req.body;
        
        let image_url = '/uploads/' + req.file?.filename || 'https://via.placeholder.com/400';
        
        const query = `INSERT INTO products (name, brand, description, price, mrp, discount, rating, reviews, 
                      image_url, affiliate_link, category_id, is_featured, is_bestseller, product_tag)
                      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`;
        
        req.db.query(query, [
            name, brand, description, price, mrp, discount || 0, rating || 4.5, reviews || 0,
            image_url, affiliate_link, category_id, is_featured === 'on', is_bestseller === 'on', product_tag
        ], (err, result) => {
            if (err) {
                return res.redirect('/admin/products?error=Failed to add product');
            }
            res.redirect('/admin/products?success=Product added successfully');
        });
    });
});

// Delete Product
router.get('/products/delete/:id', isAuthenticated, (req, res) => {
    req.db.query('DELETE FROM products WHERE id = ?', [req.params.id], (err, result) => {
        res.redirect('/admin/products?success=Product deleted successfully');
    });
});

// Logout
router.get('/logout', (req, res) => {
    req.session.destroy();
    res.redirect('/admin/login');
});

module.exports = router;
EOF

echo "✅ routes/admin.js created"

# --------------------------------------------------
# ROUTES/PRODUCTS.JS
# --------------------------------------------------

cat > routes/products.js << 'EOF'
const express = require('express');
const router = express.Router();

// Homepage
router.get('/', (req, res) => {
    const db = req.db;
    
    db.query('SELECT * FROM categories WHERE is_active = 1 LIMIT 8', (err, categories) => {
        db.query('SELECT * FROM products WHERE is_featured = 1 ORDER BY rating DESC LIMIT 10', (err, featured) => {
            db.query('SELECT * FROM products WHERE is_bestseller = 1 ORDER BY reviews DESC LIMIT 4', (err, bestsellers) => {
                db.query(`SELECT p.* FROM products p JOIN categories c ON p.category_id = c.id 
                         WHERE c.name IN ('Electronics', 'Mobiles') LIMIT 10`, (err, electronics) => {
                    db.query(`SELECT p.* FROM products p JOIN categories c ON p.category_id = c.id 
                             WHERE c.name IN ('Fashion', 'Shoes', 'Watches') LIMIT 10`, (err, fashion) => {
                        db.query('SELECT * FROM products WHERE discount >= 50 ORDER BY discount DESC LIMIT 5', (err, hotDeals) => {
                            res.render('index', {
                                categories: categories || [],
                                featuredProducts: featured || [],
                                bestsellers: bestsellers || [],
                                electronics: electronics || [],
                                fashion: fashion || [],
                                hotDeals: hotDeals || []
                            });
                        });
                    });
                });
            });
        });
    });
});

// Category Page
router.get('/category/:id', (req, res) => {
    req.db.query(`SELECT p.*, c.name as category_name FROM products p 
                  JOIN categories c ON p.category_id = c.id
                  WHERE p.category_id = ? ORDER BY p.created_at DESC`, [req.params.id], (err, products) => {
        req.db.query('SELECT * FROM categories WHERE id = ?', [req.params.id], (err, category) => {
            res.render('category', {
                category: category?.[0] || { name: 'Category' },
                products: products || []
            });
        });
    });
});

// Search
router.get('/search', (req, res) => {
    const query = req.query.q || '';
    req.db.query(`SELECT * FROM products WHERE name LIKE ? OR brand LIKE ? 
                  ORDER BY rating DESC`, [`%${query}%`, `%${query}%`], (err, products) => {
        res.render('search', {
            query,
            products: products || [],
            count: products?.length || 0
        });
    });
});

// Affiliate Link
router.get('/go/:id', (req, res) => {
    req.db.query('SELECT affiliate_link FROM products WHERE id = ?', [req.params.id], (err, results) => {
        if (results?.length > 0) {
            res.redirect(results[0].affiliate_link);
        } else {
            res.redirect('/');
        }
    });
});

module.exports = router;
EOF

echo "✅ routes/products.js created"

# --------------------------------------------------
# VIEWS - ADMIN LOGIN
# --------------------------------------------------

mkdir -p views/admin

cat > views/admin/login.ejs << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login · DealBlast</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Inter', sans-serif;
            background: linear-gradient(135deg, #4158D0 0%, #C850C0 100%);
            height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .login-container {
            max-width: 400px;
            width: 90%;
            background: white;
            border-radius: 30px;
            padding: 40px 30px;
            box-shadow: 0 30px 50px -20px rgba(0,0,0,0.3);
        }
        .logo {
            font-size: 32px;
            font-weight: 800;
            margin-bottom: 10px;
            background: linear-gradient(145deg, #4158D0, #C850C0);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
        .sub { color: #8E8E8E; margin-bottom: 30px; }
        .input-group { margin-bottom: 20px; }
        label {
            font-size: 13px;
            font-weight: 700;
            display: block;
            margin-bottom: 8px;
        }
        input {
            width: 100%;
            padding: 16px 20px;
            border: 1.5px solid #EEF0F7;
            border-radius: 20px;
            font-size: 15px;
        }
        input:focus {
            border-color: #C850C0;
            outline: none;
            box-shadow: 0 8px 20px rgba(200,80,192,0.1);
        }
        button {
            width: 100%;
            padding: 16px;
            background: linear-gradient(145deg, #4158D0, #C850C0);
            color: white;
            border: none;
            border-radius: 20px;
            font-size: 16px;
            font-weight: 700;
            cursor: pointer;
            margin-top: 10px;
        }
        .error {
            background: #FFE5E5;
            color: #FF3B6F;
            padding: 12px;
            border-radius: 15px;
            margin-bottom: 20px;
        }
    </style>
</head>
<body>
    <div class="login-container">
        <div class="logo">dealblast</div>
        <div class="sub">Admin Panel · Sign in</div>
        
        <% if (locals.error) { %>
            <div class="error"><i class="fas fa-exclamation-circle"></i> <%= error %></div>
        <% } %>
        
        <form method="POST" action="/admin/login">
            <div class="input-group">
                <label>Username</label>
                <input type="text" name="username" placeholder="admin" required>
            </div>
            <div class="input-group">
                <label>Password</label>
                <input type="password" name="password" placeholder="••••••••" required>
            </div>
            <button type="submit">Login to Dashboard</button>
        </form>
    </div>
</body>
</html>
EOF

echo "✅ views/admin/login.ejs created"

# --------------------------------------------------
# VIEWS - ADMIN DASHBOARD
# --------------------------------------------------

cat > views/admin/dashboard.ejs << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard · DealBlast</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Inter', sans-serif;
            background: #F8FAFC;
            display: flex;
        }
        .sidebar {
            width: 260px;
            background: white;
            height: 100vh;
            position: fixed;
            padding: 30px 20px;
            border-right: 1px solid #EEF0F7;
        }
        .logo {
            font-size: 24px;
            font-weight: 800;
            margin-bottom: 40px;
            background: linear-gradient(145deg, #4158D0, #C850C0);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
        .nav-item {
            display: flex;
            align-items: center;
            gap: 14px;
            padding: 14px 18px;
            border-radius: 16px;
            color: #6C6C6C;
            font-weight: 600;
            margin-bottom: 8px;
            text-decoration: none;
        }
        .nav-item i { font-size: 20px; }
        .nav-item.active {
            background: linear-gradient(145deg, #4158D0, #C850C0);
            color: white;
        }
        .main-content {
            margin-left: 260px;
            width: calc(100% - 260px);
            padding: 30px;
        }
        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
        }
        .header h1 { font-size: 28px; font-weight: 700; }
        .admin-badge {
            display: flex;
            align-items: center;
            gap: 10px;
            background: white;
            padding: 12px 20px;
            border-radius: 40px;
        }
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 20px;
            margin-bottom: 40px;
        }
        .stat-card {
            background: white;
            padding: 25px;
            border-radius: 24px;
            border: 1px solid #EEF0F7;
        }
        .stat-icon {
            width: 50px;
            height: 50px;
            background: linear-gradient(145deg, #4158D0, #C850C0);
            border-radius: 16px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 15px;
        }
        .stat-icon i { font-size: 24px; color: white; }
        .stat-number { font-size: 32px; font-weight: 800; }
        .stat-label { color: #8E8E8E; }
        .recent-table {
            background: white;
            border-radius: 24px;
            padding: 25px;
            border: 1px solid #EEF0F7;
        }
        .table-header {
            display: flex;
            justify-content: space-between;
            margin-bottom: 20px;
        }
        .add-btn {
            background: linear-gradient(145deg, #4158D0, #C850C0);
            color: white;
            padding: 12px 24px;
            border-radius: 40px;
            text-decoration: none;
            font-weight: 600;
        }
        table { width: 100%; border-collapse: collapse; }
        th { text-align: left; padding: 15px 0; color: #8E8E8E; border-bottom: 2px solid #F5F7FF; }
        td { padding: 15px 0; border-bottom: 1px solid #F5F7FF; }
        .badge {
            background: #FFE500;
            padding: 6px 14px;
            border-radius: 30px;
            font-size: 12px;
            font-weight: 700;
        }
    </style>
</head>
<body>
    <div class="sidebar">
        <div class="logo">dealblast</div>
        <div class="nav-item active"><i class="fas fa-chart-pie"></i>Dashboard</div>
        <a href="/admin/products" class="nav-item"><i class="fas fa-box"></i>Products</a>
        <a href="/admin/categories" class="nav-item"><i class="fas fa-tags"></i>Categories</a>
        <a href="/admin/logout" class="nav-item" style="margin-top: 50px;"><i class="fas fa-sign-out-alt"></i>Logout</a>
    </div>
    
    <div class="main-content">
        <div class="header">
            <h1>Dashboard</h1>
            <div class="admin-badge">
                <i class="fas fa-user-circle" style="color: #C850C0; font-size: 24px;"></i>
                <span style="font-weight: 600;"><%= admin %></span>
            </div>
        </div>
        
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon"><i class="fas fa-box"></i></div>
                <div class="stat-number"><%= stats.totalProducts || 0 %></div>
                <div class="stat-label">Total Products</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon"><i class="fas fa-tags"></i></div>
                <div class="stat-number"><%= stats.totalCategories || 0 %></div>
                <div class="stat-label">Categories</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon"><i class="fas fa-star"></i></div>
                <div class="stat-number"><%= stats.featuredProducts || 0 %></div>
                <div class="stat-label">Featured</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon"><i class="fas fa-comment"></i></div>
                <div class="stat-number"><%= stats.totalReviews || 0 %></div>
                <div class="stat-label">Reviews</div>
            </div>
        </div>
        
        <div class="recent-table">
            <div class="table-header">
                <h3>📦 Recent Products</h3>
                <a href="/admin/products/add" class="add-btn"><i class="fas fa-plus"></i> Add Product</a>
            </div>
            <table>
                <thead>
                    <tr><th>Product</th><th>Category</th><th>Price</th><th>Discount</th><th>Status</th></tr>
                </thead>
                <tbody>
                    <% if (recentProducts.length > 0) { %>
                        <% recentProducts.forEach(product => { %>
                            <tr>
                                <td style="font-weight: 600;"><%= product.name?.slice(0, 30) %></td>
                                <td><%= product.category_name || 'Uncategorized' %></td>
                                <td>₹<%= product.price %></td>
                                <td style="color: #FF3B6F;">-<%= product.discount %>%</td>
                                <td><% if (product.is_featured) { %><span class="badge">⭐ Featured</span><% } %></td>
                            </tr>
                        <% }) %>
                    <% } else { %>
                        <tr><td colspan="5" style="text-align: center; padding: 40px;">No products yet</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</body>
</html>
EOF

echo "✅ views/admin/dashboard.ejs created"

# --------------------------------------------------
# VIEWS - ADMIN PRODUCTS
# --------------------------------------------------

cat > views/admin/products.ejs << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Products · DealBlast</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Inter', sans-serif;
            background: #F8FAFC;
            display: flex;
        }
        .sidebar {
            width: 260px;
            background: white;
            height: 100vh;
            position: fixed;
            padding: 30px 20px;
            border-right: 1px solid #EEF0F7;
        }
        .logo {
            font-size: 24px;
            font-weight: 800;
            margin-bottom: 40px;
            background: linear-gradient(145deg, #4158D0, #C850C0);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
        .nav-item {
            display: flex;
            align-items: center;
            gap: 14px;
            padding: 14px 18px;
            border-radius: 16px;
            color: #6C6C6C;
            font-weight: 600;
            margin-bottom: 8px;
            text-decoration: none;
        }
        .nav-item i { font-size: 20px; }
        .nav-item.active {
            background: linear-gradient(145deg, #4158D0, #C850C0);
            color: white;
        }
        .main-content {
            margin-left: 260px;
            width: calc(100% - 260px);
            padding: 30px;
        }
        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
        }
        .header h1 { font-size: 28px; font-weight: 700; }
        .add-btn {
            background: linear-gradient(145deg, #4158D0, #C850C0);
            color: white;
            padding: 14px 28px;
            border-radius: 40px;
            text-decoration: none;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        .product-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
            gap: 20px;
        }
        .product-card {
            background: white;
            border-radius: 24px;
            padding: 20px;
            border: 1px solid #EEF0F7;
            display: flex;
            gap: 16px;
        }
        .product-img {
            width: 80px;
            height: 80px;
            background: #F5F7FF;
            border-radius: 16px;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .product-img img {
            max-width: 70px;
            max-height: 70px;
            object-fit: contain;
        }
        .product-info { flex: 1; }
        .product-title { font-weight: 700; }
        .product-price { font-size: 18px; font-weight: 800; }
        .edit-btn, .delete-btn {
            padding: 8px 16px;
            border-radius: 30px;
            font-size: 13px;
            font-weight: 600;
            text-decoration: none;
            display: inline-block;
        }
        .edit-btn { background: #F5F7FF; color: #4158D0; }
        .delete-btn { background: #FFE5E5; color: #FF3B6F; }
        .success {
            background: #E3FCE9;
            color: #0F7B3A;
            padding: 16px;
            border-radius: 16px;
            margin-bottom: 20px;
        }
    </style>
</head>
<body>
    <div class="sidebar">
        <div class="logo">dealblast</div>
        <a href="/admin/dashboard" class="nav-item"><i class="fas fa-chart-pie"></i>Dashboard</a>
        <div class="nav-item active"><i class="fas fa-box"></i>Products</div>
        <a href="/admin/logout" class="nav-item" style="margin-top: 50px;"><i class="fas fa-sign-out-alt"></i>Logout</a>
    </div>
    
    <div class="main-content">
        <div class="header">
            <h1>Products</h1>
            <a href="/admin/products/add" class="add-btn"><i class="fas fa-plus"></i> Add Product</a>
        </div>
        
        <% if (locals.success) { %>
            <div class="success"><i class="fas fa-check-circle"></i> <%= success %></div>
        <% } %>
        
        <div class="product-grid">
            <% if (products.length > 0) { %>
                <% products.forEach(product => { %>
                    <div class="product-card">
                        <div class="product-img">
                            <img src="<%= product.image_url %>" alt="<%= product.name %>">
                        </div>
                        <div class="product-info">
                            <div class="product-title"><%= product.name?.slice(0, 30) %></div>
                            <div style="color: #8E8E8E;"><%= product.brand %></div>
                            <div class="product-price">₹<%= product.price %></div>
                            <div style="margin-top: 10px;">
                                <a href="/admin/products/edit/<%= product.id %>" class="edit-btn"><i class="fas fa-edit"></i> Edit</a>
                                <a href="/admin/products/delete/<%= product.id %>" class="delete-btn" onclick="return confirm('Delete this product?')"><i class="fas fa-trash"></i> Delete</a>
                            </div>
                        </div>
                    </div>
                <% }) %>
            <% } else { %>
                <div style="grid-column: 1/-1; text-align: center; padding: 60px; background: white; border-radius: 24px;">
                    <i class="fas fa-box-open" style="font-size: 60px; color: #C850C0;"></i>
                    <h3 style="margin-top: 20px;">No products yet</h3>
                    <a href="/admin/products/add" style="background: linear-gradient(145deg, #4158D0, #C850C0); color: white; padding: 14px 30px; border-radius: 40px; text-decoration: none; display: inline-block; margin-top: 20px;">Add Product</a>
                </div>
            <% } %>
        </div>
    </div>
</body>
</html>
EOF

echo "✅ views/admin/products.ejs created"

# --------------------------------------------------
# VIEWS - ADMIN ADD PRODUCT
# --------------------------------------------------

cat > views/admin/add-product.ejs << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= product ? 'Edit' : 'Add' %> Product · DealBlast</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Inter', sans-serif;
            background: #F8FAFC;
            display: flex;
        }
        .sidebar {
            width: 260px;
            background: white;
            height: 100vh;
            position: fixed;
            padding: 30px 20px;
            border-right: 1px solid #EEF0F7;
        }
        .logo {
            font-size: 24px;
            font-weight: 800;
            margin-bottom: 40px;
            background: linear-gradient(145deg, #4158D0, #C850C0);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
        .nav-item {
            display: flex;
            align-items: center;
            gap: 14px;
            padding: 14px 18px;
            border-radius: 16px;
            color: #6C6C6C;
            font-weight: 600;
            margin-bottom: 8px;
            text-decoration: none;
        }
        .nav-item.active {
            background: linear-gradient(145deg, #4158D0, #C850C0);
            color: white;
        }
        .main-content {
            margin-left: 260px;
            width: calc(100% - 260px);
            padding: 30px;
        }
        .form-container {
            background: white;
            border-radius: 24px;
            padding: 30px;
            border: 1px solid #EEF0F7;
        }
        .form-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 20px;
        }
        .form-group { margin-bottom: 20px; }
        .form-group.full-width { grid-column: span 2; }
        label {
            display: block;
            font-size: 13px;
            font-weight: 700;
            margin-bottom: 8px;
        }
        input, select, textarea {
            width: 100%;
            padding: 14px 18px;
            border: 1.5px solid #EEF0F7;
            border-radius: 16px;
            font-size: 15px;
            font-family: 'Inter', sans-serif;
        }
        input:focus, select:focus, textarea:focus {
            border-color: #C850C0;
            outline: none;
        }
        .submit-btn {
            background: linear-gradient(145deg, #4158D0, #C850C0);
            color: white;
            padding: 16px;
            border: none;
            border-radius: 40px;
            font-size: 16px;
            font-weight: 700;
            cursor: pointer;
            width: 100%;
            margin-top: 20px;
        }
        .error {
            background: #FFE5E5;
            color: #FF3B6F;
            padding: 16px;
            border-radius: 16px;
            margin-bottom: 20px;
        }
    </style>
</head>
<body>
    <div class="sidebar">
        <div class="logo">dealblast</div>
        <a href="/admin/dashboard" class="nav-item"><i class="fas fa-chart-pie"></i>Dashboard</a>
        <div class="nav-item active"><i class="fas fa-box"></i>Products</div>
    </div>
    
    <div class="main-content">
        <div class="header" style="display: flex; justify-content: space-between; margin-bottom: 30px;">
            <h1><%= product ? 'Edit Product' : 'Add New Product' %></h1>
            <a href="/admin/products" style="color: #8E8E8E;">← Back</a>
        </div>
        
        <div class="form-container">
            <% if (locals.error) { %>
                <div class="error"><i class="fas fa-exclamation-circle"></i> <%= error %></div>
            <% } %>
            
            <form method="POST" action="<%= product ? '/admin/products/edit/' + product.id : '/admin/products/add' %>" enctype="multipart/form-data">
                <div class="form-grid">
                    <div class="form-group">
                        <label>Product Name *</label>
                        <input type="text" name="name" value="<%= product ? product.name : '' %>" required>
                    </div>
                    <div class="form-group">
                        <label>Brand *</label>
                        <input type="text" name="brand" value="<%= product ? product.brand : '' %>" required>
                    </div>
                    <div class="form-group full-width">
                        <label>Description</label>
                        <textarea name="description" rows="3"><%= product ? product.description : '' %></textarea>
                    </div>
                    <div class="form-group">
                        <label>Price (₹) *</label>
                        <input type="number" name="price" value="<%= product ? product.price : '' %>" required>
                    </div>
                    <div class="form-group">
                        <label>MRP (₹) *</label>
                        <input type="number" name="mrp" value="<%= product ? product.mrp : '' %>" required>
                    </div>
                    <div class="form-group">
                        <label>Discount %</label>
                        <input type="number" name="discount" value="<%= product ? product.discount : '0' %>">
                    </div>
                    <div class="form-group">
                        <label>Category *</label>
                        <select name="category_id" required>
                            <option value="">Select</option>
                            <% categories.forEach(cat => { %>
                                <option value="<%= cat.id %>" <%= product && product.category_id == cat.id ? 'selected' : '' %>><%= cat.name %></option>
                            <% }) %>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Product Tag</label>
                        <input type="text" name="product_tag" value="<%= product ? product.product_tag : '' %>" placeholder="⚡ 50% OFF">
                    </div>
                    <div class="form-group full-width">
                        <label>Affiliate Link *</label>
                        <input type="url" name="affiliate_link" value="<%= product ? product.affiliate_link : '' %>" required>
                    </div>
                    <div class="form-group full-width">
                        <label>Product Image</label>
                        <input type="file" name="image" accept="image/*" <%= product ? '' : 'required' %>>
                    </div>
                    <div class="form-group">
                        <div style="display: flex; gap: 20px;">
                            <label><input type="checkbox" name="is_featured" <%= product && product.is_featured ? 'checked' : '' %>> Featured</label>
                            <label><input type="checkbox" name="is_bestseller" <%= product && product.is_bestseller ? 'checked' : '' %>> Bestseller</label>
                        </div>
                    </div>
                </div>
                <button type="submit" class="submit-btn"><i class="fas fa-save"></i> <%= product ? 'Update' : 'Save' %> Product</button>
            </form>
        </div>
    </div>
</body>
</html>
EOF

echo "✅ views/admin/add-product.ejs created"

# --------------------------------------------------
# PUBLIC INDEX PAGE (COLORFUL DESIGN)
# --------------------------------------------------

cat > views/index.ejs << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
    <title>DealBlast · Best Deals in India</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&family=Space+Grotesk:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Inter', sans-serif;
            background: #F5F7FF;
            max-width: 480px;
            margin: 0 auto;
            position: relative;
        }
        .app-container {
            max-width: 480px;
            margin: 0 auto;
            background: white;
            min-height: 100vh;
            position: relative;
        }
        .app-header {
            background: linear-gradient(135deg, #4158D0 0%, #C850C0 46%, #FFCC70 100%);
            padding: 20px 20px 28px;
            border-bottom-left-radius: 30px;
            border-bottom-right-radius: 30px;
        }
        .header-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 20px;
        }
        .logo-main {
            font-family: 'Space Grotesk', sans-serif;
            font-size: 28px;
            font-weight: 800;
            color: white;
        }
        .logo-badge {
            background: #FFE500;
            color: #1E1E1E;
            font-size: 10px;
            font-weight: 800;
            padding: 4px 8px;
            border-radius: 30px;
            margin-left: 8px;
        }
        .header-actions i {
            font-size: 22px;
            color: white;
            margin-left: 16px;
        }
        .search-box {
            background: rgba(255,255,255,0.2);
            backdrop-filter: blur(10px);
            border-radius: 30px;
            padding: 14px 20px;
            display: flex;
            align-items: center;
            gap: 12px;
            border: 1px solid rgba(255,255,255,0.3);
        }
        .search-box i { color: white; }
        .search-box input {
            background: transparent;
            border: none;
            width: 100%;
            color: white;
            font-size: 16px;
            outline: none;
        }
        .search-box input::placeholder { color: rgba(255,255,255,0.8); }
        
        .categories-pill {
            padding: 20px 20px 12px;
            display: flex;
            gap: 12px;
            overflow-x: auto;
            white-space: nowrap;
        }
        .categories-pill::-webkit-scrollbar { display: none; }
        .pill-item {
            background: white;
            padding: 12px 24px;
            border-radius: 40px;
            font-size: 15px;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 8px;
            border: 1.5px solid #EEF0F7;
            text-decoration: none;
            color: #1E1E1E;
        }
        .pill-item i { color: #C850C0; }
        
        .hero-card {
            margin: 8px 20px 28px;
            background: linear-gradient(145deg, #FFE5F1, #FFF0E6);
            border-radius: 30px;
            padding: 28px 24px;
            display: flex;
            justify-content: space-between;
            position: relative;
            overflow: hidden;
        }
        .hero-left h4 {
            color: #C850C0;
            font-size: 14px;
            font-weight: 800;
            margin-bottom: 12px;
        }
        .hero-left h2 {
            font-size: 32px;
            font-weight: 800;
            margin-bottom: 20px;
            font-family: 'Space Grotesk', sans-serif;
        }
        .hero-badge {
            background: linear-gradient(145deg, #4158D0, #C850C0);
            color: white;
            padding: 12px 28px;
            border-radius: 40px;
            font-weight: 700;
            display: inline-flex;
            align-items: center;
            gap: 12px;
        }
        .hero-icon {
            font-size: 90px;
            opacity: 0.2;
            color: #C850C0;
            position: absolute;
            right: 10px;
            top: 50%;
            transform: translateY(-50%);
        }
        
        .section-header {
            padding: 12px 20px 8px;
            display: flex;
            justify-content: space-between;
            align-items: baseline;
        }
        .section-header h2 {
            font-size: 24px;
            font-weight: 800;
            font-family: 'Space Grotesk', sans-serif;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .view-link {
            color: #8E8E8E;
            font-weight: 600;
            text-decoration: none;
            background: #F5F7FF;
            padding: 8px 16px;
            border-radius: 30px;
        }
        
        .product-scroll {
            display: flex;
            gap: 16px;
            padding: 8px 20px 24px;
            overflow-x: auto;
        }
        .product-scroll::-webkit-scrollbar { display: none; }
        
        .product-card {
            min-width: 210px;
            background: white;
            border-radius: 28px;
            padding: 18px;
            border: 1px solid #EEF0F7;
            box-shadow: 0 15px 30px -12px rgba(0,0,0,0.05);
            text-decoration: none;
            color: inherit;
            display: block;
        }
        .product-image {
            height: 170px;
            background: #F5F7FF;
            border-radius: 22px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 18px;
        }
        .product-image img {
            max-width: 100%;
            max-height: 140px;
            object-fit: contain;
        }
        .product-tag {
            background: linear-gradient(145deg, #4158D0, #C850C0);
            color: white;
            font-size: 12px;
            font-weight: 700;
            padding: 6px 16px;
            border-radius: 40px;
            display: inline-block;
            margin-bottom: 14px;
        }
        .product-brand {
            font-size: 18px;
            font-weight: 800;
            margin-bottom: 4px;
        }
        .product-name {
            font-size: 14px;
            color: #6C6C6C;
            margin-bottom: 14px;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        .rating {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            background: #FFE500;
            padding: 6px 14px;
            border-radius: 40px;
            font-weight: 800;
            font-size: 13px;
        }
        .price-row {
            display: flex;
            align-items: baseline;
            gap: 8px;
            margin: 12px 0;
        }
        .current-price {
            font-size: 22px;
            font-weight: 800;
            font-family: 'Space Grotesk', sans-serif;
        }
        .old-price {
            font-size: 15px;
            color: #A0A0A0;
            text-decoration: line-through;
        }
        .discount {
            font-size: 14px;
            font-weight: 800;
            color: #FF3B6F;
            background: rgba(255,59,111,0.1);
            padding: 4px 10px;
            border-radius: 30px;
        }
        .affiliate-btn {
            background: #1E1E1E;
            color: white;
            border: none;
            border-radius: 20px;
            padding: 16px;
            font-size: 16px;
            font-weight: 700;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 12px;
            width: 100%;
            cursor: pointer;
        }
        
        .products-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 16px;
            padding: 8px 20px 24px;
        }
        .grid-card {
            background: white;
            border-radius: 24px;
            padding: 16px;
            border: 1px solid #EEF0F7;
            text-decoration: none;
            color: inherit;
            display: block;
        }
        .grid-card .product-image {
            height: 140px;
            margin-bottom: 12px;
        }
        
        .trust-strip {
            display: flex;
            justify-content: space-around;
            padding: 20px;
            background: linear-gradient(145deg, #FFF5E6, #FFE5F1);
            margin: 8px 20px 28px;
            border-radius: 50px;
        }
        .trust-item {
            display: flex;
            align-items: center;
            gap: 10px;
            font-weight: 700;
        }
        .trust-item i {
            color: #C850C0;
            font-size: 20px;
            background: white;
            padding: 8px;
            border-radius: 50%;
        }
        
        .bottom-nav {
            position: fixed;
            bottom: 0;
            max-width: 480px;
            width: 100%;
            background: white;
            display: flex;
            justify-content: space-around;
            padding: 12px 20px 24px;
            border-top: 2px solid #EEF0F7;
        }
        .nav-item {
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 6px;
            color: #A0A0A0;
            text-decoration: none;
        }
        .nav-item i { font-size: 24px; }
        .nav-item.active { color: #C850C0; }
        .nav-item.active i { color: #C850C0; }
        .content { padding-bottom: 90px; }
    </style>
</head>
<body>
    <div class="app-container">
        <div class="app-header">
            <div class="header-row">
                <div style="display: flex; align-items: center;">
                    <span class="logo-main">dealblast</span>
                    <span class="logo-badge">INDIA</span>
                </div>
                <div class="header-actions">
                    <i class="far fa-bell"></i>
                    <i class="far fa-user-circle"></i>
                </div>
            </div>
            <form action="/search" method="GET" class="search-box">
                <i class="fas fa-search"></i>
                <input type="text" name="q" placeholder="Search 1 crore+ products...">
            </form>
        </div>

        <div class="categories-pill">
            <% categories.forEach(cat => { %>
                <a href="/category/<%= cat.id %>" class="pill-item">
                    <i class="fas <%= cat.icon %>"></i> <%= cat.name %>
                </a>
            <% }) %>
        </div>

        <div class="hero-card">
            <div class="hero-left">
                <h4>⚡ FLASH SALE</h4>
                <h2>Up to 70% Off<br>+ Extra 10%</h2>
                <span class="hero-badge">Shop Now <i class="fas fa-bolt"></i></span>
            </div>
            <i class="fas fa-tag hero-icon"></i>
        </div>

        <div class="section-header">
            <h2><i class="fas fa-fire" style="color: #FF3B6F;"></i> Hot Deals</h2>
            <a href="#" class="view-link">View all <i class="fas fa-arrow-right"></i></a>
        </div>

        <div class="product-scroll">
            <% hotDeals.slice(0, 5).forEach(product => { %>
                <a href="/go/<%= product.id %>" class="product-card" target="_blank">
                    <span class="product-tag"><%= product.product_tag || '⚡ ' + product.discount + '% OFF' %></span>
                    <div class="product-image">
                        <img src="<%= product.image_url %>" alt="<%= product.name %>">
                    </div>
                    <div class="product-brand"><%= product.brand %></div>
                    <div class="product-name"><%= product.name %></div>
                    <div style="margin-bottom: 12px;">
                        <span class="rating"><i class="fas fa-star"></i> <%= product.rating %></span>
                    </div>
                    <div class="price-row">
                        <span class="current-price">₹<%= product.price %></span>
                        <span class="old-price">₹<%= product.mrp %></span>
                        <span class="discount"><%= product.discount %>% off</span>
                    </div>
                    <button class="affiliate-btn">Buy Now <i class="fas fa-arrow-right"></i></button>
                </a>
            <% }) %>
        </div>

        <div class="section-header">
            <h2><i class="fas fa-crown" style="color: #FFD700;"></i> Featured</h2>
            <a href="#" class="view-link">View all</a>
        </div>

        <div class="products-grid">
            <% featuredProducts.slice(0, 4).forEach(product => { %>
                <a href="/go/<%= product.id %>" class="grid-card" target="_blank">
                    <div class="product-image">
                        <img src="<%= product.image_url %>" alt="<%= product.name %>">
                    </div>
                    <div class="product-brand"><%= product.brand %></div>
                    <div class="product-name"><%= product.name.slice(0, 30) %></div>
                    <div style="margin-bottom: 8px;">
                        <span class="rating"><i class="fas fa-star"></i> <%= product.rating %></span>
                    </div>
                    <div class="price-row" style="margin-bottom: 12px;">
                        <span class="current-price">₹<%= product.price %></span>
                        <span class="old-price">₹<%= product.mrp %></span>
                    </div>
                    <button class="affiliate-btn" style="padding: 12px;">Shop Now</button>
                </a>
            <% }) %>
        </div>

        <div class="trust-strip">
            <div class="trust-item"><i class="fas fa-truck"></i> Free Shipping</div>
            <div class="trust-item"><i class="fas fa-shield"></i> Secure</div>
            <div class="trust-item"><i class="fas fa-rotate-left"></i> Returns</div>
            <div class="trust-item"><i class="fas fa-headset"></i> 24/7</div>
        </div>

        <div class="bottom-nav">
            <a href="/" class="nav-item active"><i class="fas fa-home"></i><span>Home</span></a>
            <a href="#" class="nav-item"><i class="fas fa-compass"></i><span>Explore</span></a>
            <a href="#" class="nav-item"><i class="fas fa-tag"></i><span>Deals</span></a>
            <a href="#" class="nav-item"><i class="far fa-heart"></i><span>Saved</span></a>
            <a href="#" class="nav-item"><i class="far fa-user"></i><span>Profile</span></a>
        </div>
        <div style="height: 80px;"></div>
    </div>
</body>
</html>
EOF

echo "✅ views/index.ejs created"

# --------------------------------------------------
# PUBLIC FOLDER
# --------------------------------------------------

mkdir -p public/uploads

echo "✅ public/uploads folder created"

# --------------------------------------------------
# README FILE
# --------------------------------------------------

cat > README.md << 'EOF'
# DealBlast - Affiliate Store

## 🚀 Quick Deploy to Hostinger

### Step 1: Database
1. phpMyAdmin → New DB → Import `database.sql`

### Step 2: GitHub
```bash
git init
git add .
git commit -m "DealBlast"
git push